require "test_helper"

# Expected values are what wiffled.com itself displayed in the archived 2008 pages.
class SeasonTest < ActiveSupport::TestCase
  RECORDS = { "Upper Deck" => "11-1", "The Deadsox" => "3-5", "Mammoth" => "2-4", "Team America" => "0-2", "The Dominators" => "0-4",
    "We Got Game" => "6-5", "The Screwdrivers" => "6-6", "Dollar Menu" => "3-0", "Breakfast Champions" => "3-2", "Wizards of Wiffle" => "2-7" }.freeze

  test "every team finishes with its original record" do
    assert_equal RECORDS, Team.with_stats.where.not(division: nil).to_h { [ it.name, it.record ] }
  end

  test "league leaders match the original home page" do
    players = Player.with_stats.to_a
    assert_equal [ "Andy Wardwell", 0.695 ], players.max_by(&:average).then { [ it.name, it.average.floor(3) ] }
    assert_equal [ "John Masellis", 15 ], players.max_by(&:home_runs).then { [ it.name, it.home_runs ] }
    assert_equal [ "shane roberge", 45 ], players.max_by(&:rbis).then { [ it.name, it.rbis ] }
    assert_equal [ "Skylar Murphy", 5 ], players.max_by(&:wins).then { [ it.name, it.wins ] }
    assert_equal [ "Skylar Murphy", 45 ], players.max_by(&:ks).then { [ it.name, it.ks ] }
    assert_equal [ "Skylar Murphy", 1.698 ], players.min_by(&:era).then { [ it.name, it.era.floor(3) ] }
  end

  test "runs allowed counts every game" do
    team = Team.find_by!(name: "Dollar Menu")
    assert_equal 3 + 10 + 11, team.runs_allowed
  end

  test "rates cope with players who never batted or pitched" do
    player = Player.new(name: "Bench", position: 1)
    assert_equal 0.0, player.average
    assert_predicate player.era, :infinite?
  end
end
