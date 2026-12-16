# frozen_string_literal: true

# Minitest's -W turns a Ruby warning into a failure, but only once the tests
# run. Loading this first makes a warning raised while loading anything below
# (SimpleCov's deprecation notices included) fail the run too.
require "minitest"
require "minitest/error_on_warning"

# The commit hook runs the suite with git's variables for the repository being
# committed, such as GIT_DIR in a linked worktree, and a test's git would read
# and write that repository in place of the test's.
IO.popen(%w[git rev-parse --local-env-vars], &:read).split.each { ENV.delete(it) }

require "simplecov"
SimpleCov.start do
  # The suite runs in one process, so there is nothing to merge, and a
  # result left in coverage/ by an earlier run would otherwise only raise a
  # warning about its age, which fails the run.
  merging false
  # SimpleCov counts each file under lib/, and counts one that no test
  # loads as one with no line run.
  cover "lib/**/*.rb"
  coverage :line do
    minimum 100, per: :file
  end
  coverage :branch do
    minimum 100, per: :file
  end
end

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "rdoculous"
require "minitest/autorun"

# The files of lib/rdoculous that requiring rdoculous alone left unloaded. It
# is read here, before any test names a constant that would load one.
lib = File.realpath(File.expand_path("../lib", __dir__))
UNLOADED_AFTER_REQUIRE = Dir.glob("rdoculous/**/*.rb", base: lib).reject { $LOADED_FEATURES.include?(File.join(lib, it)) }

require "fileutils"
require "tmpdir"

# The folder where the tests' builds keep their record of the sites they
# built, so that no test writes into the state folder of the computer it
# runs on.
TEST_STATE = Dir.mktmpdir("rdoculous-state-")
Minitest.after_run { FileUtils.rm_rf(TEST_STATE) }
