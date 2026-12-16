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

    def sidebar = @settings.sidebar

    def style_sheets(folder) = Copy.new(folder).write(committed(@settings.style_sheet))

    def version_index = committed(@settings.version_index).first&.then { |path, text| IndexTemplate.of(path, text) } || IndexTemplate::DEFAULT

    def front_pages(look) = @settings.root.front_pages { Index.of(look, version_index) }

    def versions = [trunk, *releases]

    def latest = releases.first || trunk

    def latest_folder = @settings.root.latest_folder

    private def committed(path) = path ? trunk.read([path]) : {}

    private def sources = Sources.new(main_page:, excluded: @settings.excluded, sections: sidebar.sections)

    private def trunk = @trunk ||= Trunk.new(git: @git, sources:, folder: @settings.root.trunk_folder)

    private def releases = @releases ||= Releases.new(Release::Tag.all(@git)).to_h.map { |tag, folder| Release.new(git: @git, tag:, sources:, folder:) }
  end
end
