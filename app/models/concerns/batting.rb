# Rates for anything that has the counting stats: one start, a player's season, a team's.
module Batting
  extend ActiveSupport::Concern

  STATS = %i[ at_bats singles doubles triples home_runs walks strike_outs rbis ].freeze

  def average
    rate hits, at_bats
  end

  def hits
    singles + doubles + triples + home_runs
  end

  def obp
    rate hits + walks, at_bats + walks
  end

  def slugging
    rate singles + (2 * doubles) + (3 * triples) + (4 * home_runs), at_bats
  end

  private
    def rate(numerator, denominator)
      denominator.zero? ? 0.0 : numerator / denominator.to_f
    end
end
