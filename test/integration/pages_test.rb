require "test_helper"

class PagesTest < ActionDispatch::IntegrationTest
  test "every page renders" do
    paths = %w[ / /forum /announcements /wiki /pictures /players /players/new /teams /seasons/2007/games /standings /login ]
    paths += [ Announcement, LeagueTopic, Player, Team, WikiPage, Game ].flat_map { |model| model.all.map { polymorphic_path(it) } }
    paths.each do |path|
      get path
      assert_response :success, path
      assert_no_match Archive::Scrubber::PHONE, css_select("#Content").text, path
      assert_no_match Archive::Scrubber::EMAIL, css_select("#Content").text, path
    end
  end

  test "pages stay out of search engines and run no scripts" do
    get root_path
    assert_equal "noindex", response.headers["X-Robots-Tag"]
    assert_match "default-src 'none'", response.headers["Content-Security-Policy"]
    assert_empty css_select("script")
  end

  test "a page the archive missed is a 404" do
    get "/players/9999"
    assert_response :not_found
    assert_select "h1", "This page didn't survive"
  end

  test "nothing can be posted" do
    assert_empty Rails.application.routes.routes.map(&:verb).compact_blank - [ "GET" ]
  end
end
