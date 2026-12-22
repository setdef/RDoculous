# frozen_string_literal: true

require "erb"
require "uri"

module RDoculous
  module PercentEscapes
    # URI.decode_uri_component raises at a % that isn't the start of an escape,
    # and the URL Standard leaves it as it is.
    LONE = /%(?!\h{2})/

    def self.read(text) = URI.decode_uri_component(text.gsub(LONE, "%25")).scrub

    def self.write(path) = path.split("/").map { ERB::Util.url_encode(it) }.join("/")
  end
end
