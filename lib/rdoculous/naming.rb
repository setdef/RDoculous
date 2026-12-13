# frozen_string_literal: true

module RDoculous
  module Naming
    PAGES = Pages.new(calls: Calls::NONE)

    MODES = { "files" => Files }.freeze

    def self.of(mode, calls) = MODES.fetch(mode, Pages).new(calls:)
  end
end
