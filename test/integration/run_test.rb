# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "delegate"
require "tmpdir"
require_relative "../test_helper"
require_relative "../support/parts"

class RunTest < Minitest::Test
  # The theme calls #folders while RDoc writes a page, so RDoc wraps the fault
  # in an error of its own.
  Failing = Class.new(SimpleDelegator) do
    def initialize(fault)
      super(RDoculous::Sections::DEFAULT)
      @fault = fault
    end

    def folders(*) = raise(@fault)
  end

  Restyled = Class.new(RDoculous::Theme) do
    def self.style_sheets = [File.expand_path("../../LICENSES/MIT-0.txt", __dir__)]
  end

  def setup = @root = Dir.mktmpdir("rdoculous-run-test-")

  def teardown = FileUtils.rm_rf(@root)

  def test_stops_a_build_with_the_error_raised_in_a_page_and_the_label_of_the_version
    error = assert_raises(RDoculous::Error) { render(failing(RDoculous::Error.new("README.md has a fault"))) }

    assert_equal "v1.0: README.md has a fault", error.message
  end

  def test_raises_the_error_rdoc_raised_for_any_other_fault
    error = assert_raises(RDoc::Error) { render(failing(RuntimeError.new("another"))) }

    assert_match(/another/, error.message)
  end

  def test_renders_with_the_theme_the_look_names
    render(look.with(style: RDoculous::Theme::Style.new(theme: Restyled, sheets: [])))

    assert_path_exists File.join(@root, File.basename(Restyled.style_sheets.first))
  end

  private def failing(fault) = look.with(sidebar: RDoculous::Sidebar.new(hidden: [], sections: Failing.new(fault)))

  private def render(look)
    version = Parts::Version.new
    report = RDoculous::Report.new(version:, console: RDoculous::NoConsole::NONE)
    RDoculous::Run.new(look:, report:).render(RDoculous::Docs.new(version:, files: { "README.md" => "# Shop\n" }, sections: RDoculous::Sections::DEFAULT), Pathname(@root))
  end

  private def look
    version = Parts::Version.new
    RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher: RDoculous::Switcher.new(versions: [version], latest: version, current: version))
  end
end
