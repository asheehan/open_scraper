defmodule OpenScraper.Legacy do
  @moduledoc "Scrap Legacy CF Games Open"

  import Meeseeks.CSS

  @start_page "https://games.crossfit.com/scores/leaderboard.php?stage=5&sort=0&division=1&region=6&regional=5&numberperpage=100&userid=0&competition=0&frontpage=0&expanded=1&year=16&full=1&showtoggles=0&hidedropdowns=1&showathleteac=1&athletename=&scaled=0"
  # @years 12..16
  @year 16
  @divisions [
    %{id: 1, name: "men"},
    %{id: 2, name: "women"}
  ]
  def run do
    Enum.each(@divisions, &build_data(&1))
  end

  def find_total_pages(url) do
    HTTPoison.get!(url).body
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
      athlete_link = Meeseeks.one(athlete, css("a"))
      link = athlete_link |> Meeseeks.attr("href")
      athlete_page = HTTPoison.get!(link, [timeout: 10_000], follow_redirect: true).body

      athlete_data =
        Meeseeks.all(athlete_page, css("ul.infobar li .text"))
        |> Enum.into(%{}, fn d ->
          x = Meeseeks.text(d)
          {x, x}
        end)

      %{
        rank: Meeseeks.text(rank),
        event1: Meeseeks.text(event1),
        # event1_tooltip: event1 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        event2: Meeseeks.text(event2),
        event3: Meeseeks.text(event3),
        event4: Meeseeks.text(event4),
        event5: Meeseeks.text(event5),
        name: athlete_link |> Meeseeks.text(),
        link: link
      }
      |> Map.merge(athlete_data)
    end)
  end

  defp build_data(division) when is_map(division) do
    file = File.open!("#{division.name}-#{@year}.csv", [:write, :utf8])
    total_pages = division.id |> url(@year, 1) |> find_total_pages()

    for current_page <- 1..total_pages do
      # for current_page <- 1..4 do
      url = url(division.id, @year, current_page)

      HTTPoison.get!(url, timeout: 10_000).body
      |> fetch_page_data()
    end
    |> List.flatten()
    |> Enum.map(&Map.values/1)
    |> CSV.encode()
    |> Enum.each(&IO.write(file, &1))
  end

  defp url(division_id, year, page \\ 1) do
    "https://games.crossfit.com/scores/leaderboard.php?stage=0&sort=0&page=#{page}&division=#{
      division_id
    }&region=6&numberperpage=100&competition=0&frontpage=0&expanded=1&year=#{year}&full=1&showtoggles=0&hidedropdowns=1&showathleteac=1&=&is_mobile=&scaled=0&fittest=1&fitSelect=0&regional=5&occupation=0"
  end
end
