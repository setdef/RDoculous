# frozen_string_literal: true

# Minitest's -W turns a Ruby warning into a failure, but only once the tests
# run. Loading this first makes a warning raised while loading anything below
# fail the run too.
require "minitest"
require "minitest/error_on_warning"

# The commit hook runs the suite with git's variables for the repository being
# committed, such as GIT_DIR in a linked worktree, and a test's git would read
# and write that repository in place of the test's.
require_relative "../tasks/git_local_variables"
ENV.update(GitLocalVariables.unset)

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "rdoculous"
require "minitest/autorun"

# The files of lib/rdoculous that requiring rdoculous alone left unloaded. It
# is read here, before any test names a constant that would load one.
lib = File.realpath(File.expand_path("../lib", __dir__))
UNLOADED_AFTER_REQUIRE = Dir.glob("rdoculous/**/*.rb", base: lib).reject { $LOADED_FEATURES.include?(File.join(lib, it)) }

require "fileutils"
require "tmpdir"
require_relative "support/core_signatures"
