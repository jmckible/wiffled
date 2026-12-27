class Message < ApplicationRecord
  belongs_to :player
  belongs_to :topic
end
