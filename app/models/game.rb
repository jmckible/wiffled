class Game < ApplicationRecord
  belongs_to :away_team, class_name: "Team"
  belongs_to :home_team, class_name: "Team"
  belongs_to :losing_pitcher, class_name: "Player", optional: true
  belongs_to :save_pitcher, class_name: "Player", optional: true
  belongs_to :winning_pitcher, class_name: "Player", optional: true

  has_many :appearances, -> { order(:id) }
  has_many :starts, -> { order(:id) }

  def away_score
    away_innings.sum
  end

  def home_score
    home_innings.sum
  end

  def loser
    teams.without(winner).first if winner
  end

  def opponent_of(team)
    team == home_team ? away_team : home_team
  end

  def teams
    [ away_team, home_team ]
  end

  def to_s
    "#{away_team.abbreviation} #{away_score} vs. #{home_team.abbreviation} #{home_score}"
  end

  def winner
    return if home_score == away_score
    home_score > away_score ? home_team : away_team
  end
end
