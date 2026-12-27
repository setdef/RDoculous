# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

# The disk that the tests run on ignores case, or tells it apart, and the build
# has to be right on both.
class MergedNamesOfABuildTest < Minitest::Test
  FILES = {
    "docs/guide.md" => "# How to shop\n",
    "lib/shop.rb" => "# The parts.\nmodule Docs\n  class Page\n  end\nend\n\nmodule Shop\n  class Api\n  end\n\n  class API\n  end\nend\n",
    "assets/Logo.svg" => "<svg/>\n",
    "assets/logo.svg" => "<svg></svg>\n",
  }.freeze

  def setup
    @repository = Repository.new.write("README.md" => "# Shop\n\n![Ours](assets/Logo.svg) ![Theirs](assets/logo.svg)\n").commit
    add_files
    @repository.git("tag", "v1.0.0")
    err = StringIO.new
    @status = RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root).run(["build"])
    @warnings = err.string.lines(chomp: true).grep(/ignores case|^  /)
  end

  def teardown = @repository.delete

  def test_finishes_and_puts_the_site_in_place
    assert_equal 0, @status
    assert_path_exists File.join(@repository.root, "tmp/site/trunk/docs/guide_md.html")
  end

  def test_says_what_the_disk_took_for_one_and_nothing_when_it_tells_case_apart = assert_equal(disk_ignores_case? ? expected : [], @warnings)

  private def expected
    heading = "rdoculous: this disk ignores case, so each of these pairs of"
    [
      "#{heading} folders is one folder on it. On a server that tells case apart, as most do, links to one folder of each pair lead nowhere. A build on Linux, as in CI, gives a site that works everywhere:",
      "  Docs/ and docs/, in trunk and v1.0.0",
      "#{heading} files is one file on it, and the site has only one of the two. On a server that tells case apart, as most do, links to one of each pair lead nowhere. A build on Linux, as in CI, gives a site that works everywhere:",
      "  Shop/API.html and Shop/Api.html, in trunk and v1.0.0",
      "  assets/Logo.svg and assets/logo.svg, in trunk and v1.0.0",
    ]
  end

  # The files go into Git's index without a checkout, so that the commit can
  # have two names that this disk takes for one.
  private def add_files
    FILES.each do |path, text|
      blob = @repository.git("hash-object", "-w", "--stdin", input: text).strip
      @repository.git("update-index", "--add", "--cacheinfo", "100644,#{blob},#{path}")
    end
    @repository.git("commit", "--quiet", "--no-verify", "--message", "Change")
  end

  private def disk_ignores_case? = File.exist?(File.join(@repository.root, "readme.MD"))
end
