# IDs are the original site's, so archived links to players, teams and games still resolve.
class CreateLeague < ActiveRecord::Migration[8.1]
  def change
    create_table :divisions do |t|
      t.string :name, null: false
    end

    create_table :teams do |t|
      t.string :name, null: false
      t.string :abbreviation
      t.text :bio
      t.references :division
      t.references :owner
    end

    create_table :players do |t|
      t.string :name, null: false
      t.integer :position, null: false
      t.references :team
      t.references :photo
      t.string :bats
      t.string :hometown
      t.string :homepage
      t.string :pitches
      t.string :throws
      t.text :bio
    end

    create_table :games do |t|
      t.date :date, null: false
      t.references :away_team, null: false
      t.references :home_team, null: false
      t.references :winning_pitcher
      t.references :losing_pitcher
      t.references :save_pitcher
      t.json :away_innings, null: false
      t.json :home_innings, null: false
    end

    create_table :starts do |t|
      t.references :game
      t.references :player, null: false
      t.references :team, null: false
      %i[ at_bats singles doubles triples home_runs walks strike_outs rbis ].each { |stat| t.integer stat, null: false, default: 0 }
    end

    create_table :appearances do |t|
      t.references :game, null: false
      t.references :player, null: false
      t.references :team, null: false
      %i[ outs runs hits walks strike_outs home_runs ].each { |stat| t.integer stat, null: false, default: 0 }
    end

    create_table :topics do |t|
      t.string :type, null: false
      t.string :title, null: false
      t.references :player
      t.references :last_replier
      t.datetime :created_at
      t.datetime :replied_at
    end

    create_table :messages do |t|
      t.references :topic, null: false
      t.references :player, null: false
      t.text :body, null: false
      t.datetime :created_at, null: false
    end

    create_table :comments do |t|
      t.references :player, null: false
      t.references :sender, null: false
      t.text :body, null: false
      t.datetime :created_at, null: false
    end

    create_table :photos do |t|
      t.string :title
      t.string :photographer, null: false
    end

    create_table :wiki_pages do |t|
      t.string :slug, null: false, index: { unique: true }
      t.string :title, null: false
      t.text :body, null: false
    end
  end
end
