# frozen_string_literal: true

module RDoculous
  class ExamplesSection < Data.define(:groups)
    TEMPLATE = Template.read("theme/examples.html.erb")

    def self.of(files) = new(groups: FolderGrouping.groups(ExampleFolder.all(files)))

    def self.shown(files) = of(files).then { it unless it.empty? }

    def empty? = groups.empty?

    def id = "examples-section"

    def title = TitleTrim::SECTION

    def html(prefix) = TEMPLATE.result_with_hash(section: self, prefix:)
  end
end
