# The site is read-only and these files are its only source, so seeding replaces everything.
# `bin/rails archive:import` regenerates them.
ActiveRecord::Base.transaction do
  { "divisions" => Division, "players" => Player, "teams" => Team, "games" => Game, "starts" => Start, "appearances" => Appearance,
    "topics" => Topic, "messages" => Message, "comments" => Comment, "photos" => Photo, "wiki_pages" => WikiPage }.each do |file, model|
    rows = YAML.load_file(Rails.root.join("db/seeds/#{file}.yml"), permitted_classes: [ Date, Time ])
    model.unscoped.delete_all
    model.insert_all!(rows) if rows.any?
  end
end
