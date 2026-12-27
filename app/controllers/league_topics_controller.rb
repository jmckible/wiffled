class LeagueTopicsController < ApplicationController
  def index
    @league_topics = LeagueTopic.includes(:last_replier, :messages, :player).order(replied_at: :desc, id: :desc)
  end

  def show
    @league_topic = LeagueTopic.includes(messages: { player: %i[ photo starts won_games ] }).find(params[:id])
  end
end
