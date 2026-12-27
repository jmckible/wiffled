namespace :archive do
  desc "Rebuild db/seeds from archive/wayback, plus the site's own notifications in MAIL=dir"
  task import: :environment do
    require "archive/importer"
    Archive::Importer.new(captures: Rails.root.join("archive/wayback"), mail: ENV["MAIL"]).write(Rails.root.join("db/seeds"))
  end
end
