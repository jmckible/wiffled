class StandingsController < ApplicationController
  def index
    @divisions = Division.includes(:teams).order(:name)
    @teams = Team.with_stats.group_by(&:division_id)
    @players = Player.with_stats.listed.to_a
  end
end
