# frozen_string_literal: true

require "delegate"

module RDoculous
  class MainPageCopy < SimpleDelegator
    def self.of(files) = files.filter_map { new(it) if it.path == Page::MAIN }

    def path = __getobj__.http_url
  end
end
