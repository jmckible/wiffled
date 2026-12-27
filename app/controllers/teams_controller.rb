class TeamsController < ApplicationController
  def index
    @divisions = Division.includes(:teams).order(:name)
    @unassigned = Team.where(division: nil).order(:name)
  end

  def show
    @team = Team.with_stats.find(params[:id])
    @players = Player.with_stats.listed.where(team: @team)
  end
end
