# frozen_string_literal: true

require_relative "test_helper"

class SettingsFileTest < Minitest::Test
  def setup = @root = Dir.mktmpdir("rdoculous-settings-test-")

  def teardown = FileUtils.rm_rf(@root)

  def test_gives_the_defaults_without_a_settings_file = assert_equal RDoculous::Settings::DEFAULT, settings

  def test_s_defaults_name_nothing_and_check_links = assert_equal [nil, true], [RDoculous::Settings::DEFAULT.name, RDoculous::Settings::DEFAULT.check_links?]

  def test_s_defaults_add_no_style_sheet = assert_nil RDoculous::Settings::DEFAULT.style_sheet

  def test_s_defaults_give_no_version_index = assert_nil RDoculous::Settings::DEFAULT.version_index

  def test_s_defaults_name_no_main_page = assert_nil RDoculous::Settings::DEFAULT.main_page

  def test_reads_the_main_page = assert_equal "profile/README.md", settings(%(main-page "profile/README.md"\n)).main_page

  def test_reads_the_examples_settings = assert_equal(
    RDoculous::ExampleSettings.new(groups: [RDoculous::ExamplePattern.new(text: "app_*")], trim_titles: false),
    settings(%(examples trim-titles=#false {\n  group "app_*"\n}\n)).examples
  )

  def test_s_project_gives_the_examples_settings = in_repository(%(examples {\n  group "app_*"\n}\n)) { assert_equal [RDoculous::ExamplePattern.new(text: "app_*")], it.examples.groups }

  def test_reads_the_patterns_of_every_exclude_setting = assert_equal %w[AGENTS.md CLAUDE.md docs/drafts/**], settings(%(exclude "AGENTS.md" "CLAUDE.md"\nexclude "docs/drafts/**"\n)).excluded.map(&:text)

  def test_reads_the_patterns_of_every_hide_setting = assert_equal %w[AGENTS.md docs/archived/**], settings(%(hide "AGENTS.md"\nhide "docs/archived/**"\n)).sidebar.hidden.map(&:text)

  def test_reads_the_patterns_of_each_hide_setting_without_searchable_true_as_left_out_of_the_search = assert_equal %w[AGENTS.md CLAUDE.md], settings(%(hide "AGENTS.md"\nhide "docs/faq.md" searchable=#true\nhide "CLAUDE.md" searchable=#false\n)).sidebar.unsearched.map(&:text)

  def test_reads_each_section_in_order = assert_equal(
    [RDoculous::Section.new(title: "For Contributors", pattern: RDoculous::PathPattern.new(text: "docs/contributors/**")), RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "docs/tutorials/**")), RDoculous::CatchAllSection.new(title: "Learn More")],
    settings(%(section "For Contributors" path="docs/contributors/**"\nsection path="docs/tutorials/**"\nsection "Learn More"\n)).sidebar.sections.all
  )

  def test_gives_each_section_the_calls_inside_it_and_those_at_the_top = assert_equal(
    ["Detailed Info", "Reference", "Reference"],
    settings(%(call (regex)#"^Old "# ""\nsection "Guides" path="docs/**" {\n  call "docs/reference" "Detailed Info"\n}\nsection "Learn More"\nsection path="lib/**"\n)).sidebar.sections.all.map { it.calls.folder(%w[docs reference]) }
  )

  def test_reads_a_section_with_standalone_true_as_a_separate_site = assert_equal RDoculous::Standalone.new(folders: %w[examples], title: "Examples"), settings(%(section "Examples" path="examples/**" standalone=#true\n)).sidebar.sections.sites.all.fetch(0)

  def test_reads_a_section_without_standalone_as_pages_of_the_docs = assert_empty settings(%(section "Examples" path="examples/**"\n)).sidebar.sections.sites.all

  def test_stops_with_the_line_of_a_standalone_section_whose_path_starts_with_a_wildcard = assert_equal(
    ".config/rdoculous/config.kdl:2: a section with standalone=#true takes a path that starts with a folder, such as examples/**",
    failure(%(name "Shop"\nsection "Guides" path="**/*.md" standalone=#true\n))
  )

  def test_stops_with_the_line_of_a_standalone_section_without_a_path = assert_equal(
    ".config/rdoculous/config.kdl:1: a section with standalone=#true takes a path that starts with a folder, such as examples/**",
    failure(%(section "Guides" standalone=#true\n))
  )

  def test_gives_the_pages_section_the_calls_at_the_top = assert_equal "Start Here", settings(%(call "**/README.md" "Start Here"\n)).sidebar.sections.catch_all.calls.then { RDoculous::Page.new(path: "docs/README_md.html", title: "Docs", file: "docs/README.md").anchor_text(it) }

  def test_stops_with_the_line_of_a_call_at_the_top_whose_regular_expression_doesn_t_compile = assert_equal ".config/rdoculous/config.kdl:2: call takes a regular expression after (regex), and [a isn't one", failure(%(name "Shop"\ncall (regex)#"[a"# ""\n))

  def test_stops_with_the_line_of_a_call_whose_regular_expression_doesn_t_compile = assert_equal(
    ".config/rdoculous/config.kdl:3: call takes a regular expression after (regex), and ( isn't one",
    failure(%[call (regex)#"^a"# "b"\nsection "Guides" path="docs/**" {\n  call (regex)#"("# ""\n}\n])
  )

  def test_stops_with_the_line_of_a_call_in_a_group_whose_regular_expression_doesn_t_compile = assert_equal(
    ".config/rdoculous/config.kdl:3: call takes a regular expression after (regex), and ( isn't one",
    failure(%[section path="demos/**" {\n  group path="demos/app_*" {\n    call (regex)#"("# ""\n  }\n}\n])
  )

  def test_s_defaults_hide_nothing = assert_equal RDoculous::Sidebar::DEFAULT, RDoculous::Settings::DEFAULT.sidebar

  def test_s_project_gives_the_sidebar_of_its_settings = in_repository(%(hide "AGENTS.md"\n)) { assert_equal [RDoculous::PathPattern.new(text: "AGENTS.md")], it.sidebar.hidden }

  def test_s_defaults_exclude_nothing = assert_empty RDoculous::Settings::DEFAULT.excluded

  def test_reads_the_project_s_name = assert_equal "The Shop", settings(%(name "The Shop"\n)).name

  def test_reads_check_links_turned_on = assert settings("check-links #true\n").check_links?

  def test_reads_check_links_turned_off = refute settings("check-links #false\n").check_links?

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

  def test_stops_on_a_style_sheet_that_leads_out_of_the_project = assert_match(/\.css isn't one\z/, stopped(%(style-sheet "../outside.css"\n)))

  def test_stops_on_a_style_sheet_given_by_its_full_path = assert_match(/:1: style-sheet takes/, stopped(%(style-sheet "ROOT/doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }))

  def test_stops_on_a_style_sheet_that_git_ignores = assert_match(%r{:1: style-sheet takes .*doc/custom\.css isn't one\z}, stopped(%(style-sheet "doc/custom.css"\n), files: { ".gitignore" => "doc/custom.css\n", "doc/custom.css" => "body {}\n" }))

  def test_stops_on_a_style_sheet_that_is_a_symbolic_link_to_a_file_outside_the_project = assert_match(%r{:1: style-sheet takes .*doc/custom\.css isn't one\z}, stopped(%(style-sheet "doc/custom.css"\n), files: { "doc/.keep" => "" }, link: ["doc/custom.css", __FILE__]))

  def test_stops_on_a_style_sheet_that_is_a_folder = assert_match(/:1: style-sheet takes .*doc isn't one\z/, stopped(%(style-sheet "doc"\n), files: { "doc/custom.css" => "body {}\n" }))

  def test_s_project_writes_the_committed_file_of_its_style_sheet_into_a_folder = in_repository(%(style-sheet "doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }) do |project|
    Dir.mktmpdir { |folder| assert_equal [File.join(File.realpath(folder), "doc/custom.css")], project.style_sheets(File.realpath(folder)).each { |path| assert_equal "body {}\n", File.read(path) } }
  end

  def test_s_project_leaves_an_uncommitted_edit_of_its_style_sheet_out_of_the_folder = in_repository(%(style-sheet "doc/custom.css"\n), files: { "doc/custom.css" => "body {}\n" }) do |project|
    File.write(File.join(project.root, "doc/custom.css"), ".UNCOMMITTED {}\n")
    Dir.mktmpdir { |folder| assert_equal ["body {}\n"], project.style_sheets(folder).map { File.read(it) } }
  end

  def test_s_project_reads_no_git_for_a_style_sheet_without_a_setting = assert_empty RDoculous::Project.new(File.join(@root, "missing")).style_sheets(@root)

  def test_s_project_gives_the_main_page_of_its_settings = in_repository(%(main-page "profile/README.md"\n)) { assert_equal RDoculous::MainPage.new(named: "profile/README.md"), it.main_page }

  def test_s_project_names_no_main_page_without_a_setting = in_repository(nil) { assert_equal RDoculous::MainPage::DEFAULT, it.main_page }

  def test_stops_with_the_line_of_a_version_index_that_no_file_of_the_project_is = assert_equal(
    ".config/rdoculous/config.kdl:2: version-index takes the path of a plain file in the commit that HEAD points to, and docs/missing.html.erb isn't one",
    stopped(%(name "Shop"\nversion-index "docs/missing.html.erb"\n))
  )

  def test_s_project_renders_the_committed_template_of_its_version_index = in_repository(%(version-index "docs/index.html.erb"\n), files: { "docs/index.html.erb" => "<%= name %> docs\n" }) do |project|
    File.write(File.join(project.root, "docs/index.html.erb"), "Uncommitted\n")

    assert_equal "Shop docs\n", project.version_index.render(name: "Shop", versions: [], style_sheets: [])
  end

  def test_s_project_renders_rdoculous_s_template_without_a_version_index = in_repository(nil) { assert_equal RDoculous::IndexTemplate::DEFAULT, it.version_index }

  def test_s_project_has_no_style_sheet_without_a_setting = in_repository(nil) { assert_empty it.style_sheets(@root) }

  def test_s_project_takes_its_name_from_the_settings_file = in_repository(%(name "The Shop"\n)) { assert_equal "The Shop", it.name }

  def test_s_project_is_named_for_its_folder_without_a_name_setting = in_repository("check-links #true\n") { assert_equal File.basename(it.root), it.name }

  def test_s_project_checks_links_when_its_settings_turn_the_check_on = in_repository("check-links #true\n") { assert_predicate it, :check_links? }

  def test_s_project_checks_links_without_settings = in_repository(nil) { assert_predicate it, :check_links? }

  def test_s_project_leaves_links_unchecked_when_its_settings_turn_the_check_off = in_repository("check-links #false\n") { refute_predicate it, :check_links? }

  private def settings(text = nil)
    write(@root, text) if text
    RDoculous::SettingsFile.new(@root).settings
  end

  private def failure(text) = assert_raises(RDoculous::Error) { settings(text) }.message

  private def write(root, text)
    file = File.join(root, RDoculous::SettingsFile::PATH)
    FileUtils.mkdir_p(File.dirname(file))
    File.binwrite(file, text)
  end

  private def in_repository(text, files: {})
    repository = Repository.new.write("README.md" => "# Shop\n").commit
    repository.write(files).commit
    write(repository.root, text) if text
    yield RDoculous::Project.at(repository.root)
  ensure
    repository&.delete
  end

  # The message of the error that a settings file with +text+ raises in a
  # repository that holds +files+ and, when +link+ gives a path and a target, a
  # symbolic link. ROOT in +text+ is the repository's root.
  private def stopped(text, files: {}, link: nil)
    repository = Repository.new.write({ "README.md" => "# Shop\n", **files })
    File.symlink(link.last, File.join(repository.root, link.first)) if link
    repository.commit
    write(repository.root, text.sub("ROOT", repository.root))
    assert_raises(RDoculous::Error) { RDoculous::Project.at(repository.root) }.message
  ensure
    repository&.delete
  end
end

require_relative "support/repository"
