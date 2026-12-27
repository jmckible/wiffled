# Expects outs_pitched, runs_allowed, hits_allowed and walks_allowed. Games are five innings, so ERA is per 15 outs.
module Pitching
  extend ActiveSupport::Concern

  def era
    outs_pitched.zero? ? Float::INFINITY : 15.0 * runs_allowed / outs_pitched
  end

  def innings_pitched
    outs_pitched / 3 + (outs_pitched % 3) * 0.1
  end

  def whip
    outs_pitched.zero? ? Float::INFINITY : (walks_allowed + hits_allowed) / (outs_pitched / 3.0)
  end
end
