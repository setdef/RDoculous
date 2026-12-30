# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class SettingsFileTest < Minitest::Test
  def setup = @root = Dir.mktmpdir("rdoculous-settings-test-")

  def teardown = FileUtils.rm_rf(@root)

  def test_gives_the_defaults_without_a_settings_file = assert_equal RDoculous::Settings::DEFAULT, settings

  def test_s_defaults_name_nothing_and_check_links = assert_equal [nil, true], [RDoculous::Settings::DEFAULT.name, RDoculous::Settings::DEFAULT.check_links?]

  def test_s_defaults_add_no_style_sheet = assert_nil RDoculous::Settings::DEFAULT.appearance.style_sheet

  def test_s_defaults_give_no_version_index = assert_nil RDoculous::Settings::DEFAULT.appearance.version_index

  def test_s_defaults_name_no_main_page = assert_equal RDoculous::MainPage::DEFAULT, RDoculous::Settings::DEFAULT.main_page

  def test_puts_the_front_page_at_the_site_s_root_by_default = assert_equal RDoculous::Root::FrontPage.new, RDoculous::Settings::DEFAULT.root

  def test_reads_a_root_of_index_as_the_front_page = assert_equal RDoculous::Root::FrontPage.new, settings(%(root index\n)).root

  def test_reads_a_root_of_trunk_as_trunk_s_docs = assert_equal RDoculous::Root::TrunkDocs.new, settings(%(root trunk\n)).root

  def test_reads_a_root_of_latest_as_the_latest_version_s_docs = assert_equal RDoculous::Root::LatestDocs.new, settings(%(root latest\n)).root

  def test_s_defaults_leave_no_release_out = assert_equal RDoculous::NoOldestVersion::NONE, RDoculous::Settings::DEFAULT.releases.oldest_version

  def test_reads_the_oldest_version = assert_equal RDoculous::OldestVersion.of("1.0.0"), settings(%(oldest-version "1.0.0"\n)).releases.oldest_version

  def test_reads_no_oldest_version_without_the_setting = assert_equal RDoculous::NoOldestVersion::NONE, settings(%(name "Shop"\n)).releases.oldest_version

  def test_stops_with_the_line_of_an_oldest_version_that_rubygems_can_t_read = assert_equal ".config/rdoculous/config.kdl:2: oldest-version takes a version as RubyGems reads it, such as 1.2.3, and \"v1.0.0\" isn't one", failure(%(name "Shop"\noldest-version "v1.0.0"\n))

  def test_stops_on_an_oldest_version_that_is_empty = assert_match(/:1: oldest-version takes a version .* and "" isn't one\z/, failure(%(oldest-version ""\n)))

  def test_stops_on_an_oldest_version_given_in_the_file_that_config_gives = assert_equal "site.kdl:1: oldest-version takes a version as RubyGems reads it, such as 1.2.3, and \"latest\" isn't one", given_failure("site.kdl", %(oldest-version "latest"\n))

  def test_s_project_has_the_releases_the_oldest_version_admits_and_trunk = in_repository(%(oldest-version "1.1.0"\n), tags: %w[v1.0.0 v1.1.0.rc1 v1.1.0 v2.0.0]) { assert_equal %w[trunk v2.0.0 v1.1.0], it.versions.map(&:label) }

  def test_s_project_has_every_release_without_an_oldest_version = in_repository(%(name "Shop"\n), tags: %w[v1.0.0 v1.1.0.rc1]) { assert_equal %w[trunk v1.1.0.rc1 v1.0.0], it.versions.map(&:label) }

  def test_s_defaults_take_tags_of_v_and_a_version_as_releases = assert_equal RDoculous::ReleaseTags.of(%w[v*]), RDoculous::Settings::DEFAULT.releases.tags

  def test_reads_each_form_of_tag = assert_equal RDoculous::ReleaseTags.of(%w[usage_lib/v* usage-lib/v*]), settings(%(tags "usage_lib/v*" "usage-lib/v*"\n)).releases.tags

  def test_stops_with_the_line_of_a_form_of_tag_without_a_star = assert_match(%r{\A\.config/rdoculous/config\.kdl:2: tags takes .* and "url/v" isn't one\z}, failure(%(name "Shop"\ntags "url/v"\n)))

  def test_stops_on_a_tags_setting_without_a_form = assert_match(/:1: tags /, failure("tags\n"))

  def test_stops_on_a_second_tags_setting = assert_match(/:2: .*tags/, failure(%(tags "v*"\ntags "url/v*"\n)))

  def test_s_project_has_the_releases_of_the_tags_it_names_by_their_numbers = in_repository(%(tags "url/v*"\n), tags: %w[v3.0.0 url/v1.0.0 url/v1.1.0 form/v2.0.0]) { assert_equal [%w[trunk trunk], %w[v1.1.0 v1.1], %w[v1.0.0 v1.0]], it.versions.map { |version| [version.label, version.folder.path] } }

  def test_has_a_folder_for_each_minor_version_by_default = assert_equal RDoculous::Lineup::NAMED.fetch("minor"), RDoculous::Settings::DEFAULT.releases.lineup

  def test_reads_versions_as_the_series_of_releases_with_folders = assert_equal(
    [RDoculous::MajorVersion, RDoculous::MinorVersion, RDoculous::PatchVersion],
    %w[major minor patch].map { settings(%(versions #{it}\n)).releases.selection.series.level }
  )

  def test_reads_versions_latest_and_trunk_as_releases_without_series = assert_equal RDoculous::NoSeries::NONE, settings(%(versions latest-and-trunk\n)).releases.selection.series

  def test_reads_versions_trunk_as_trunk_alone = assert_same RDoculous::NoSelection::NONE, settings(%(versions trunk\n)).releases.selection

  def test_reads_versions_trunk_with_a_root_of_index_or_trunk = assert_equal [RDoculous::Lineup::NAMED.fetch("trunk")] * 2, %w[index trunk].map { settings(%(versions trunk\nroot #{it}\n)).releases.lineup }

  def test_stops_with_the_line_of_a_root_of_latest_with_versions_trunk = assert_equal ".config/rdoculous/config.kdl:2: root latest puts the latest release's docs at the site's root, and versions trunk leaves every release out of the site; write root trunk to put trunk's docs there", failure(%(versions trunk\nroot latest\n))

  def test_reads_versions_latest_as_the_latest_version_alone = assert_equal RDoculous::LatestVersion, settings(%(versions latest\n)).releases.lineup.listing

  def test_stops_with_the_line_of_a_root_of_trunk_with_versions_latest = assert_equal ".config/rdoculous/config.kdl:1: root trunk puts trunk's docs at the site's root, and versions latest leaves trunk out of the site; write root latest to put the latest release's docs there", failure(%(root trunk\nversions latest\n))

  def test_reads_the_main_page = assert_equal RDoculous::MainPage.new(names: ["profile/README.md"]), settings(%(main-page "profile/README.md"\n)).main_page

  def test_stops_with_the_line_of_an_examples_setting = assert_equal ".config/rdoculous/config.kdl:2: RDoculous has no setting named examples", failure(%(name "Shop"\nexamples {\n  group "app_*"\n}\n))

  def test_reads_the_patterns_of_every_exclude_setting = assert_equal %w[AGENTS.md CLAUDE.md docs/drafts/**], settings(%(exclude "AGENTS.md" "CLAUDE.md"\nexclude "docs/drafts/**"\n)).excluded.map(&:text)

  def test_reads_the_patterns_of_every_hide_setting = assert_equal %w[AGENTS.md docs/archived/**], settings(%(hide "AGENTS.md"\nhide "docs/archived/**"\n)).sidebar.hidden.map(&:text)

  def test_stops_with_the_line_of_a_hide_with_searchable = assert_equal ".config/rdoculous/config.kdl:2: hide can't have a property", failure(%(name "Shop"\nhide "examples/verify_*" searchable=#true\n))

  def test_reads_each_section_in_order = assert_equal(
    [RDoculous::Section.new(title: "For Contributors", pattern: RDoculous::PathPattern.new(text: "docs/contributors/**")), RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "docs/tutorials/**")), RDoculous::CatchAllSection.new(title: "Learn More")],
    settings(%(section "For Contributors" path="docs/contributors/**"\nsection path="docs/tutorials/**"\nsection "Learn More"\n)).sidebar.sections.all
  )

  def test_gives_each_section_the_calls_inside_it_and_those_at_the_top = assert_equal(
    ["Detailed Info", "Reference", "Reference"],
    settings(%(call (regex)#"^Old "# ""\nsection "Guides" path="docs/**" {\n  call "reference" "Detailed Info"\n}\nsection "Learn More"\nsection path="lib/**"\n)).sidebar.sections.all.map { it.naming.calls.folder(%w[docs reference]) }
  )

  def test_gives_the_pages_section_the_calls_at_the_top = assert_equal "Start Here", settings(%(call "**/README.md" "Start Here"\n)).sidebar.sections.catch_all.naming.calls.then { RDoculous::Page.new(path: "docs/README_md.html", title: "Docs", file: "docs/README.md").anchor_text(it) }

  def test_stops_with_the_line_of_a_call_at_the_top_whose_regular_expression_doesn_t_compile = assert_equal ".config/rdoculous/config.kdl:2: call takes a regular expression after (regex), and [a isn't one", failure(%(name "Shop"\ncall (regex)#"[a"# ""\n))

  def test_stops_with_the_line_of_a_call_whose_regular_expression_doesn_t_compile = assert_equal(
    ".config/rdoculous/config.kdl:3: call takes a regular expression after (regex), and ( isn't one",
    failure(%[call (regex)#"^a"# "b"\nsection "Guides" path="docs/**" {\n  call (regex)#"("# ""\n}\n])
  )

  def test_stops_with_the_line_of_a_call_in_a_group_whose_regular_expression_doesn_t_compile = assert_equal(
    ".config/rdoculous/config.kdl:3: call takes a regular expression after (regex), and ( isn't one",
    failure(%[section path="demos/**" {\n  group path="app_*" {\n    call (regex)#"("# ""\n  }\n}\n])
  )

  def test_s_defaults_hide_nothing = assert_equal RDoculous::Sidebar::DEFAULT, RDoculous::Settings::DEFAULT.sidebar

  def test_s_project_gives_the_sidebar_of_its_settings = in_repository(%(hide "AGENTS.md"\n)) { assert_equal [RDoculous::PathPattern.new(text: "AGENTS.md")], it.sidebar.hidden }

  def test_renders_with_rdoculous_s_theme_by_default = assert_equal RDoculous::Theme, RDoculous::Settings::DEFAULT.appearance.theme

  def test_reads_a_theme_of_aliki_as_rdoculous_s_theme = assert_equal RDoculous::Theme, settings(%(theme aliki\n)).appearance.theme

  def test_reads_a_theme_of_folio_as_the_folio_theme = assert_equal RDoculous::Theme::Folio, settings(%(theme folio\n)).appearance.theme

  def test_reads_a_theme_of_kumiko_as_the_kumiko_theme = assert_equal RDoculous::Theme::Kumiko, settings(%(theme kumiko\n)).appearance.theme

  def test_s_project_styles_its_pages_with_its_theme_and_its_style_sheet = in_repository(%(theme folio\nstyle-sheet "doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }) do |project|
    Dir.mktmpdir { |folder| assert_equal RDoculous::Theme::Style.new(theme: RDoculous::Theme::Folio, sheets: [File.join(File.realpath(folder), "doc/custom.css")]), project.appearance.style(File.realpath(folder)) }
  end

  def test_s_defaults_exclude_nothing = assert_empty RDoculous::Settings::DEFAULT.excluded

  def test_reads_the_project_s_name = assert_equal "The Shop", settings(%(name "The Shop"\n)).name

  def test_reads_check_links_turned_on = assert settings("check-links #true\n").check_links?

  def test_reads_check_links_turned_off = refute settings("check-links #false\n").check_links?

  def test_s_defaults_give_no_canonical_root = assert_same RDoculous::NoCanonicalRoot::NONE, RDoculous::Settings::DEFAULT.canonical_root

  def test_reads_the_canonical_root = assert_equal RDoculous::CanonicalRoot.new("https://example.com/docs/"), settings(%(canonical-root "https://example.com/docs/"\n)).canonical_root

  def test_stops_with_the_line_of_a_canonical_root_that_isn_t_an_address = assert_equal ".config/rdoculous/config.kdl:2: canonical-root takes the http or https address of a folder, such as https://example.com/docs/, and \"docs/\" isn't one", failure(%(name "Shop"\ncanonical-root "docs/"\n))

  def test_s_project_gives_the_canonical_root_of_its_settings = in_repository(%(canonical-root "https://example.com/"\n)) { assert_equal RDoculous::CanonicalRoot.new("https://example.com/"), it.canonical_root }

  def test_leaves_what_a_file_doesn_t_set_at_its_default = assert_equal RDoculous::Settings::DEFAULT, settings("// Nothing yet.\n")

  def test_stops_with_each_line_that_doesn_t_match_the_schema = assert_equal(
    ".config/rdoculous/config.kdl:2: name takes a string, not 7\n.config/rdoculous/config.kdl:3: RDoculous has no setting named colour",
    failure(%(// The shop's settings.\nname 7\ncolour red\n))
  )

  def test_stops_with_the_line_of_each_fault_in_text_that_isn_t_kdl = assert_equal(
    ".config/rdoculous/config.kdl isn't KDL\n.config/rdoculous/config.kdl:3: No closing '}' for child block\n.config/rdoculous/config.kdl:3: Closing '}' was not found after nodes",
    failure(%(name "Shop"\n\ncheck-links #true {\n))
  )

  def test_stops_on_a_file_that_isn_t_utf_8 = assert_equal ".config/rdoculous/config.kdl isn't UTF-8 text", failure("name \"caf\xE9\"\n".b)

  def test_counts_lines_by_bytes = assert_equal ".config/rdoculous/config.kdl:2: name takes a string, not 1", failure(%(// Café \u{1F38A}\nname 1\n))

  def test_stops_with_the_line_of_a_style_sheet_that_no_file_of_the_project_is = assert_equal(
    ".config/rdoculous/config.kdl:2: style-sheet takes the path of a plain file in the commit that HEAD points to, and doc/missing.css isn't one",
    stopped(%(name "Shop"\nstyle-sheet "doc/missing.css"\n))
  )

  def test_stops_with_every_mistake_at_once_whichever_kinds_they_are = assert_equal(
    ["4: style-sheet", "7: version-index", "2: call", "1: tags", "3: oldest-version", "8: canonical-root", "6: root"],
    stopped(%(tags "v"\ncall (regex)"[a" ""\noldest-version "abc"\nstyle-sheet "nope.css"\nversions "trunk"\nroot "latest"\nversion-index "nope.erb"\ncanonical-root "docs/"\n)).lines.map { it[/config\.kdl:(\d+: [\w-]+)/, 1] }
  )

  def test_stops_on_a_style_sheet_that_leads_out_of_the_project = assert_match(/\.css isn't one\z/, stopped(%(style-sheet "../outside.css"\n)))

  def test_stops_on_a_style_sheet_given_by_its_full_path = assert_match(/:1: style-sheet takes/, stopped(%(style-sheet "ROOT/doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }))

  def test_stops_on_a_style_sheet_that_git_ignores = assert_match(%r{:1: style-sheet takes .*doc/custom\.css isn't one\z}, stopped(%(style-sheet "doc/custom.css"\n), files: { ".gitignore" => "doc/custom.css\n", "doc/custom.css" => "body {}\n" }))

  def test_stops_on_a_style_sheet_that_is_a_symbolic_link_to_a_file_outside_the_project = assert_match(%r{:1: style-sheet takes .*doc/custom\.css isn't one\z}, stopped(%(style-sheet "doc/custom.css"\n), files: { "doc/.keep" => "" }, link: ["doc/custom.css", __FILE__]))

  def test_stops_on_a_style_sheet_that_is_a_folder = assert_match(/:1: style-sheet takes .*doc isn't one\z/, stopped(%(style-sheet "doc"\n), files: { "doc/custom.css" => "body {}\n" }))

  def test_s_project_writes_the_committed_file_of_its_style_sheet_into_a_folder = in_repository(%(style-sheet "doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }) do |project|
    Dir.mktmpdir { |folder| assert_equal [File.join(File.realpath(folder), "doc/custom.css")], project.appearance.style(File.realpath(folder)).sheets.each { |path| assert_equal "body {}\n", File.read(path) } }
  end

  def test_s_project_leaves_an_uncommitted_edit_of_its_style_sheet_out_of_the_folder = in_repository(%(style-sheet "doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }) do |project|
    File.write(File.join(project.root, "doc/custom.css"), ".UNCOMMITTED {}\n")
    Dir.mktmpdir { |folder| assert_equal ["body {}\n"], project.appearance.style(folder).sheets.map { File.read(it) } }
  end

  def test_stops_on_a_style_sheet_missing_from_a_folder_that_no_repository_holds
    write(@root, %(style-sheet "doc/custom.css"\n))

    assert_equal ".config/rdoculous/config.kdl:1: style-sheet takes the path of a plain file in the project's folder, and doc/custom.css isn't one", assert_raises(RDoculous::Error) { RDoculous::Project.of(RDoculous::Checkout.at(@root, output: File.join(@root, "tmp/site"))) }.message
  end

  def test_s_project_writes_the_style_sheet_of_a_folder_that_no_repository_holds_as_the_folder_has_it
    write(@root, %(style-sheet "doc/custom.css"\n))
    FileUtils.mkdir_p(File.join(@root, "doc"))
    File.write(File.join(@root, "doc/custom.css"), "body {}\n")

    Dir.mktmpdir { |folder| assert_equal ["body {}\n"], RDoculous::Project.of(RDoculous::Checkout.at(@root, output: File.join(@root, "tmp/site"))).appearance.style(folder).sheets.map { File.read(it) } }
  end

  def test_s_project_reads_no_git_for_a_style_sheet_without_a_setting = assert_empty RDoculous::Project.new(RDoculous::GitCheckout.new(root: File.join(@root, "missing"))).appearance.style(@root).sheets

  def test_s_project_gives_its_versions_the_main_page_of_its_settings = in_repository(%(main-page "profile/README.md"\n)) { assert_equal RDoculous::MainPage.new(names: ["profile/README.md"]), it.versions.first.main_page }

  def test_s_project_names_no_main_page_without_a_setting = in_repository(nil) { assert_equal RDoculous::MainPage::DEFAULT, it.versions.first.main_page }

  def test_stops_with_the_line_of_a_version_index_that_no_file_of_the_project_is = assert_equal(
    ".config/rdoculous/config.kdl:2: version-index takes the path of a plain file in the commit that HEAD points to, and docs/missing.html.erb isn't one",
    stopped(%(name "Shop"\nversion-index "docs/missing.html.erb"\n))
  )

  def test_s_project_renders_the_committed_template_of_its_version_index = in_repository(%(version-index "docs/index.html.erb"\n), files: { "docs/index.html.erb" => "<%= name %> docs\n" }) do |project|
    File.write(File.join(project.root, "docs/index.html.erb"), "Uncommitted\n")

    assert_equal "Shop docs\n", project.appearance.index_template.render(name: "Shop", versions: [])
  end

  def test_s_project_renders_rdoculous_s_template_without_a_version_index = in_repository(nil) { assert_equal RDoculous::IndexTemplate::DEFAULT, it.appearance.index_template }

  def test_s_project_puts_trunk_at_the_site_s_root_with_a_root_of_trunk = in_repository(%(root trunk\n)) { assert_equal RDoculous::SiteFolder::ROOT, it.versions.first.folder }

  def test_s_project_puts_trunk_in_its_folder_without_a_root_setting = in_repository(nil) { assert_equal RDoculous::Trunk::FOLDER, it.versions.first.folder }

  def test_s_project_has_no_front_page_with_a_root_of_trunk = in_repository(%(root trunk\n)) { assert_empty it.front_pages(nil) }

  def test_s_project_has_no_front_page_with_a_root_of_latest = in_repository(%(root latest\n)) { assert_empty it.front_pages(nil) }

  def test_s_project_has_its_front_page_without_a_root_setting = in_repository(nil) { assert_equal [RDoculous::Index, RDoculous::MarkdownFiles::FrontPage, RDoculous::SiteFile], it.front_pages(look(it)).map(&:class) }

  def test_s_project_styles_its_pages_with_the_theme_its_settings_name = in_repository(%(theme folio\n)) { assert_equal RDoculous::Theme::Style.new(theme: RDoculous::Theme::Folio, sheets: []), it.appearance.style(@root) }

  def test_s_project_s_look_renders_with_the_theme_its_settings_name = in_repository(%(theme folio\n)) { assert_equal RDoculous::Theme::Folio, RDoculous::Theme::Look.of(it, @root, RDoculous::SharedFiles::InTheSite).style.theme }

  def test_s_project_has_no_style_sheet_without_a_setting = in_repository(nil) { assert_empty it.appearance.style(@root).sheets }

  def test_s_project_takes_its_name_from_the_settings_file = in_repository(%(name "The Shop"\n)) { assert_equal "The Shop", it.name.to_s }

  def test_s_project_is_named_for_its_folder_without_a_name_setting = in_repository("check-links #true\n") { assert_equal File.basename(it.root), it.name.to_s }

  def test_s_project_checks_links_when_its_settings_turn_the_check_on = in_repository("check-links #true\n") { assert_predicate it, :check_links? }

  def test_s_project_checks_links_without_settings = in_repository(nil) { assert_predicate it, :check_links? }

  def test_s_project_leaves_links_unchecked_when_its_settings_turn_the_check_off = in_repository("check-links #false\n") { refute_predicate it, :check_links? }

  def test_s_given_file_reports_each_fault_at_the_path_given = assert_equal "site.kdl:2: name takes a string, not 7", given_failure("site.kdl", %(// The shop's settings.\nname 7\n))

  def test_s_given_file_stops_on_a_folder = assert_equal "--config takes the path of a file, and settings isn't one", given_failure("settings", nil)

  def test_s_given_file_reads_the_style_sheet_from_the_project
    repository = Repository.new.write("README.md" => "# Shop\n", "doc/custom.css" => "body {}\n").commit
    File.write(File.join(@root, "site.kdl"), %(style-sheet "doc/custom.css"\n))
    checkout = RDoculous::Checkout.at(repository.root, output: "doc")
    project = RDoculous::Project.of(checkout, RDoculous::SettingsFile::Choice.new(path: "site.kdl", folder: @root).file(checkout, RDoculous::SettingPlaces::OfAProject))

    Dir.mktmpdir { |folder| assert_equal ["body {}\n"], project.appearance.style(folder).sheets.map { File.read(it) } }
  ensure
    repository&.delete
  end

  private def look(project) = RDoculous::Theme::Look.new(project: project.name, switcher: RDoculous::Switcher.of(project))

  private def settings(text = nil)
    write(@root, text) if text
    RDoculous::SettingsFile.in(RDoculous::GitCheckout.new(root: @root)).settings
  end

  private def failure(text) = assert_raises(RDoculous::Error) { settings(text) }.message

  private def given_failure(path, text)
    file = File.join(@root, path)
    text ? File.binwrite(file, text) : FileUtils.mkdir_p(file)
    assert_raises(RDoculous::Error) { RDoculous::SettingsFile::Choice.new(path:, folder: @root).file(RDoculous::GitCheckout.new(root: @root), RDoculous::SettingPlaces::OfAProject).settings }.message
  end

  private def write(root, text)
    file = File.join(root, RDoculous::SettingsFile::PATH)
    FileUtils.mkdir_p(File.dirname(file))
    File.binwrite(file, text)
  end

  private def in_repository(text, files: {}, tags: [])
    repository = Repository.new.write("README.md" => "# Shop\n").commit
    repository.write(files).commit
    tags.each { repository.git("tag", it) }
    write(repository.root, text) if text
    yield RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc"))
  ensure
    repository&.delete
  end

  private def stopped(text, files: {}, link: nil)
    repository = Repository.new.write({ "README.md" => "# Shop\n", **files })
    File.symlink(link.last, File.join(repository.root, link.first)) if link
    repository.commit
    write(repository.root, text.sub("ROOT", repository.root))
    assert_raises(RDoculous::Error) { RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc")) }.message
  ensure
    repository&.delete
  end
end

require_relative "../support/repository"
