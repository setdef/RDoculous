# frozen_string_literal: true

module Destinations
  def self.to(pages, hosting: RDoculous::NoHosting::NONE) = RDoculous::MarkdownFiles::Destinations.new(pages:, sources: RDoculous::MarkdownFiles::SourceLinks.new(hosting:))
end
