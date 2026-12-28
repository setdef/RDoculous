# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/rdoc_choice"
require_relative "../support/repository"

class FilesThatRDocChoosesTest < Minitest::Test
  CODE = "class Shop\nend\n"

  # One file for each rule that RDoc has for a file, by its name, its folder, or
  # its text.
  FILES = {
    "README.md" => "# Shop\n",
    "LICENSE" => "Copy the shop.\n",
    "Gemfile" => "gem \"rack\"\n",
    "tags" => "Not a list of tags.\n",
    "shop.gemspec" => "Gem::Specification.new\n",
    "shop.yml" => "a: 1\n",
    "chart.png" => "\x89PNG\x00",
    ".hidden.md" => "# Hidden\n",
    ".github/NOTES.md" => "# Notes\n",
    "app/shop.rb" => CODE,
    "bin/shop" => "#!/usr/bin/env ruby\nputs 1\n",
    "doc/caf\u00e9.md" => "# Caf\u00e9\n",
    "doc/spec/notes.md" => "# Notes\n",
    "examples/cart.rb" => CODE,
    "examples/jar.txt" => "PK\x03\x04",
    "examples/mode.cfg" => "# -*- javascript -*-\n",
    "examples/rdoc.cfg" => "# -*- rdoc -*-\n",
    "ext/shop.c" => "/* The shop. */\n",
    "ext/shop.h" => "",
    "ext/TAGS" => "\f\nshop.c,12\n",
    "html/created.rid" => "",
    "html/index.md" => "# Built\n",
    "lib/shop.rb" => CODE,
    "lib/shop.rb.orig" => CODE,
    "lib/test/helper.rb" => CODE,
    "sig/shop.rbs" => CODE,
    "spec/shop_spec.rb" => CODE,
    "test/shop_test.rb" => CODE,
    "web/shop.js" => "shop[0](1)\n",
  }.freeze

  CHOSEN = %W[Gemfile LICENSE README.md app/shop.rb bin/shop chart.png doc/caf\u00e9.md examples/cart.rb examples/rdoc.cfg ext/shop.c ext/shop.h lib/shop.rb sig/shop.rbs tags web/shop.js].freeze

  # What a project says of its files, and what RDoc then chooses.
  PROJECTS = {
    "nothing" => [{}, CHOSEN],
    "a .document" => [{ ".document" => "lib .github # README.md\n*.md\nlib/test/*.rb\n" }, %w[.github/NOTES.md README.md lib/shop.rb lib/test/helper.rb]],
    "a .document in a folder" => [{ "lib/.document" => "shop.rb.orig\n", "ext/.document" => "", "app/.document" => "../web/*.js\n" }, CHOSEN - %w[lib/shop.rb ext/shop.c ext/shop.h app/shop.rb]],
    "an exclude" => [{ ".rdoc_options" => "exclude:\n- /app/\n- \\.js$\n- ^bin\n" }, CHOSEN - %w[app/shop.rb web/shop.js]],
    "no default exclude" => [{ ".rdoc_options" => "apply_default_exclude: false\n" }, [*CHOSEN, "lib/shop.rb.orig", "shop.gemspec"].sort],
  }.freeze

  def teardown = @repository&.delete

  PROJECTS.each do |name, (files, chosen)|
    define_method(:"test_builds_from_what_rdoc_chooses_with_#{name.tr(' .', '_')}") do
      write(files)

      assert_equal chosen, chosen_by_rdoc
      assert_equal chosen, documented
    end
  end

  # rdoc matches a pattern against the folders above the project as well, whose
  # names differ from computer to computer.
  def test_matches_an_exclude_against_the_path_from_the_project_s_root
    write({})
    write(".rdoc_options" => "exclude: [#{@repository.root.split('/').last(2).map(&:inspect).join(', ')}, tmp]\n")

    assert_empty chosen_by_rdoc
    assert_equal CHOSEN, documented
  end

  def test_chooses_as_each_version_s_files_say
    write(".document" => "lib\n")
    @repository.git("tag", "v1.0.0")
    write(".document" => "app\n")

    assert_equal [%w[lib/shop.rb], %w[app/shop.rb]], [documented("refs/tags/v1.0.0"), documented]
  end

  # rdoc without arguments documents that folder alone.
  def test_chooses_the_files_of_the_folder_of_pages_whatever_a_document_file_lists
    write(".document" => "lib\n", ".rdoc_options" => "page_dir: doc\n")

    assert_equal %W[doc/caf\u00e9.md lib/shop.rb], documented
  end

  def test_chooses_no_file_from_a_folder_of_pages_outside_the_project = ["..", "/", "."].each do |folder|
    write(".rdoc_options" => "page_dir: #{folder}\n")

    assert_equal CHOSEN, documented, folder
  end

  # RDoc has the names in the encoding of the computer's locale.
  def test_chooses_a_file_whose_name_isn_t_ascii_in_any_locale
    write({})
    script = "require 'rdoculous'; exit RDoculous::CommandLine.new(out: $stdout, err: $stderr, folder: ARGV[0]).run(%w[build])"
    output, status = Open3.capture2e({ "LC_ALL" => "C", "LANG" => "C" }, Gem.ruby, "-I", File.expand_path("../../lib", __dir__), "-e", script, @repository.root)

    assert status.success?, output
    assert_path_exists File.join(@repository.root, "tmp/site/trunk/doc/caf\u00e9_md.html")
  end

  # No file system has a name of 300 characters, and git has.
  def test_chooses_among_the_other_files_when_a_disk_can_t_have_one_s_name
    commit_a_long_name

    assert_equal CHOSEN, documented
  end

  def test_builds_the_other_files_when_a_section_covers_one_whose_name_a_disk_can_t_have
    write(RDoculous::SettingsFile::PATH => "section \"Docs\" path=\"doc/**\"\n")
    commit_a_long_name

    assert_equal 0, RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder: @repository.root).run(%w[build])
  end

  def test_raises_for_options_that_rdoc_can_t_read
    write(".rdoc_options" => "- markup\n")

    assert_equal "RDoc can't read .rdoc_options: .rdoc_options is not a valid rdoc options file", assert_raises(RDoculous::Error) { documented }.message
  end

  private def commit_a_long_name
    write({})
    blob = @repository.git("hash-object", "-w", "--stdin", input: "# Long\n").chomp
    @repository.git("update-index", "--add", "--cacheinfo", "100644,#{blob},doc/#{'a' * 300}.md")
    @repository.git("commit", "--quiet", "--message", "Add a long name")
  end

  private def write(files) = (@repository ||= Repository.new.write(FILES)).write(files).commit

  private def documented(ref = "HEAD") = RDocChoice.in(RDoculous::Trunk.new(revision: RDoculous::Revision.new(git: RDoculous::Git.new(@repository.root), point: Point.new(ref))))

  # As rdoc does without arguments, in a process that RDoculous isn't in.
  private def chosen_by_rdoc
    script = "rdoc = RDoc::RDoc.new.tap { it.options = RDoc::Options.load_options }; puts rdoc.gather_files([]).map { File.expand_path(it).delete_prefix(Dir.pwd + '/') }"
    output, status = Open3.capture2({ "RUBYOPT" => nil }, Gem.ruby, "-Eutf-8:utf-8", "-rrdoc/rdoc", "-e", script, chdir: @repository.root)
    raise "rdoc failed" unless status.success?

    output.force_encoding(Encoding::UTF_8).lines(chomp: true).sort
  end

  Point = Data.define(:id)
end
