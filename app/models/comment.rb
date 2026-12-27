class Comment < ApplicationRecord
  belongs_to :player
  belongs_to :sender, class_name: "Player"
end
