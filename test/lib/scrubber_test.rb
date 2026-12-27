require "test_helper"

class ScrubberTest < ActiveSupport::TestCase
  test "removes phone numbers and emails at any depth" do
    row = { body: "call 555-0100, (603) 555-0100 or a.b@example.com", tags: [ "603.555.0100" ] }
    assert_equal({ body: "call [phone removed], [phone removed] or [email removed]", tags: [ "[phone removed]" ] }, Archive::Scrubber.scrub(row))
  end

  test "leaves scores, dates and years alone" do
    text = "won 19-14 on 07/07/07 and 6/23/07, season 2007"
    assert_equal text, Archive::Scrubber.scrub(text)
  end
end
