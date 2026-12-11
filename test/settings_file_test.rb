# frozen_string_literal: true

require_relative "test_helper"

class SettingsFileTest < Minitest::Test
  def setup = @root = Dir.mktmpdir("rdoculous-settings-test-")

  def teardown = FileUtils.rm_rf(@root)

  def test_gives_the_defaults_without_a_settings_file = assert_equal RDoculous::Settings::DEFAULT, settings

  def test_s_defaults_name_nothing_and_leave_links_unchecked = assert_equal [nil, false], [RDoculous::Settings::DEFAULT.name, RDoculous::Settings::DEFAULT.check_links?]

  def test_reads_the_project_s_name = assert_equal "The Shop", settings(%(name "The Shop"\n)).name

  def test_reads_the_opt_in_to_checking_links = assert settings("check-links #true\n").check_links?

  def test_reads_an_opt_out_of_checking_links = refute settings("check-links #false\n").check_links?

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

  def test_s_project_takes_its_name_from_the_settings_file = in_repository(%(name "The Shop"\n)) { assert_equal "The Shop", it.name }

  def test_s_project_is_named_for_its_folder_without_a_name_setting = in_repository("check-links #true\n") { assert_equal File.basename(it.root), it.name }

  def test_s_project_checks_links_when_its_settings_opt_in = in_repository("check-links #true\n") { assert_predicate it, :check_links? }

  def test_s_project_leaves_links_unchecked_without_settings = in_repository(nil) { refute_predicate it, :check_links? }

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

  private def in_repository(text)
    repository = Repository.new.write("README.md" => "# Shop\n").commit
    write(repository.root, text) if text
    yield RDoculous::Project.at(repository.root)
  ensure
    repository&.delete
  end
end

require_relative "support/repository"
