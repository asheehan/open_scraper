import Meeseeks.CSS

start_page =
  "https://games.crossfit.com/scores/leaderboard.php?stage=5&sort=0&division=1&region=0&regional=5&numberperpage=100&userid=0&competition=0&frontpage=0&expanded=1&year=16&full=1&showtoggles=0&hidedropdowns=1&showathleteac=1&athletename=&scaled=0"

# data =
# HTTPoison.get!(start_page).body
# |> OpenScraper.Legacy.fetch_page_data()

# last_page =
# start_page
# |> OpenScraper.Legacy.find_total_pages()

# OpenScraper.Legacy.run()
# OpenScraper.run()
alias OpenScraper.Legacy2013
alias OpenScraper.Athlete
alias OpenScraper.Open2021
alias OpenScraper.Open2011

# Athlete.run()
Open2011.run()
