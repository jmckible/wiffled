class WikiPage < ApplicationRecord
  def to_param
    slug
  end
end
