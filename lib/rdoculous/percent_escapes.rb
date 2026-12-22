# frozen_string_literal: true

require "uri"

module RDoculous
  module PercentEscapes
    # URI.decode_uri_component raises at a % without two hexadecimal digits
    # after it, which the URL Standard's percent-decode leaves as it is.
    LONE = /%(?!\h{2})/

    def self.read(text) = URI.decode_uri_component(text.gsub(LONE, "%25")).scrub
  end
end
