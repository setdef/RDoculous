# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Minitest's -W fails a run on a warning only once the tests run. Loading this
# first makes a warning while loading the rest fail it too.
require "minitest"
require "minitest/error_on_warning"

# The commit hook runs the suite with Git's variables for the repository being
# committed, such as GIT_DIR in a linked worktree. With them, a test's git would
# read and write that repository.
require_relative "../tasks/git_local_variables"
ENV.update(GitLocalVariables.unset)

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "rdoculous"
require "minitest/autorun"

# Read before any test names a constant, which would load its file.
lib = File.realpath(File.expand_path("../lib", __dir__))
UNLOADED_AFTER_REQUIRE = Dir.glob("rdoculous/**/*.rb", base: lib).reject { $LOADED_FEATURES.include?(File.join(lib, it)) }

require "fileutils"
require "tmpdir"
require_relative "support/core_signatures"
