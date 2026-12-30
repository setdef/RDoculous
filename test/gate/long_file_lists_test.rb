# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/gate_repository"

# A check hands a tool the name of each of the project's files, and these names
# are too long for a command line on Windows.
class LongFileListsTest < Minitest::Test
  NAMES = (1..100).map { "shop_#{'x' * 80}_#{it}" }.freeze

  def setup = @repository = GateRepository.new.copy("Rakefile", "tasks", "test/support/coverage_floor.rb")

  def teardown = @repository.delete

  def test_checks_take_more_file_names_than_a_command_line_holds
    NAMES.each { write_shop(it, it.delete("_").capitalize) }
    @repository.commit

    output, status = @repository.rake("rubycritic", "rbs:validate", "test:ruby")

    assert_predicate status, :success?, output
  end

  private def write_shop(name, constant) = @repository.write(
    "lib/#{name}.rb" => "# frozen_string_literal: true\n\n# Sells.\nmodule #{constant}\n  def self.sign(name) = name.upcase\nend\n",
    "sig/#{name}.rbs" => "# Sells.\nmodule #{constant}\n  def self.sign: (String) -> String\nend\n",
    "test/#{name}_test.rb" => "require_relative \"../lib/#{name}\"\nclass #{constant}Test < Minitest::Test\n  def test_signs = assert_equal(\"TEA\", #{constant}.sign(\"tea\"))\nend\n",
  )
end
