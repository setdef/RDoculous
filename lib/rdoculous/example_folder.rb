# frozen_string_literal: true

module RDoculous
  class ExampleFolder < Data.define(:path, :heading)
    README = "#{Examples::FOLDER}/*/**/README.md".freeze

    def self.all(files) = files.filter_map { |file, text| of(file, text) }

    def self.of(file, text) = (new(path: File.dirname(file).delete_prefix("#{Examples::FOLDER}/"), heading: heading(text)) if Glob.match?(README, file))

    def self.heading(text) = GitHubMarkdown::Choice::MARKDOWN.shared(text).title&.then { Page.plain(it) }

    def title = heading || File.basename(path)

    def group = File.dirname(path)

    def page = RDoc::TopLevel.new("#{Examples::FOLDER}/#{path}/README.md").http_url
  end
end
