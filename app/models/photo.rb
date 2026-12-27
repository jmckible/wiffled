# The id is the photo's Flickr id. db/seeds/photos.yml is kept by hand, and holds only photographers who agreed to it.
class Photo < ApplicationRecord
  def image
    "photos/#{id}.jpg"
  end

  def thumbnail
    "photos/#{id}_thumb.jpg"
  end
end
