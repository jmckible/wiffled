module Archive
  # The original pages carried players' phone numbers and emails. None of it goes into the repo.
  module Scrubber
    EMAIL = /[\w.+-]+@[\w-]+(?:\.[\w-]+)+/
    PHONE = /(?<![\d\/])(?:\(?\d{3}\)?[-. ]?)?\d{3}[-. ]\d{4}(?!\d)/

    def self.scrub(value)
      case value
      when Hash then value.transform_values { scrub(it) }
      when Array then value.map { scrub(it) }
      when String then value.gsub(EMAIL, "[email removed]").gsub(PHONE, "[phone removed]")
      else value
      end
    end
  end
end
