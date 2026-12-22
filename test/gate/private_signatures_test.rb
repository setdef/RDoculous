# frozen_string_literal: true

require_relative "../test_helper"

# RBS leaves the folders whose names start with an underscore out of the
# signatures it loads for a library, so the signature of everything private to
# RDoculous goes under sig/_internal/.
class PrivateSignaturesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_only_the_signatures_of_rdoculous_and_its_version_are_public
    public_signatures = Dir.glob("sig/**/*.rbs", base: ROOT).grep_v(%r{\Asig/(_internal|external)/})

    assert_equal %w[sig/rdoculous.rbs sig/rdoculous/version.rbs], public_signatures.sort, "A private signature goes under sig/_internal/"
  end
end
