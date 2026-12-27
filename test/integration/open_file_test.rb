# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class OpenFileTest < Minitest::Test
  # Refuses to move a file to a path that ends with +name+, as Windows does while
  # a program has the file open. Ruby can't undo a prepend, so #let_go ends its
  # effect.
  class Refusal < Module
    def initialize(name)
      super()
      @open = true
      shape = self
      define_method(:rename) { |from, to| (shape.open? && to.to_s.end_with?(name)) ? raise(Errno::EACCES, to.to_s) : super(from, to) }
    end

    def open? = @open

    def let_go = @open = false
  end

  def setup
    @parent = Dir.mktmpdir("rdoculous-open-file-test-")
    @path = File.join(@parent, "public")
    @open = []
  end

  def teardown
    @refusal&.let_go
    @open.each(&:close)
    FileUtils.rm_rf(@parent)
  end

  # Only Windows refuses to move or replace an open file, so on another system
  # the tests with #hold pass however a build puts the file there.
  def test_writes_a_page_that_a_program_has_open
    write({ "index.html" => "Old." })
    hold(File.join(@path, "index.html"))
    write({ "index.html" => "New." })

    assert_equal "New.", read("index.html")
  end

  def test_puts_a_page_in_place_that_a_program_opened_as_soon_as_it_was_written
    write({ "libraries/chart.js" => "New." }) { hold(File.join(it, "libraries/chart.js")) }

    assert_equal "New.", read("libraries/chart.js")
  end

  def test_writes_into_a_page_that_the_system_doesn_t_replace
    write({ "trunk/index.html" => "Old and longer." })
    @refusal = refuse("trunk/index.html")
    write({ "trunk/index.html" => "New." })

    assert_equal "New.", read("trunk/index.html")
  end

  def test_writes_a_new_page_that_the_system_doesn_t_move
    @refusal = refuse("trunk/index.html")
    write({ "trunk/index.html" => "New." })

    assert_equal "New.", read("trunk/index.html")
  end

  def test_says_which_page_it_can_neither_replace_nor_write = assert_equal("#{@path}/trunk/index.html: couldn't put the site in place: Permission denied", stop_at_a_page_that_no_one_can_write.message)

  def test_puts_the_whole_site_in_place_in_the_build_after_one_that_a_page_stopped
    stop_at_a_page_that_no_one_can_write
    write({ "index.html" => "Newer.", "trunk/index.html" => "Newer." })

    assert_equal(%w[Newer. Newer.], %w[index.html trunk/index.html].map { read(it) })
    assert_equal %w[public], Dir.children(@parent)
  end

  def test_stops_at_a_style_sheet_of_another_gem_instead_of_writing_into_it
    style_sheet = link_style_sheet("The other gem's.")
    @refusal = refuse("css/rdoc.css")
    error = assert_raises(RDoculous::Error) { write({ "css/rdoc.css" => "New." }) }

    assert_equal "#{@path}/css/rdoc.css: couldn't put the site in place: Permission denied", error.message
    assert_equal "The other gem's.", File.read(style_sheet)
  end

  def test_leaves_a_style_sheet_that_is_the_new_site_s_too
    style_sheet = link_style_sheet("The gem's.")
    @refusal = refuse("css/rdoc.css")
    write({ "index.html" => "New." }) do |stage|
      Dir.mkdir(File.join(stage, "css"))
      File.link(style_sheet, File.join(stage, "css/rdoc.css"))
    end

    assert_equal ["New.", "The gem's.", "The gem's."], [read("index.html"), read("css/rdoc.css"), File.read(style_sheet)]
  end

  def test_replaces_a_style_sheet_of_another_gem_and_leaves_the_gem_s
    style_sheet = link_style_sheet("The other gem's.")
    write({ "css/rdoc.css" => "New." })

    assert_equal ["New.", "The other gem's."], [read("css/rdoc.css"), File.read(style_sheet)]
  end

  def test_puts_docs_that_were_set_aside_in_the_site_when_a_program_has_a_file_of_them_open
    aside, site = %w[aside site].map { File.join(@parent, it).tap { |folder| Dir.mkdir(folder) } }
    write_file(aside, "v1.2/index.html", "New.")
    hold(File.join(aside, "v1.2/index.html"))
    RDoculous::Site::SetAside.new(folder: RDoculous::SiteFolder.new(["v1.2"]), notes: nil, aside:).write(site)

    assert_equal "New.", File.read(File.join(site, "v1.2/index.html"))
  end

  private def stop_at_a_page_that_no_one_can_write
    write({ "index.html" => "Old.", "trunk/index.html" => "Old." })
    page = File.join(@path, "trunk/index.html")
    File.chmod(0o444, page)
    @refusal = refuse("trunk/index.html")
    assert_raises(RDoculous::Error) { write({ "index.html" => "New.", "trunk/index.html" => "New." }) }
  ensure
    @refusal.let_go
    File.chmod(0o644, page)
  end

  # Makes a style sheet of the old site a hard link to a gem's, as RDoc does.
  private def link_style_sheet(text)
    write({ "index.html" => "Old." })
    Dir.mkdir(File.join(@path, "css"))
    File.join(@parent, "rdoc.css").tap do |style_sheet|
      File.write(style_sheet, text)
      File.link(style_sheet, File.join(@path, "css/rdoc.css"))
    end
  end

  private def write(files)
    RDoculous::OutputFolder.new(@path).write do |stage|
      files.each { |path, text| write_file(stage, path, text) }
      yield stage if block_given?
    end
  end

  private def write_file(folder, path, text)
    FileUtils.mkdir_p(File.dirname(File.join(folder, path)))
    File.write(File.join(folder, path), text)
  end

  private def hold(path) = @open << File.open(path)

  private def read(path) = File.read(File.join(@path, path))

  private def refuse(name) = Refusal.new(name).tap { File.singleton_class.prepend(it) }
end
