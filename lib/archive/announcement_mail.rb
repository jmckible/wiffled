require "mail"

module Archive
  # The site mailed every announcement to the league, as plain text or as the HTML Textile made of it.
  class AnnouncementMail
    SENDER = "wiffled@gmail.com"

    # Bodies by title, for the titles asked for. Anything else the site mailed is somebody's private business.
    def self.in(dir, titles:)
      files = IO.popen([ "grep", "-rlF", "--include=*.eml", "Subject: [Wiffled]", dir.to_s ], &:readlines)
      files.map { Mail.read(it.chomp) }.select { it.from == [ SENDER ] }.each_with_object({}) do |mail, bodies|
        title = mail.subject.squish.delete_prefix("[Wiffled] ")
        bodies[title] ||= html(mail) if title.in?(titles)
      end
    end

    def self.html(mail)
      text = mail.decoded.dup.force_encoding("UTF-8").scrub.gsub("\r\n", "\n").strip
      return text if text.start_with?("<p>")
      text.split(/\n\s*\n/).map { "<p>#{ERB::Util.html_escape(it.strip).gsub("\n", "<br>")}</p>" }.join("\n")
    end
  end
end
