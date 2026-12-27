class Appearance < ApplicationRecord
  include Pitching

  belongs_to :game
  belongs_to :player
  belongs_to :team

  alias_attribute :hits_allowed, :hits
  alias_attribute :outs_pitched, :outs
  alias_attribute :runs_allowed, :runs
  alias_attribute :walks_allowed, :walks

  def opponent
    game.opponent_of(team)
  end
end
