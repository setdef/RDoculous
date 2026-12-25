# frozen_string_literal: true

require "delegate"

module RDoculous
  class MainPageCopy < SimpleDelegator
    include Titled

    def self.of(files) = files.filter_map { new(it) if it.path == Page::MAIN }

    def file = __getobj__

    def path = file.http_url

    def description = formatter.convert(file.parse(comment))

    def formatter = @formatter ||= RDoc::Markup::ToHtmlCrossref.new(path, file)
  end
end
