defmodule OpenScraper.Athlete do
  @moduledoc "Scrape individual athlete data from CF Games site"

  import Meeseeks.CSS

  alias OpenScraper.Missing

  @default_timeout 60_000

  def run do
    Enum.each(missing_data(), &build_data(&1))
  end

  def find_total_pages(url) do
    HTTPoison.get!(url, timeout: @default_timeout).body
    |> Meeseeks.one(css("#leaderboard-pager"))
    |> Meeseeks.one(css("a.button:first-child"))
    |> Meeseeks.text()
    |> String.to_integer()
  end

  def fetch_page_data(page) do
    page
    |> Meeseeks.all(css("#lbtable tr:not(:first-child)"))
    |> Enum.map(fn row ->
      [rank, athlete, event1, event2, event3, event4, event5] = row |> Meeseeks.all(css("td"))
      # [rank, athlete, event1, event2, event3, event4, event5, event6] =
      row |> Meeseeks.all(css("td"))

      athlete_link = Meeseeks.one(athlete, css("a"))
      link = athlete_link |> Meeseeks.attr("href")
      athlete_data = fetch_athlete_data(link)

      %{
        rank: Meeseeks.text(rank),
        event1: Meeseeks.text(event1),
        # event1_tooltip: event1 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        event2: Meeseeks.text(event2),
        event3: Meeseeks.text(event3),
        event4: Meeseeks.text(event4),
        event5: Meeseeks.text(event5),
        # event6: Meeseeks.text(event6),
        name: athlete_link |> Meeseeks.text(),
        link: link
      }
      |> Map.merge(athlete_data)
    end)
  end

  defp fetch_athlete_data(link) do
    case HTTPoison.get(link, [timeout: @default_timeout], follow_redirect: true) do
      {:ok, response} ->
        response.body
        |> athlete_data()

      {:error, reason} ->
        IO.inspect("#{link} - #{inspect(reason)}")
        %{}
    end
  end

  defp athlete_data(page) do
    Meeseeks.all(page, css("ul.infobar li .text"))
    |> normalize_athlete_data()
  end

  defp normalize_athlete_data([]), do: %{}

  defp normalize_athlete_data([a, b, c, d, e, f, g]) do
    %{
      z0: Meeseeks.text(a),
      z1: Meeseeks.text(b),
      z2: Meeseeks.text(c),
      z3: Meeseeks.text(d),
      z4: Meeseeks.text(e),
      z5: Meeseeks.text(f),
      z6: Meeseeks.text(g)
    }
  end

  defp normalize_athlete_data(error) do
    IO.inspect("COULD NOT NORMALIZE ATHLETE DATA #{inspect(error)}")
    %{}
  end

  defp build_data({dataset_name, ids}) do
    file = File.open!("missing-#{dataset_name}.csv", [:write, :utf8])

    for athlete_id <- ids do
      HTTPoison.get!(url(athlete_id), timeout: @default_timeout).body
      |> fetch_page_data()
    end
    |> List.flatten()
    |> Enum.map(&Map.values/1)
    |> CSV.encode()
    |> Enum.each(&IO.write(file, &1))
  end

  defp url(athlete_id), do: "https://games.crossfit.com/athlete/#{athlete_id}"

  def missing_data do
    with {:ok, package} <- XlsxReader.open("priv/Missing-Ages.xlsx"),
         {:ok, sheets} <- XlsxReader.sheets(package) do
      Enum.map(sheets, fn {n, [_ | rows]} -> {parse_name(n), Enum.map(rows, &fetch_id/1)} end)
    else
      err -> IO.inspect("ERROR PARSING DATA #{inspect(err)}")
    end
  end

  defp fetch_id([id | _]), do: trunc(id)

  defp parse_name(name), do: name |> Macro.underscore() |> String.replace(" ", "")
end
