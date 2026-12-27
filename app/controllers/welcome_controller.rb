class WelcomeController < ApplicationController
  def index
    @announcement = Announcement.includes(messages: :player).order(id: :desc).first
    @divisions = Division.order(:name)
    @photo = Photo.order("RANDOM()").first
    @players = Player.with_stats.listed.to_a
    @teams = Team.with_stats.group_by(&:division_id)
  end
end
