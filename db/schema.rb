# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_27_000001) do
  create_table "appearances", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "player_id", null: false
    t.integer "team_id", null: false
    t.integer "outs", default: 0, null: false
    t.integer "runs", default: 0, null: false
    t.integer "hits", default: 0, null: false
    t.integer "walks", default: 0, null: false
    t.integer "strike_outs", default: 0, null: false
    t.integer "home_runs", default: 0, null: false
    t.index ["game_id"], name: "index_appearances_on_game_id"
    t.index ["player_id"], name: "index_appearances_on_player_id"
    t.index ["team_id"], name: "index_appearances_on_team_id"
  end

  create_table "comments", force: :cascade do |t|
    t.integer "player_id", null: false
    t.integer "sender_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.index ["player_id"], name: "index_comments_on_player_id"
    t.index ["sender_id"], name: "index_comments_on_sender_id"
  end

  create_table "divisions", force: :cascade do |t|
    t.string "name", null: false
  end

  create_table "games", force: :cascade do |t|
    t.date "date", null: false
    t.integer "away_team_id", null: false
    t.integer "home_team_id", null: false
    t.integer "winning_pitcher_id"
    t.integer "losing_pitcher_id"
    t.integer "save_pitcher_id"
    t.json "away_innings", null: false
    t.json "home_innings", null: false
    t.index ["away_team_id"], name: "index_games_on_away_team_id"
    t.index ["home_team_id"], name: "index_games_on_home_team_id"
    t.index ["losing_pitcher_id"], name: "index_games_on_losing_pitcher_id"
    t.index ["save_pitcher_id"], name: "index_games_on_save_pitcher_id"
    t.index ["winning_pitcher_id"], name: "index_games_on_winning_pitcher_id"
  end

  create_table "messages", force: :cascade do |t|
    t.integer "topic_id", null: false
    t.integer "player_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.index ["player_id"], name: "index_messages_on_player_id"
    t.index ["topic_id"], name: "index_messages_on_topic_id"
  end

  create_table "photos", force: :cascade do |t|
    t.string "title"
    t.string "photographer", null: false
  end

  create_table "players", force: :cascade do |t|
    t.string "name", null: false
    t.integer "position", null: false
    t.integer "team_id"
    t.integer "photo_id"
    t.string "bats"
    t.string "hometown"
    t.string "homepage"
    t.string "pitches"
    t.string "throws"
    t.text "bio"
    t.index ["photo_id"], name: "index_players_on_photo_id"
    t.index ["team_id"], name: "index_players_on_team_id"
  end

  create_table "starts", force: :cascade do |t|
    t.integer "game_id"
    t.integer "player_id", null: false
    t.integer "team_id", null: false
    t.integer "at_bats", default: 0, null: false
    t.integer "singles", default: 0, null: false
    t.integer "doubles", default: 0, null: false
    t.integer "triples", default: 0, null: false
    t.integer "home_runs", default: 0, null: false
    t.integer "walks", default: 0, null: false
    t.integer "strike_outs", default: 0, null: false
    t.integer "rbis", default: 0, null: false
    t.index ["game_id"], name: "index_starts_on_game_id"
    t.index ["player_id"], name: "index_starts_on_player_id"
    t.index ["team_id"], name: "index_starts_on_team_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.string "abbreviation"
    t.text "bio"
    t.integer "division_id"
    t.integer "owner_id"
    t.index ["division_id"], name: "index_teams_on_division_id"
    t.index ["owner_id"], name: "index_teams_on_owner_id"
  end

  create_table "topics", force: :cascade do |t|
    t.string "type", null: false
    t.string "title", null: false
    t.integer "player_id"
    t.integer "last_replier_id"
    t.datetime "created_at"
    t.datetime "replied_at"
    t.index ["last_replier_id"], name: "index_topics_on_last_replier_id"
    t.index ["player_id"], name: "index_topics_on_player_id"
  end

  create_table "wiki_pages", force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.text "body", null: false
    t.index ["slug"], name: "index_wiki_pages_on_slug", unique: true
  end
end
