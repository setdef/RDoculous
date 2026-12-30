# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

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

  def test_describes_every_command_and_flag
    root = RDoculous::Help::ROOT
    commands = root.subcommands.values

    assert_empty([*commands, *[root, *commands].flat_map(&:flags)].select { it.help.to_s.strip.empty? }.map(&:name))
  end

  def test_describes_every_exit_status = assert_empty(RDoculous::Help::SPEC.exit_codes.select { it.help.strip.empty? }.map(&:code))

  # A shell exits with these when it can't start a command, so a script can tell
  # that RDoculous never ran.
  def test_leaves_the_statuses_of_a_command_that_never_started_to_the_shell = assert_empty([126, 127] & RDoculous::Help::SPEC.exit_codes.map(&:code))

  def test_reads_help_after_two_dashes_as_a_word = assert_equal 2, run_with("build", "--", "--help").first

  def test_prints_its_version = assert_equal [0, "rdoculous #{RDoculous::VERSION}\n", ""], run_with("--version")

  def test_has_a_semantic_version = assert_match(/\A\d+\.\d+\.\d+\z/, RDoculous::VERSION)

  def test_prints_the_short_help_on_standard_error_without_a_command = assert_equal [2, "", help(nil, long: false)], run_with

  def test_says_what_is_wrong_with_the_command_line = assert_equal(
    [2, "", "rdoculous: Invalid flag `--nope`: no such flag\nrdoculous: run rdoculous --help to see how to use RDoculous\n"],
    run_with("build", "--nope")
  )

  def test_says_why_a_build_failed
    repository = Repository.new
    status, out, err = run_with("build", folder: repository.root)

    assert_equal [1, ""], [status, out]
    assert_match(/\Ardoculous: git rev-list failed in #{Regexp.escape(repository.root)}: /, err)
  ensure
    repository&.delete
  end

  def test_builds_the_files_of_a_folder_that_no_repository_holds_as_rdoc_chooses_them
    File.write(File.join(@folder, "Gemfile"), "source \"https://rubygems.org\"\n")
    status, _out, err = run_with("build")

    assert_equal 0, status
    assert_equal "rdoculous: reading the files in #{RDoculous::RealFolder.of(@folder).path}, since no git repository holds it\nrdoculous: building trunk\n", err.lines.first(2).join
    assert_path_exists File.join(@folder, "tmp", "site", "trunk", "Gemfile.html")
  end

  def test_reads_no_page_of_its_last_site_in_a_folder_that_no_repository_holds
    File.write(File.join(@folder, "README.md"), "# Cart\n")
    2.times { run_with("build") }

    assert_equal %w[README_md.html], Dir.glob("*.html", base: File.join(@folder, "tmp", "site", "trunk")).grep_v(/\A(index|table_of_contents)\.html\z/)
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

  def test_builds_the_page_of_a_file_whose_name_has_an_accent_and_copies_such_a_file
    repository = Repository.new.write("README.md" => "# Té\n\nLee [la guía](doc/guía.md) y [los precios](precios-del-té.svg).\n", "doc/guía.md" => "# Guía\n", "precios-del-té.svg" => "<svg/>\n").commit
    status, _, err = run_with("build", folder: repository.root)

    assert_equal [0, "rdoculous: building trunk\n"], [status, err.lines.first]
    assert_equal %w[doc/guía_md.html precios-del-té.svg], %w[doc/guía_md.html precios-del-té.svg].select { File.exist?(File.join(repository.root, "tmp/site/trunk", it)) }
  ensure
    repository&.delete
  end

  def test_builds_with_the_settings_file_that_config_gives_relative_to_the_folder_it_runs_in
    File.write(File.join(@folder, "site.kdl"), %(name "Given Shop"\n))
    repository = Repository.new.write("README.md" => "# Cart\n", RDoculous::SettingsFile::PATH => %(name "Repository Shop"\n)).commit
    status, = run_with("build", "--config", "../#{File.basename(@folder)}/site.kdl", folder: repository.root)

    assert_equal 0, status
    assert_match(/Given Shop/, File.read(File.join(repository.root, "tmp", "site", "index.html")))
  ensure
    repository&.delete
  end

  def test_builds_the_project_of_a_folder_with_a_settings_file
    repository = shop_and_cart
    status, = run_with("build", folder: File.join(repository.root, "gems/cart"))
    site = File.join(repository.root, "gems/cart/tmp/site")

    assert_equal 0, status
    assert_equal %w[Cart.html docs/guide_md.html index.html], %w[Cart.html Shop.html docs/guide_md.html index.html gems/cart/README_md.html].select { File.exist?(File.join(site, "v1.0", it)) }
    assert_match(/The Cart/, File.read(File.join(site, "index.html")))
    assert_includes File.read(File.join(site, "v1.0/index.html")), 'href="lib/cart.rb"'
    refute_path_exists File.join(repository.root, "tmp")
  ensure
    repository&.delete
  end

  def test_leads_links_out_of_the_project_to_the_host_at_the_version_s_commit
    repository = linking_out("https://github.com/setdef/shop.git")
    status, = run_with("build", folder: File.join(repository.root, "gems/cart"))
    refs = { "v1.0" => "cart/v1.0.0", "trunk" => repository.git("rev-parse", "HEAD").chomp }

    assert_equal 0, status
    refs.to_a.product(%w[index.html index.md README_md.html README_md.md Cart.html Cart.md]).each do |(folder, ref), page|
      assert_includes File.read(File.join(repository.root, "gems/cart/tmp/site", folder, page)), "https://github.com/setdef/shop/blob/#{ref}/LICENSE", "#{folder}/#{page}"
    end
  ensure
    repository&.delete
  end

  def test_stops_at_a_link_out_of_the_project_when_the_host_is_unknown_or_the_repository_lacks_the_file
    repository = linking_out("https://git.example.com/setdef/shop.git")
    folder = File.join(repository.root, "gems/cart")
    unknown = run_with("build", folder:)
    repository.git("remote", "set-url", "origin", "https://github.com/setdef/shop.git")
    repository.git("rm", "--quiet", "LICENSE").then { repository.commit }
    lacking = run_with("build", folder:)

    assert_equal [1, 1], [unknown, lacking].map(&:first)
    assert_equal %w[Cart README_md index].map { "v1.0/#{it}.html links to ../../LICENSE, which leads nowhere" }, unknown.last.lines(chomp: true).map { it.delete_prefix("rdoculous: ") }.grep(/\Av1\.0.*leads/)
    assert_equal %w[Cart README_md index].map { "trunk/#{it}.html links to ../../LICENSE, which leads nowhere" }, lacking.last.lines(chomp: true).map { it.delete_prefix("rdoculous: ") }.grep(/leads/)
  ensure
    repository&.delete
  end

  def test_stops_at_an_image_from_outside_the_project
    repository = linking_out("https://github.com/setdef/shop.git")
    folder = File.join(repository.root, "gems/cart")
    repository.write("logo.png" => "A logo.\n", "gems/cart/README.md" => "# Cart\n\n![Logo](../../logo.png)\n", "gems/cart/lib/cart.rb" => "# The cart: rdoc-image:../../logo.png\nmodule Cart\nend\n").commit
    status, _, err = run_with("build", folder:)

    assert_equal 1, status
    assert_equal %w[Cart README_md index].map { "rdoculous: trunk/#{it}.html shows ../../logo.png, which is outside the project's root" }, err.lines(chomp: true).grep_v(/building/)
  ensure
    repository&.delete
  end

  def test_leaves_out_a_release_whose_commit_has_no_folder_of_the_project
    repository = Repository.new.write("README.md" => "# Shop\n").commit(tag: "v0.9.0")
    repository.write("gems/cart/#{RDoculous::SettingsFile::PATH}" => "", "gems/cart/README.md" => "# Cart\n").commit(tag: "v1.0.0")
    status, _, err = run_with("build", folder: File.join(repository.root, "gems/cart"))

    assert_equal 0, status
    assert_equal ["leaving out v0.9.0, whose commit doesn't have the project's folder", "building v1.0.0", "building trunk"], err.lines(chomp: true).first(3).map { it.delete_prefix("rdoculous: ") }
    assert_equal %w[latest trunk v1.0], Dir.children(File.join(repository.root, "gems/cart/tmp/site")).grep(/\A(?:v\d|latest|trunk)/).sort
  ensure
    repository&.delete
  end

  def test_builds_the_same_project_with_the_settings_file_that_config_gives
    repository = shop_and_cart
    File.write(File.join(@folder, "site.kdl"), %(name "Given Cart"\nmain-page "docs/guide.md"\n))
    status, = run_with("build", "--config", File.join(@folder, "site.kdl"), folder: File.join(repository.root, "gems/cart/lib"))
    main_page = File.read(File.join(repository.root, "gems/cart/lib/tmp/site/trunk/index.html"))

    assert_equal 0, status
    assert_match(/Given Cart/, main_page)
    assert_match(%r{<h1[^>]*>.*Guide.*</h1>}, main_page)
  ensure
    repository&.delete
  end

  def test_stops_before_it_builds_when_config_gives_no_file
    repository = Repository.new.write("README.md" => "# Cart\n").commit

    assert_equal [1, "", "rdoculous: --config takes the path of a file, and missing.kdl isn't one\n"], run_with("build", "--config", "missing.kdl", folder: repository.root)
    refute_path_exists File.join(repository.root, "tmp", "site")
  ensure
    repository&.delete
  end

  def test_stops_a_build_whose_page_includes_a_file_outside_the_project
    File.write(File.join(@folder, "secret.txt"), "A secret.\n")
    # RDoc reads the version's files from a temporary folder beside this one.
    outside = "../../#{File.basename(@folder)}/secret.txt"
    repository = Repository.new.write("README.md" => "# Cart\n", "doc/guide.rdoc" => "= Guide\n\n:include: #{outside}\n").commit
    result = nil
    capture_io { result = run_with("build", folder: repository.root) }

    assert_equal [1, "", "rdoculous: building trunk\nrdoculous: doc/guide.rdoc includes #{outside}, which is outside the version's files\n"], result
    assert_equal %w[created.rid], Dir.children(File.join(repository.root, "tmp", "site"))
  ensure
    repository&.delete
  end

  def test_stops_a_build_on_ctrl_c_with_a_short_message_and_the_status_of_an_interrupt
    repository = Repository.new.write("README.md" => "# Cart\n").commit
    err = CtrlCAfter.new("rdoculous: building trunk")

    assert_equal [130, "", "rdoculous: building trunk\nrdoculous: build stopped\n"], run_with("build", folder: repository.root, err:)
  ensure
    repository&.delete
  end

  def test_leaves_the_output_folder_as_it_was_when_a_build_stops_on_ctrl_c
    repository = Repository.new.write("README.md" => "# Cart\n").commit
    run_with("build", folder: repository.root)
    before = Dir.glob("**/*", File::FNM_DOTMATCH, base: File.join(repository.root, "tmp")).sort
    repository.write("README.md" => "# Changed\n").commit
    run_with("build", folder: repository.root, err: CtrlCAfter.new("rdoculous: building trunk"))

    assert_equal before, Dir.glob("**/*", File::FNM_DOTMATCH, base: File.join(repository.root, "tmp")).sort
    assert_match(/Cart/, File.read(File.join(repository.root, "tmp", "site", "trunk", "index.html")))
  ensure
    repository&.delete
  end

  # Raises Interrupt as Ruby does on Ctrl-C. A build says which version it is
  # building after it has made the folder that it builds in.
  class CtrlCAfter < StringIO
    def initialize(line)
      super()
      @line = line
    end

    def puts(*lines)
      super
      return unless lines == [@line] && !@raised

      @raised = true
      raise Interrupt
    end
  end

  # A repository with two projects: one at its root, and one in gems/cart.
  private def shop_and_cart = Repository.new.write(
    "README.md" => "# Shop\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    "gems/cart/#{RDoculous::SettingsFile::PATH}" => %(name "The Cart"\n),
    "gems/cart/README.md" => "# Cart\n\nRead [the guide](docs/guide.md), or [the code](/gems/cart/lib/cart.rb).\n",
    "gems/cart/docs/guide.md" => "# Guide\n",
    "gems/cart/lib/cart.rb" => "# The cart.\nmodule Cart\nend\n"
  ).commit(tag: "v1.0.0")

  # A repository whose project in gems/cart links out of its folder.
  private def linking_out(address) = Repository.new.write(
    "LICENSE" => "MIT\n",
    "gems/cart/#{RDoculous::SettingsFile::PATH}" => %(tags "cart/v*"\n),
    "gems/cart/README.md" => "# Cart\n\n[The license](../../LICENSE).\n",
    "gems/cart/lib/cart.rb" => "# The cart, under {the license}[../../LICENSE].\nmodule Cart\nend\n"
  ).commit(tag: "cart/v1.0.0").tap { it.git("remote", "add", "origin", address) }.commit

  private def help(command, long:)
    spec = RDoculous::Help::SPEC
    Ferro::UsageLib::Docs::Cli.render_help(spec, command ? spec.cmd.subcommands.fetch(command) : spec.cmd, long)
  end

  private def run_with(*arguments, folder: @folder, err: StringIO.new)
    out = StringIO.new
    status = RDoculous::CommandLine.new(out:, err:, folder:).run(arguments)
    [status, out.string, err.string]
  end
end
