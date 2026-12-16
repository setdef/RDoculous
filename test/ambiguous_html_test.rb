# frozen_string_literal: true

require "stringio"
require_relative "test_helper"
require_relative "support/repository"

class AmbiguousHtmlTest < Minitest::Test
  AMBIGUOUS = "<frameset><script>1</script></frameset>"

  SELMA = %(ParsingAmbiguity(ParsingAmbiguityError { on_tag_name: "script" }))

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_stops_a_build_on_raw_html_in_a_ruby_comment_with_the_page_and_the_version
    @repository.write("README.md" => "# Shop\n", "lib/a.rb" => "# :markup: markdown\n# Docs.\n#\n# #{AMBIGUOUS}\nclass A; end\n").commit

    assert_equal [1, stopped("trunk: A.html")], build
  end

  private def stopped(origin) = "rdoculous: building trunk\nrdoculous: #{origin} has HTML that a browser could read in more than one way, so RDoculous can't read it: #{SELMA}\n"

  private def build
    err = StringIO.new
    status = RDoculous::CommandLine.new(out: StringIO.new, err:, folder: @repository.root, built_sites: RDoculous::BuiltSites.in(TEST_STATE)).run(["build"])
    [status, err.string]
  end
end
