# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "minitest"
require "tmpdir"

# `rake test:unit` loads this file, so that a test in the wrong folder fails the
# fast tier instead of slowing it. File.open, system, and backticks pass,
# because Minitest writes the diff of a failure with them.
module UnitTests
  CALLS = {
    IO => %i[new popen read binread write binwrite],
    Dir => %i[mktmpdir],
    Process => %i[spawn fork],
    Thread => %i[new start fork],
  }.freeze

  REFUSALS = CALLS.transform_values do |names|
    Module.new do
      names.each { |name| define_method(name) { |*| raise "A unit test can't call #{self}.#{name}. Move this test to test/integration/." } }
    end
  end

  # Loading the tests and RDoculous reads files, so the refusals start with the
  # first test.
  def before_setup
    REFUSALS.each { |owner, refusal| owner.singleton_class.prepend(refusal) }
    super
  end
end

Minitest::Test.prepend(UnitTests)
