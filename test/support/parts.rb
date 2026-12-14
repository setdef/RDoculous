# frozen_string_literal: true

# The parts of a version that one run of RDoc renders, for a test that places
# a run at one.
module Parts
  # A version labeled v1.0.
  Version = Data.define do
    def label = "v1.0"
    def main_page = RDoculous::MainPage::DEFAULT
  end

  # A part whose run writes into the examples folder of the version's docs,
  # and gives each Ruby example a listing.
  Placed = Data.define(:class_pages) do
    def folders = ["examples"]
    def listing?(path) = RDoculous::Examples.source?(path)
  end

  def self.placed(class_pages: nil) = Placed.new(class_pages:)

  def self.docs(sections: RDoculous::Sections::DEFAULT) = RDoculous::Docs.new(version: Version.new, files: {}, navigation: nil, sections:)

  # The docs of a version whose one section, over demos/, gives its
  # JavaScript files listings.
  def self.scripts = docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_types: RDoculous::FileTypes.new(extensions: %w[.js]))]))
end
