# frozen_string_literal: true

module RDoculous
  class SearchEntry < Data.define(:file)
    EXAMPLE = "example"

    GUIDE = "guide"

    def self.listed(files) = of(files).select(&:listed?).map(&:to_index)

    def self.of(files) = files.map { new(it) }

    def listed? = example? || guide?

    def example? = file.store.options.examples?

    def guide? = Sources.guide?(name)

    def to_index = { name: label, full_name: label, type:, path: file.path, snippet: PageText.of(file).snippet }

    private def type = example? ? EXAMPLE : GUIDE

    private def label = example? ? name : Page.of(file).plain_title

    private def name = file.store.options.in_version(file.full_name)
  end
end
