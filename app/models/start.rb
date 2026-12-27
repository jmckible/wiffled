class Start < ApplicationRecord
  include Batting

  belongs_to :game, optional: true
  belongs_to :player
  belongs_to :team

  def opponent
    game&.opponent_of(team)
  end
end
