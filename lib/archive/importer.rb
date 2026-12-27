require_relative "announcement_mail"
require_relative "capture"
require_relative "comment_mail"
require_relative "scrubber"

module Archive
  # Reads the archived pages back into the tables that rendered them. What wasn't archived stays blank.
  class Importer
    BATTING = %i[ at_bats singles doubles triples home_runs walks strike_outs rbis ].freeze
    PITCHING = %i[ outs runs hits walks strike_outs home_runs ].freeze
    # Three July 7 games were played by Busch League, whose franchise was later handed to We Got Game. The site
    # filed those stat lines under the old team, so its box scores never showed them. This one is the difference
    # between Shane Roberge's season totals on the archived standings and his box scores. His strike outs are unknown.
    BUSCH_LEAGUE_LINE = { game_id: nil, player_id: 64, team_id: 6, at_bats: 11, singles: 0, doubles: 1, triples: 2, home_runs: 2, walks: 6, strike_outs: 0, rbis: 9 }.freeze
    TEST_COMMENTS = %w[ asdf gmail ].freeze
    RENAMED = { "Justin Rebe" => "The Rebe Rocket" }.freeze

    def initialize(captures:, mail: nil)
      @captures = Dir[File.join(captures, "*")].map { Capture.new(it) }.sort_by(&:time)
      @mail = mail
    end

    def write(dir)
      tables.each do |name, rows|
        next if rows.nil?
        rows = Scrubber.scrub(rows).map { it.transform_keys(&:to_s) }
        File.write(File.join(dir, "#{name}.yml"), rows.map { it.transform_values(&:dup) }.to_yaml(line_width: -1))
        puts "#{name}: #{rows.size}"
      end
    end

    private
      def tables
        { divisions:, teams:, players:, games: box_scores.map { it[:game] }, starts: numbered(:starts) << { id: 1000, **BUSCH_LEAGUE_LINE }, appearances: numbered(:appearances),
          topics:, messages:, comments:, wiki_pages: }
      end

      def all(pattern)
        @captures.select { it.path.match?(pattern) }
      end

      def latest(pattern)
        all(pattern).last
      end

      def id_in(link)
        link["href"][/\d+/].to_i if link
      end

      def names
        @names ||= @captures.reject { it.path.include?("wiki") }.each_with_object({}) do |capture, names|
          capture.doc.css("a[href^='/players/']").each do |link|
            names[id_in(link)] = link.text.squish if link["href"].match?(%r{\A/players/\d+\z}) && link.text.present?
          end
        end
      end

      def player_named(name, among: names.keys)
        among.find { names[it].casecmp?(name.squish) }
      end

      def divisions
        latest(/80_standings\z/).content.css("h1").map { it.text.squish }.grep(/Division\z/).map.with_index(1) { |name, id| { id:, name: name.delete_suffix(" Division") } }
      end

      def division_ids
        @division_ids ||= divisions.each_with_object({}) do |division, ids|
          heading = latest(/80_standings\z/).content.css("h1").find { it.text.squish == "#{division[:name]} Division" }
          heading.at_xpath("following-sibling::table[1]").css("a[href^='/teams/']").each { ids[id_in(it)] = division[:id] }
        end
      end

      def team_names
        @team_names ||= @captures.reject { it.path.include?("wiki") }.each_with_object({}) do |capture, teams|
          capture.doc.css("a[href^='/teams/']").each { |link| teams[id_in(link)] = link.text.squish if link.text.squish.length > 3 }
        end
      end

      def abbreviations
        @abbreviations ||= schedule.css("table.game_results tr").each_with_object({}) do |row, result|
          away, home, score = row.css("> td").first(3).map { it.text.squish }
          next unless score
          result[away], result[home] = score.match(/\A(\S+) \d+ vs\. (\S+) \d+\z/).captures
        end
      end

      def schedule
        latest(/seasons_2007_games\z/).content
      end

      def teams
        team_names.sort.map do |id, name|
          page = latest(/80_teams_#{id}\z/)&.content
          { id:, name:, abbreviation: abbreviations[name], division_id: division_ids[id], **team_details(page) }
        end
      end

      def team_details(page)
        return { owner_id: nil, bio: nil } unless page
        copy = page.at_css("#Copy, #Left, #Info") || page
        owner = copy.css("p").find { it.text.squish.start_with?("Owner:") }
        bio = copy.css("> p").take_while { it != owner }.map { it.text.strip }.reject(&:blank?).join("\n\n")
        { owner_id: id_in(owner&.at_css("a")), bio: bio.presence }
      end

      def players
        listed = latest(/80_players\z/).content.css(".picture_list").each_with_index.to_h do |card, position|
          [ id_in(card.at_css("h3 a")), { position:, team_id: id_in(card.at_css("a[href^='/teams/']")) } ]
        end
        names.sort.map { |id, name| { id:, name:, position: listed.size + id, team_id: nil, photo_id: photo_of(id), **listed.fetch(id, {}), **profile(id) } }
      end

      # Uploads weren't archived, but a few were saved from Flickr with the photo's id still in the filename. This is
      # the player's most recent one that we hold, which may not be the last one they used.
      def photo_of(id)
        all(/80_players\z/).reverse.filter_map { it.content.at_css(".picture_list a[href='/players/#{id}'] img") }
          .map { it["src"][%r{/(\d{9})_}, 1].to_i }.find { it.in?(photo_ids) }
      end

      def photo_ids
        @photo_ids ||= YAML.load_file(Rails.root.join("db/seeds/photos.yml")).pluck("id")
      end

      # Contact and Birthday are left behind on purpose.
      def profile(id)
        details = { bats: nil, throws: nil, pitches: nil, hometown: nil, homepage: nil, bio: nil }
        return details unless page = latest(/80_players_#{id}\z/)&.content

        page.css("#Info > p strong").each do |label|
          key = label.text.delete(":").downcase.to_sym
          details[key] = label.xpath("following-sibling::node()").take_while { it.name != "br" }.map(&:text).join.delete_prefix(":").strip if details.key?(key)
        end
        first_heading = page.at_css("#Info > h2")
        details.merge(bio: page.css("#Info > p").select { it.at_css("strong").nil? && (first_heading.nil? || (it <=> first_heading) == -1) }.map { it.text.strip }.reject(&:blank?).join("\n\n").presence)
      end

      def box_scores
        @box_scores ||= all(/seasons_2007_games_\d+\z/).index_by(&:path).values.map { box_score(it) }.sort_by { it[:game][:id] }
      end

      def box_score(capture)
        id = capture.path[/\d+\z/].to_i
        page = capture.content
        line, *stats = page.css("table.stats").to_a
        away, home = line.css("tr").drop(1).map { |row| { team: id_in(row.at_css("a")), innings: row.css("td").map { it.text.strip }[1..5].map(&:to_i), runs: row.css("td").last.text.to_i } }
        [ away, home ].each { raise "Game #{id}: line score doesn't add up" unless it[:innings].sum == it[:runs] }

        starts, appearances = [], []
        stats.each do |table|
          team_id = team_names.key(table.at_xpath("preceding-sibling::h2[1]").text.squish)
          batting = table.css("th")[1].text == "At Bats"
          table.css("tr").drop(1).each do |row|
            values = row.css("td").map { it.text.strip }.drop(1)
            common = { game_id: id, player_id: id_in(row.at_css("a")), team_id: }
            if batting
              starts << common.merge(BATTING.zip(values.map(&:to_i)).to_h)
            else
              innings, thirds = values.first.split(".").map(&:to_i)
              appearances << common.merge(PITCHING.zip([ innings * 3 + thirds.to_i, *values[1..5].map(&:to_i) ]).to_h)
            end
          end
        end

        among = (appearances + starts).map { it[:player_id] }.uniq
        decisions = page.css("p strong").to_h { [ it.text, it.next.text.delete_prefix(":").squish ] }
        pitcher = ->(label) { decisions[label] && (player_named(decisions[label], among:) || player_named(decisions[label]) || raise("Game #{id}: who is #{decisions[label]}?")) }
        game = { id:, date: Date.parse(page.at_css("h3").text), away_team_id: away[:team], home_team_id: home[:team],
          winning_pitcher_id: pitcher["Win"], losing_pitcher_id: pitcher["Loss"], save_pitcher_id: pitcher["Save"],
          away_innings: away[:innings], home_innings: home[:innings] }
        { game:, starts:, appearances: }
      end

      def numbered(kind)
        box_scores.flat_map { it[kind] }.map.with_index(1) { |row, id| { id:, **row } }
      end

      def topics
        (announcements + league_topics).sort_by { it[:id] }
      end

      def commissioner_id
        player_named("Jordan McKible")
      end

      def announcements
        dated = all(/80__?\z/).to_h { [ id_in(it.content.at_css("h3 a[href^='/announcements/']")), it ] }
        latest(/80_announcements\z/).content.css("li").map do |item|
          created_at = Time.parse("#{item.text[/\A\s*(\w+\s+\d+)/, 1]} 2007 12:00 EDT").utc
          { id: id_in(item.at_css("a")), type: "Announcement", title: item.at_css("a").text.squish, player_id: commissioner_id, created_at:, last_replier_id: nil, replied_at: created_at }
        end.tap { |rows| @announced = dated.slice(*rows.map { it[:id] }) }
      end

      def league_topics
        rows = {}
        all(/80_(forum|league_topics)\z/).each do |capture|
          capture.content.css("tr").each do |row|
            next unless link = row.at_css("td.title a, td a[href^='/league_topics/']")
            author, reply = row.css("td").map { it.text.squish }.last(2)
            ago, replier = reply.split(" by ", 2)
            rows[id_in(link)] = { id: id_in(link), type: "LeagueTopic", title: link.text.squish, player_id: player_named(author), created_at: nil,
              last_replier_id: replier && player_named(replier), replied_at: capture.ago(ago) }
          end
        end
        rows.values
      end

      # Nil without the mail archive, which keeps the existing file: see comments.
      def messages
        return if @mail.blank?
        rows = topics && @announced.filter_map do |topic_id, capture|
          posted = topics.find { it[:id] == topic_id }[:created_at]
          body = capture.content.at_css("h3 a[href^='/announcements/']").parent.xpath("following-sibling::*")
          body = body.drop_while { it["class"] == "meta" }.take_while { it.name.in?(%w[ p ul ol ]) }.reject { it.at_css("a[href*='reply'], a[href^='/announcements/']") }
          { topic_id:, player_id: commissioner_id, body: html(body), created_at: posted } if body.any?
        end
        rows += mailed_announcements(except: rows.pluck(:topic_id))
        rows += all(/80_league_topics_\d+\z/).group_by(&:path).values.map(&:last).flat_map do |capture|
          capture.content.css("table.thread > tr, table.thread > tbody > tr").map do |row|
            link = row.at_css("td.attribution a[href^='/players/']")
            { topic_id: capture.path[/\d+\z/].to_i, player_id: id_in(link), body: html(row.at_css("td.message").children), created_at: capture.ago(row.css("td.attribution p")[1].text) }
          end
        end
        rows.map.with_index(1) { |row, id| { id:, **row } }
      end

      def mailed_announcements(except:)
        lost = announcements.reject { it[:id].in?(except) }
        bodies = AnnouncementMail.in(@mail, titles: lost.pluck(:title))
        lost.filter_map { { topic_id: it[:id], player_id: commissioner_id, body: bodies[it[:title]], created_at: it[:created_at] } if bodies[it[:title]] }
      end

      def html(nodes)
        nodes.map(&:to_html).join.gsub(%r{(href|src)="http://(www\.)?wiffled\.com(?::80)?/}, '\1="/').strip
      end

      # Nil keeps the existing file, so the site can be re-imported without the mail archive to hand.
      def comments
        return if @mail.blank?
        CommentMail.in(@mail).reject { it[:body].in?(TEST_COMMENTS) }.map.with_index(1) do |comment, id|
          sender_id = player_named(RENAMED.fetch(comment[:sender], comment[:sender])) || raise("Who is #{comment[:sender]}?")
          { id:, player_id: comment[:player_id], sender_id:, body: comment[:body], created_at: comment[:created_at] }
        end
      end

      def wiki_pages
        all(/\Awiki\.wiffled\.com_80_wiki_/).group_by(&:path).values.map(&:last).filter_map do |capture|
          slug = capture.path.delete_prefix("wiki.wiffled.com_80_wiki_")
          next if slug.match?(/\A(Special|Wiffled_Wiki|Help|Talk|User|Image)_|\ACurrent_events/)
          { slug:, title: capture.doc.at_css("h1.firstHeading, h1").text.squish, body: wiki_body(capture) }
        end.sort_by { it[:slug] }.map.with_index(1) { |row, id| { id:, **row } }
      end

      def wiki_body(capture)
        body = capture.doc.at_css("#bodyContent").dup
        body.css("#siteSub, #contentSub, #jump-to-nav, #catlinks, .printfooter, .editsection, .visualClear, script").remove
        body.xpath(".//comment()").remove
        html(body.children).gsub(%r{(?:http://wiki\.wiffled\.com(?::80)?)?/wiki/}, "/wiki/")
      end
  end
end
