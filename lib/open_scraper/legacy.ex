defmodule OpenScraper.Legacy do
  @moduledoc """
  Scrap Legacy CF Games Open data from
  https://games.crossfit.com/legacy-leaderboard?competition=1&year=2016
  """

  import Meeseeks.CSS

  @start_page "https://games.crossfit.com/scores/leaderboard.php?stage=5&sort=0&division=1&region=6&regional=5&numberperpage=100&userid=0&competition=0&frontpage=0&expanded=1&year=16&full=1&showtoggles=0&hidedropdowns=1&showathleteac=1&athletename=&scaled=0"
  @years 12..16
  @divisions [
    %{id: 1, name: "men"},
    %{id: 2, name: "women"}
  ]
  def run do
    html = HTTPoison.get!(@start_page).body

    require IEx
    IEx.pry()

    []
  end

  def fetch_page_data(page) do
    page
    |> Meeseeks.all(css("#lbtable tr:not(:first-child)"))
    |> Enum.map(fn row ->
      # row |> Meeseeks.all(css("td")) |> Enum.map(&Meeseeks.text/1)
      [rank, athlete, event1, event2, event3, event4, event5] = row |> Meeseeks.all(css("td"))
      athlete_link = Meeseeks.one(athlete, css("a"))

      %{
        rank: Meeseeks.text(rank),
        event1: Meeseeks.text(event1),
        # event1_tooltip: event1 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        event2: Meeseeks.text(event2),
        # event2_tooltip: event2 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        event3: Meeseeks.text(event3),
        # event3_tooltip: event3 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        event4: Meeseeks.text(event4),
        # event4_tooltip: event4 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        event5: Meeseeks.text(event5),
        # event5_tooltip: event5 |> Meeseeks.one(css(".tooltip")) |> Meeseeks.text(),
        name: athlete_link |> Meeseeks.text(),
        link: athlete_link |> Meeseeks.attr("href")
      }
    end)
  end

  defp fetch_athlete_data(link) when is_binary(link) do
    html = HTTPoison.get!(@start_page).body
  end

  defp build_data(division) when is_map(division) do
    # file = File.open!("#{division.name}-#{@year}.csv", [:write, :utf8])

    # total_pages = division.id |> url(@year, 1) |> total_pages()
    # IO.puts("Building #{division.name}... #{total_pages} pages found.")

    # for page <- 1..total_pages do
    #   HTTPoison.get!(url(division.id, @year, page), timeout: 10_000)
    #   |> parse_page(file)
    # end
  end

  defp url(division_id, year, page) do
    "https://games.crossfit.com/scores/leaderboard.php?stage=5&sort=0&page=#{page}&division=#{
      division_id
    }&region=0&regional=5&numberperpage=100&userid=0&competition=0&frontpage=0&expanded=1&year=#{
      year
    }&full=1&showtoggles=0&hidedropdowns=1&showathleteac=1&athletename=&scaled=0"
  end

  defp parse_page(%HTTPoison.Response{status_code: 200, body: body}, file)
       when not is_nil(body) do
    # case Jason.decode!(body)["athletes"] do
    #   nil ->
    #     nil

    #   data ->
    #     data
    #     |> Enum.map(&parse_athlete/1)
    #     |> CSV.encode()
    #     |> Enum.each(&IO.write(file, &1))
    # end
  end

  defp parse_page(_error, _file) do
    "couldn't parse page"
  end

  defp parse_athlete(data) do
    # workouts =
    #   Enum.map(data["scores"], &parse_workout/1)
    #   |> List.flatten()

    # [
    #   data["userid"],
    #   data["name"],
    #   data["regionid"],
    #   data["affiliateid"],
    #   data["divisionid"],
    #   data["highlight"],
    #   data["age"],
    #   data["region"],
    #   data["height"],
    #   data["weight"],
    #   data["overallrank"],
    #   data["overallscore"],
    #   data["affiliate"],
    #   data["division"],
    #   data["nextstage"]
    # ]
    # |> List.flatten(workouts)
  end

  defp parse_workout(data) do
    # [
    #   data["workoutrank"],
    #   data["workoutresult"],
    #   data["scoreidentifier"],
    #   data["scoredisplay"],
    #   data["scoredetails"]["time"],
    #   data["scoredetails"]["breakdown"],
    #   data["video"]
    # ]
  end
end
