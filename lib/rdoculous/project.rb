# frozen_string_literal: true

module RDoculous
  class Project
    def self.at(folder) = of(GitCheckout.at(folder))

    def self.of(checkout) = new(checkout, settings: SettingsFile.new(checkout.root, head: checkout.head).settings)

    def initialize(checkout, settings: Settings::DEFAULT)
      @checkout = checkout
      @settings = settings
    end

    def root = @checkout.root

    def name = @settings.name || File.basename(root)

    def check_links? = @settings.check_links?

    def main_page = MainPage.new(named: @settings.main_page)

    def sidebar = @settings.sidebar

    def style_sheets(folder) = Copy.new(folder).write(committed(@settings.style_sheet))

    def version_index = committed(@settings.version_index).first&.then { |path, text| IndexTemplate.of(path, text) } || IndexTemplate::DEFAULT

    def front_pages(look) = @settings.root.front_pages { Index.of(look, version_index) }

    def versions = all_versions.to_a

    def latest = all_versions.latest

    def latest_folder = all_versions.latest_folder

    private def committed(path) = path ? all_versions.trunk.read([path]) : {}

    private def sources = Sources.new(main_page:, excluded: @settings.excluded, sections: sidebar.sections, documented: @checkout.documented)

    private def all_versions = @all_versions ||= Versions.of(checkout: @checkout, sources:, root: @settings.root)
  end
end
