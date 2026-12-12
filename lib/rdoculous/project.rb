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

    def style_sheet = @settings.style_sheet&.then { File.join(root, it) }

    def versions = [Trunk.new(git: @git, root:), *releases]

    def latest = releases.first

    private def releases = @releases ||= Release.all(@git)
  end
end
