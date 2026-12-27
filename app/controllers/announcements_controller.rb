class AnnouncementsController < ApplicationController
  def index
    @announcements = Announcement.order(id: :desc)
  end

  def show
    @announcement = Announcement.includes(messages: :player).find(params[:id])
  end
end
