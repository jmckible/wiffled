class PlayersController < ApplicationController
  def index
    @players = Player.includes(:photo, :team).listed
  end

  def new
  end

  def show
    @player = Player.with_stats.find(params[:id])
    @comments = @player.comments.includes(sender: %i[ photo starts won_games ])
    @starts = @player.starts.includes(game: %i[ away_team home_team ]).sort_by { |start| start.game ? [ start.game.date, start.game_id ] : [ Date.new(2007, 7, 7), 0 ] }
    @appearances = @player.appearances.includes(game: %i[ away_team home_team ]).sort_by { |appearance| [ appearance.game.date, appearance.game_id ] }
  end
end
