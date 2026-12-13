# frozen_string_literal: true

module RDoculous
  class SettingsDocument
    def initialize(document) = @document = document

    def settings = Settings.new(name:, check_links:, style_sheet:, version_index:, main_page:, examples:, excluded:, sidebar:)

    def name = string("name")

    def check_links = @document.get_arg("check-links")&.as_bool != false

    def style_sheet = string("style-sheet")

    def version_index = string("version-index")

    def main_page = string("main-page")

    def examples = @document.get("examples")&.then { ExampleSettings.of(it) } || ExampleSettings::DEFAULT

    def excluded = patterns("exclude")

    def sidebar = Sidebar.new(hidden: patterns("hide"), unsearched:, sections: Sections.of(all("section"), Calls.of(all("call"))))

    def unsearched = PathPattern.all(all("hide").reject { it.flag?("searchable") })

    private def string(name) = @document.get_arg(name)&.as_string

    private def patterns(name) = PathPattern.all(all(name))

    private def all(name) = Setting.by_name(@document).fetch(name, [])
  end
end
