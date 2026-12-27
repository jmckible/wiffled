require "mail"

module Archive
  # The site emailed each profile comment to its subject. Those mails are the only copy of most of them.
  class CommentMail
    BODY = %r{\A(?<sender>[^\n]+) wrote:\n\n(?<body>.+?)\n+http://wiffled\.com/players?/(?<player>\d+)\s*\z}m

    def self.in(dir)
      files = IO.popen([ "grep", "-rlF", "--include=*.eml", "Subject: [Wiffled] New comment from", dir.to_s ], &:readlines)
      files.filter_map { new(Mail.read(it.chomp)).to_h }.uniq { it.values_at(:player_id, :sender, :body) }.sort_by { it[:created_at] }
    end

    def initialize(mail)
      @mail = mail
    end

    # Nil for anything that isn't the notifier's own template, such as a personal reply.
    def to_h
      text = (@mail.text_part || @mail).decoded.dup.force_encoding("UTF-8").scrub.gsub("\r\n", "\n").strip
      if match = text.match(BODY)
        { player_id: match[:player].to_i, sender: match[:sender].squish, body: match[:body].strip, created_at: @mail.date.to_time.utc }
      end
    end
  end
end
