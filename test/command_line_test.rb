# frozen_string_literal: true

require "stringio"
require_relative "test_helper"
require_relative "support/repository"

class CommandLineTest < Minitest::Test
  def setup = @folder = Dir.mktmpdir("rdoculous-command-line-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_prints_the_whole_help = assert_equal [0, help(nil, long: true), ""], run_with("--help")

  def test_prints_a_command_s_help_after_it = assert_equal [0, help("build", long: true), ""], run_with("build", "--output", "x", "--help")

  def test_writes_nothing_in_its_folder_when_it_prints_a_command_s_help
    run_with("build", "--output", "x", "--help")

    assert_empty Dir.children(@folder)
  end

  def test_prints_the_help_of_rdoculous_after_a_word_that_names_no_command = assert_equal [0, help(nil, long: true), ""], run_with("nonsense", "--help")

  def test_reads_help_after_two_dashes_as_a_word = assert_equal 2, run_with("build", "--", "--help").first

  def test_prints_its_version = assert_equal [0, "rdoculous #{RDoculous::VERSION}\n", ""], run_with("--version")

  def test_has_a_semantic_version = assert_match(/\A\d+\.\d+\.\d+\z/, RDoculous::VERSION)

  def test_prints_the_short_help_on_standard_error_without_a_command = assert_equal [2, "", help(nil, long: false)], run_with

  def test_says_what_is_wrong_with_the_command_line = assert_equal(
    [2, "", "rdoculous: Invalid flag `--nope`: no such flag\nrdoculous: run rdoculous --help to see how to use RDoculous\n"],
    run_with("build", "--nope")
  )

  def test_says_why_a_build_failed
    status, out, err = run_with("build")

    assert_equal [1, ""], [status, out]
    assert_match(/\Ardoculous: git rev-parse failed in #{Regexp.escape(@folder)}: /, err)
  end

  def test_builds_into_a_folder_relative_to_the_one_it_runs_in
    repository = Repository.new.write("README.md" => "# Cart\n").commit
    status, = run_with("build", "--output", "public", folder: File.join(repository.root))

    assert_equal 0, status
    assert_path_exists File.join(repository.root, "public", "trunk", "index.html")
  ensure
    repository&.delete
  end

  def test_builds_into_tmp_site_by_default
    repository = Repository.new.write("README.md" => "# Cart\n").commit
    run_with("build", folder: repository.root)

    assert_path_exists File.join(repository.root, "tmp", "site", "index.html")
  ensure
    repository&.delete
  end

  # RDoc reads each version's files from a temporary folder beside this
  # test's, so ../../ leaves it, and the name after that reaches this test's.
  def test_stops_a_build_whose_page_includes_a_file_outside_the_project
    File.write(File.join(@folder, "secret.txt"), "A secret.\n")
    outside = "../../#{File.basename(@folder)}/secret.txt"
    repository = Repository.new.write("README.md" => "# Cart\n", "doc/guide.rdoc" => "= Guide\n\n:include: #{outside}\n").commit
    result = nil
    capture_io { result = run_with("build", folder: repository.root) }

    status, out, err = result

    assert_equal [1, ""], [status, out]
    assert_equal ["rdoculous: building trunk", "rdoculous: doc/guide.rdoc includes #{outside}, which is outside the version's files"], [err.lines.first.chomp, err.lines.last.chomp]
    # RDoc's note about the file's syntax comes before, with the version, as every line RDoc prints does.
    assert_includes err, "rdoculous: trunk: The internal error was:\n"
    refute_path_exists File.join(repository.root, "tmp", "site")
  ensure
    repository&.delete
  end

  private def help(command, long:)
    spec = RDoculous::Help::SPEC
    Ferro::UsageLib::Docs::Cli.render_help(spec, command ? spec.cmd.subcommands.fetch(command) : spec.cmd, long)
  end

  private def run_with(*arguments, folder: @folder)
    out = StringIO.new
    err = StringIO.new
    status = RDoculous::CommandLine.new(out:, err:, folder:).run(arguments)
    [status, out.string, err.string]
  end
end
