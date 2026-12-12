# frozen_string_literal: true

module RDoculous
  class ExamplesSection < Data.define(:groups, :trimming)
    TEMPLATE = Template.read("theme/examples.html.erb")

    def self.of(files, settings) = new(groups: settings.grouped(ExampleFolder.all(files)), trimming: settings.trimming)

    def self.shown(files, settings) = of(files, settings).then { it unless it.empty? }

    def empty? = groups.empty?

    def id = "examples-section"

    def title = TitleTrim::SECTION

    def html(prefix) = TEMPLATE.result_with_hash(section: self, prefix:)
  end
end
