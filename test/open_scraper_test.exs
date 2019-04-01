defmodule OpenScraperTest do
  use ExUnit.Case
  doctest OpenScraper

  test "greets the world" do
    assert OpenScraper.hello() == :world
  end
end
