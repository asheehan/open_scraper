defmodule OpenScraper do
  @moduledoc false

  # @url "https://games.crossfit.com/leaderboard/open/2019?country_champions=0&division=1&sort=0&scaled=0&page=1"
  @men_url "https://games.crossfit.com/competitions/api/v1/competitions/open/2019/leaderboards?country_champions=0&division=1&sort=0&scaled=0&page="
  @men_end 3
  # @men_end 3912
  @women_url "https://games.crossfit.com/competitions/api/v1/competitions/open/2019/leaderboards?country_champions=0&division=2&sort=0&scaled=0&page="
  @women_end 2928
  def run do
    build_data(:men)
  end

  @doc """
  https://games.crossfit.com/competitions/api/v1/competitions/open/2019/leaderboards?country_champions=0&division=1&sort=0&scaled=0&page=

  """

  defp build_data(:women) do
    file = File.open!("women.csv", [:write, :utf8])

    for page <- 1..@men_end do
      HTTPoison.get!(
        "#{@women_url}#{page}",
        [
          {"Accept", "application/json"},
          {"User-Agent", "Mozilla/5.0 (X11; Linux x86_64; rv:66.0) Gecko/20100101 Firefox/66.0"}
        ],
        timeout: 10_000
      )
      |> parse_page(file)
    end
  end

  defp build_data(:men) do
    file = File.open!("men.csv", [:write, :utf8])

    for page <- 1..@men_end do
      HTTPoison.get!(
        "#{@men_url}#{page}",
        [
          {"Accept", "application/json"},
          {"User-Agent", "Mozilla/5.0 (X11; Linux x86_64; rv:66.0) Gecko/20100101 Firefox/66.0"}
        ],
        timeout: 10_000
      )
      |> parse_page(file)
    end
  end

  defp parse_page(%HTTPoison.Response{status_code: 200, body: body}, file)
       when not is_nil(body) do
    # IO.inspect(body)

    case Jason.decode!(body)["leaderboardRows"] do
      nil ->
        nil

      data ->
        data
        # [a1, a2 | _] = athletes
        # IO.inspect(a1)
        # IO.inspect(a2)

        # nil
        # |> List.first()
        |> Enum.map(&parse_athlete/1)
        |> CSV.encode()
        |> Enum.each(&IO.write(file, &1))
    end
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
      data["entrant"]["affiliateId"],
      data["entrant"]["affiliateName"],
      data["overallRank"],
      data["overallScore"]
    ]
    |> List.flatten(workouts)

    # |> IO.inspect()
  end

  defp parse_workout(data) do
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
