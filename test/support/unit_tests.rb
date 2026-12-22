# frozen_string_literal: true

require "minitest"
require "tmpdir"

# Fails a unit test that uses a file, a process, a thread, or a socket.
# `rake test:unit` loads it, so a test in the wrong folder fails the fast tier
# instead of slowing it.
#
# File.open, system, and backticks pass, because Minitest writes the diff of a
# failure with them.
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

  # The refusals start with the first test, once every file of the tests and
  # of RDoculous has loaded.
  def before_setup
    REFUSALS.each { |owner, refusal| owner.singleton_class.prepend(refusal) }
    super
  end
end

Minitest::Test.prepend(UnitTests)
