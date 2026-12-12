# frozen_string_literal: true

module RDoculous
  class ExampleGroup < Data.define(:name, :examples)
    def title = name&.then { Inflection.title(it, examples.size) }

    def listed(trimming) = trimming.of(titles).list(examples)

    private def titles = [title].compact
  end
end
