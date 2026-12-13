# frozen_string_literal: true

# The parts of a version that one run of RDoc renders, for a test that places
# a run at one.
module Parts
  # A version labeled v1.0.
  Version = Data.define do
    def label = "v1.0"
    def main_page = RDoculous::MainPage::DEFAULT
  end

  def self.viewer(class_pages: nil) = RDoculous::ExampleViewer.of(Version.new, {}, class_pages)

  def self.docs(sections: RDoculous::Sections::DEFAULT) = RDoculous::Docs.new(version: Version.new, files: {}, navigation: nil, sections:, elsewhere: [])
end
