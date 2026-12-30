# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/gate_repository"

# No check of the gate fails for a file that git ignores, whether the file is
# there as the check starts or appears while it runs.
class IgnoredFilesTest < Minitest::Test
  HEADER = "# SPDX-FileCopyrightText: 2026 setdef\n# SPDX-License-Identifier: AGPL-3.0-or-later\n"

  def setup = @repository = GateRepository.new

  def teardown = @repository.delete

  def test_reuse_lint_passes_when_an_ignored_file_appears_while_it_runs
    @repository.copy "tasks/quality.rake", "tasks/project_files.rb", "tasks/git_local_variables.rb", "LICENSES/AGPL-3.0-or-later.txt"
    @repository.write "Rakefile" => "#{HEADER}import \"tasks/quality.rake\"\n", ".gitignore" => "#{HEADER}tmp/\n"
    @repository.commit
    appearing = File.join(@repository.root, "tmp/report.html")

    output, status = @repository.rake("reuse:lint", "PYTHONPATH" => File.join(GateRepository::PROJECT, "test/support/appearing_file"), "PYTHONDONTWRITEBYTECODE" => "1", "APPEARING_FILE" => appearing)

    assert_path_exists appearing
    assert_predicate status, :success?, output
  end

  CHECKS = %w[test:unit test:ruby flog flay reek rubycritic steep rbs:validate shellcheck rdoc:coverage].freeze

  # Each is a file that the check that reads its folder would fail for.
  IGNORED = {
    "lib/scratch.rb" => "class Scratch\n  def x(a, b)\n    eval(a)\n  end\nend\n",
    "sig/scratch.rbs" => "class Scratch < Missing\nend\n",
    "bin/scratch" => "#!/bin/sh\necho $1\n",
    "bin/scratch.d/notes" => "A folder, which no check can read as a script.\n",
    "test/scratch_test.rb" => "require \"minitest/autorun\"\nclass ScratchTest < Minitest::Test\n  def test_fails = flunk\nend\n",
  }.freeze

  def test_the_checks_pass_with_ignored_files_where_they_look
    @repository.copy "Rakefile", "Steepfile", ".reek.yml", "tasks", "test/support/unit_tests.rb", "test/support/coverage_floor.rb"
    @repository.write ".gitignore" => "scratch*\n",
      "lib/shop.rb" => "# frozen_string_literal: true\n\n# Sells.\nmodule Shop\n  def self.sign(name) = name.upcase\nend\n",
      "sig/shop.rbs" => "# Sells.\nmodule Shop\n  # The sign over the door.\n  def self.sign: (String) -> String\nend\n",
      "bin/serve" => "#!/bin/sh\necho serving\n",
      "exe/rdoculous" => "",
      "test/shop_test.rb" => "require_relative \"../lib/shop\"\nclass ShopTest < Minitest::Test\n  def test_sells = assert_equal(\"TEA\", Shop.sign(\"tea\"))\nend\n"
    @repository.commit
    @repository.write IGNORED

    output, status = @repository.rake(*CHECKS)

    assert_predicate status, :success?, output
  end
end
