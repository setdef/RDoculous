# frozen_string_literal: true

# The parts of a version that one run of RDoc renders, for a test that places
# a run at one.
module Parts
  # A version labeled v1.0.
  Version = Data.define do
    def label = "v1.0"
    def main_page = RDoculous::MainPage::DEFAULT
  end

  def self.docs(sections: RDoculous::Sections::DEFAULT) = RDoculous::Docs.new(version: Version.new, files: {}, sections:)

  # The docs of a version whose one section, over examples/, gives its Ruby
  # files listings.
  def self.examples = docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "examples/**"), file_types: RDoculous::FileTypes::RUBY)]))

  # The docs of a version whose one section, over demos/, gives its
  # JavaScript files listings.
  def self.scripts = docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_types: RDoculous::FileTypes.new(extensions: %w[.js]))]))
end
