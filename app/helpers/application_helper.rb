module ApplicationHelper
  # Rendered HTML from the archive: trusted enough to keep its markup, not enough to keep scripts.
  def archived_html(html)
    sanitize html, tags: %w[ a b blockquote br caps code dd div dl dt em h1 h2 h3 h4 hr i li ol p pre span strong table tbody td th tr u ul ], attributes: %w[ class href id ]
  end

  def picture_of(player)
    if player.photo
      tag.div { link_to image_tag(player.photo.thumbnail, alt: player.name), player }
    else
      tag.div "\u00a0", class: "no_picture"
    end
  end

  # Baseball style: .695, 1.428, and 1.00 for a perfect average.
  def rate(number)
    number.infinite? ? "-" : number.to_s.first(5).delete_prefix("0").ljust(4, "0")
  end

  def team_link(team)
    link_to team.abbreviation || team.name, team if team
  end
end
