class PicturesController < ApplicationController
  def index
    @photos = Photo.order(:id).group_by(&:photographer)
  end
end
