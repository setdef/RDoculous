# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"

# The variables through which git tells a command which repository, work
# tree, and index to use (`git rev-parse --local-env-vars`). Git sets some of
# them for a commit hook, GIT_DIR among them in a linked worktree, and every
# command the hook starts inherits them. A git command started with them reads
# that repository, whatever folder it runs in.
module GitLocalVariables
  # Those of the variables that this process has, each with nil, which unsets
  # it in the environment of a command started with the hash, or in ENV
  # updated with it.
  def self.unset
    names, error, status = Open3.capture3("git", "rev-parse", "--local-env-vars")
    raise "git rev-parse --local-env-vars failed: #{error.strip}" unless status.success?

    names.split.filter_map { [it, nil] if ENV.key?(it) }.to_h
  end
end
