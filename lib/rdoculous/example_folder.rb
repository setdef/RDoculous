# frozen_string_literal: true

module RDoculous
  class ExampleFolder < Data.define(:path, :heading)
    README = "examples/*/**/README.md"

    def self.all(files) = files.filter_map { |file, text| of(file, text) }

    def self.of(file, text) = (new(path: File.dirname(file).delete_prefix("#{ExampleViewer::FOLDER}/"), heading: heading(text)) if Glob.match?(README, file))

    def self.heading(text) = GitHubMarkdown::Choice::MARKDOWN.document(text).title&.then { Page.plain(it) }

    def title = heading || File.basename(path)

    def group = File.dirname(path)

    def page = RDoc::TopLevel.new("#{path}/README.md").http_url
  end
end
