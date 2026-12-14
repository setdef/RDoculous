# frozen_string_literal: true

require "erb"

module RDoculous
  class SourcePage < Page
    def anchor_text(calls) = ERB::Util.h(calls.source(file))
  end
end
