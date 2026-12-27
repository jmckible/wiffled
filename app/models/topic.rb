# A topic with no messages is one whose title survived in an index page but whose thread was never archived.
class Topic < ApplicationRecord
  belongs_to :last_replier, class_name: "Player", optional: true
  belongs_to :player, optional: true

  has_many :messages, -> { order(:id) }
end
