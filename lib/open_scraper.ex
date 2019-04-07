defmodule OpenScraper do
  @moduledoc false

  # @url "https://games.crossfit.com/leaderboard/open/2019?country_champions=0&division=1&sort=0&scaled=0&page=1"
  @year 2018
  @men_url "https://games.crossfit.com/competitions/api/v1/competitions/open/#{@year}/leaderboards?country_champions=0&division=1&sort=0&scaled=0&page="
  # @men_end 3912
  # @men_end 3
  @women_url "https://games.crossfit.com/competitions/api/v1/competitions/open/#{@year}/leaderboards?country_champions=0&division=2&sort=0&scaled=0&page="
  # @women_end 2928
  def run do
    build_data(:men)
    build_data(:women)
  end

  defp build_data(:women) do
    file = File.open!("women-#{@year}.csv", [:write, :utf8])

    for page <- 1..total_pages(@women_url) do
      HTTPoison.get!("#{@women_url}#{page}", timeout: 10_000)
      |> parse_page(file)
    end
  end

  defp build_data(:men) do
    file = File.open!("men-#{@year}.csv", [:write, :utf8])

    for page <- 1..total_pages(@men_url) do
      HTTPoison.get!("#{@men_url}#{page}", timeout: 10_000)
      |> parse_page(file)
    end
  end

  defp total_pages(url) do
    %HTTPoison.Response{status_code: 200, body: body} = HTTPoison.get!("#{url}1", timeout: 10_000)

    Jason.decode!(body)["pagination"]["totalPages"]
    |> IO.inspect()
  end

  defp parse_page(%HTTPoison.Response{status_code: 200, body: body}, file)
       when not is_nil(body) do
    case Jason.decode!(body)["leaderboardRows"] do
      nil ->
        nil

      data ->
        data
        |> Enum.map(&parse_athlete/1)
        |> CSV.encode()
        |> Enum.each(&IO.write(file, &1))
    end
  end

  defp parse_page(_error, _file) do
    "couldn't parse page"
  end

  defp parse_athlete(data) do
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
