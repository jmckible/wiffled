class Team < ApplicationRecord
  include Batting, Pitching

  belongs_to :division, optional: true
  belongs_to :owner, class_name: "Player", optional: true

  has_many :appearances
  has_many :away_games, class_name: "Game", foreign_key: :away_team_id
  has_many :home_games, class_name: "Game", foreign_key: :home_team_id
  has_many :players, -> { listed }

  scope :with_stats, -> { includes(:appearances, players: :starts, away_games: %i[ away_team home_team ], home_games: %i[ away_team home_team ]) }

  Batting::STATS.each do |stat|
    define_method(stat) { players.sum(&stat) }
  end

  def games
    (away_games + home_games).sort_by { |game| [ game.date, game.id ] }
  end

  def hits_allowed
    appearances.sum(&:hits)
  end

  def home_runs_allowed
    appearances.sum(&:home_runs)
  end

  def ks
    appearances.sum(&:strike_outs)
  end

  def losses
    games.count { |game| game.loser == self }
  end

  def outs_pitched
    appearances.sum(&:outs)
  end

  # Win percentage breaks ties between teams with the same number of wins.
  def rating
    decided = wins + losses
    decided.zero? ? 0.0 : wins + wins.to_f / decided
  end

  def record
    "#{wins}-#{losses}"
  end

  def runs
    home_games.sum(&:home_score) + away_games.sum(&:away_score)
  end

  def runs_allowed
    home_games.sum(&:away_score) + away_games.sum(&:home_score)
  end

  def walks_allowed
    appearances.sum(&:walks)
  end

  def wins
    games.count { |game| game.winner == self }
  end
end
