class GamesController < ApplicationController
  def index
    pitcher = { winning_pitcher: :won_games, losing_pitcher: :lost_games, save_pitcher: :saved_games }
    @games = Game.includes(:away_team, :home_team, winning_pitcher: %i[ won_games lost_games ], losing_pitcher: %i[ won_games lost_games ], save_pitcher: pitcher[:save_pitcher])
      .sort_by { |game| [ game.home_team.name, game.away_team.name, game.id ] }.group_by(&:date).sort.reverse
  end

  def show
    @game = Game.includes(appearances: :player, starts: :player).find(params[:id])
  end
end
