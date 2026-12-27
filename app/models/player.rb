class Player < ApplicationRecord
  include Batting, Pitching

  belongs_to :photo, optional: true
  belongs_to :team, optional: true

  has_many :appearances
  has_many :comments, -> { order(created_at: :desc) }
  has_many :lost_games, class_name: "Game", foreign_key: :losing_pitcher_id
  has_many :saved_games, class_name: "Game", foreign_key: :save_pitcher_id
  has_many :starts
  has_many :won_games, class_name: "Game", foreign_key: :winning_pitcher_id

  scope :listed, -> { order(:position) }
  scope :with_stats, -> { includes(:appearances, :lost_games, :photo, :saved_games, :starts, :team, :won_games) }

  Batting::STATS.each do |stat|
    define_method(stat) { starts.sum(&stat) }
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

  def losses(on = nil)
    decisions lost_games, on
  end

  def outs_pitched
    appearances.sum(&:outs)
  end

  def runs_allowed
    appearances.sum(&:runs)
  end

  def saves(on = nil)
    decisions saved_games, on
  end

  def walks_allowed
    appearances.sum(&:walks)
  end

  def wins(on = nil)
    decisions won_games, on
  end

  private
    # The schedule shows each pitcher's record as it stood on the day of the game.
    def decisions(games, on)
      on ? games.count { |game| game.date <= on } : games.size
    end
end
