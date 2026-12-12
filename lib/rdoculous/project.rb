# frozen_string_literal: true

module RDoculous
  class Project
    def self.at(folder)
      root = Git.new(folder).run("rev-parse", "--show-toplevel").chomp
      new(root, settings: SettingsFile.new(root).settings)
    end

    attr_reader :root

    def initialize(root, settings: Settings::DEFAULT)
      @root = root
      @git = Git.new(root)
      @settings = settings
    end

    def name = @settings.name || File.basename(root)

    def check_links? = @settings.check_links?

    def main_page = MainPage.new(named: @settings.main_page)

    def examples = @settings.examples

    def style_sheets = [@settings.style_sheet].compact.map { File.join(root, it) }

    def versions = [Trunk.new(git: @git, root:, main_page:), *releases]

    def latest = releases.first

    private def releases = @releases ||= Release.all(@git, main_page:)
  end
end
