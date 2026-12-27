require "nokogiri"

module Archive
  # One page as the Wayback Machine saw it. Files are named "<timestamp>_<url with punctuation as _>".
  class Capture
    UNITS = { "minute" => 1.minute, "hour" => 1.hour, "day" => 1.day, "month" => 30.days, "year" => 365.days }.freeze

    attr_reader :path, :time

    def initialize(file)
      @file = file
      timestamp, @path = File.basename(file).split("_", 2)
      @time = Time.strptime("#{timestamp} UTC", "%Y%m%d%H%M%S %Z").utc
    end

    # Rails printed "about 2 months ago", so a post's date is only known relative to its capture.
    def ago(words)
      return time if words.include?("less than")
      count, unit = words.match(/(\d+) (minute|hour|day|month|year)/)&.captures
      count ? time - (count.to_i * UNITS.fetch(unit)) : raise("Can't read #{words.inspect}")
    end

    def content
      @content ||= doc.at_css("#Content") || doc.at_css("#bodyContent") || doc.at_css("#content") || raise("No content in #{path}")
    end

    def doc
      @doc ||= Nokogiri::HTML(File.read(@file, encoding: "UTF-8").scrub, nil, "UTF-8")
    end
  end
end
