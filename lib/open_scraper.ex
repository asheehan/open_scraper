defmodule OpenScraper do
  @moduledoc false

  # @url "https://games.crossfit.com/leaderboard/open/2019?country_champions=0&division=1&sort=0&scaled=0&page=1"
  @men_url "https://games.crossfit.com/competitions/api/v1/competitions/open/2019/leaderboards?country_champions=0&division=1&sort=0&scaled=0&page=1"
  # @women_url "https://games.crossfit.com/competitions/api/v1/competitions/open/2019/leaderboards?country_champions=0&division=2&sort=0&scaled=0&page=1"
  def run do
    file = File.open!("test.csv", [:write, :utf8])

    HTTPoison.get!(@men_url)
    |> parse_page(file)
  end

  defp parse_page(%HTTPoison.Response{status_code: 200, body: body}, file) do
    # athletes =
    Jason.decode!(body)["leaderboardRows"]
    # [a1, a2 | _] = athletes
    # IO.inspect(a1)
    # IO.inspect(a2)
    # nil
    # |> List.first()
    |> Enum.map(&parse_athlete/1)
    |> CSV.encode()
    |> Enum.each(&IO.write(file, &1))
  end

  defp parse_page(_error, _file) do
    "couldn't parse page"
  end

  defp parse_athlete(data) do
    # workouts = []
    workouts =
      Enum.map(data["scores"], &parse_workout/1)
      |> List.flatten()

    [
      data["entrant"]["firstName"],
      data["entrant"]["lastName"],
      data["entrant"]["gender"],
      data["entrant"]["height"],
      data["entrant"]["weight"],
      data["entrant"]["age"],
      data["entrant"]["competitorId"],
      data["entrant"]["competitorName"],
      data["entrant"]["countryOfOriginName"],
      data["entrant"]["countryOfOriginCode"],
      data["entrant"]["affiliateName"],
      data["entrant"]["affiliateName"],
      data["overallRank"],
      data["overallScore"]
    ]
    |> List.flatten(workouts)
    |> IO.inspect()
  end

  defp parse_workout(data) do
    # IO.inspect(data)

    [
      data["ordinal"],
      data["scaled"],
      data["breakdown"],
      data["scoreDisplay"],
      data["affiliate"],
      data["score"],
      data["judge"],
      data["rank"],
      data["time"],
      data["heat"],
      data["lane"],
      data["video"]
    ]
  end
end
