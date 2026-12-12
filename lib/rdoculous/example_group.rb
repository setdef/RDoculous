# frozen_string_literal: true

module RDoculous
  class ExampleGroup < Data.define(:name, :examples)
    def title = name&.then { Inflection.title(it, examples.size) }

    def listed = examples.map { listing(it) }.sort_by(&:order)

    private def listing(example) = ListedExample.new(example:, title: trim.trim(example.title))

    private def trim = TitleTrim.of([title].compact)
  end
end
