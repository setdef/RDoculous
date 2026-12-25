# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "zlib"

# One of the shards into which CI splits Poka-Yoke Mutation's scope, so that
# each shard's job verifies its files on a runner of its own, at once with
# the others. A file's shard comes from a CRC-32 of its path, so adding or
# removing a file leaves every other file in its shard. With andon 0, a miss
# in any shard fails that shard's job, so the shards' jobs together pass only
# what a single verification of the whole scope would pass.
#
# CI splits the scope because verifying all of it with pym 0.2.0 takes about
# two hours on one runner (docs/contributors/releasing.md). Delete this file
# once a release of pym that verifies it all on one runner within 30 minutes is
# in mise.toml.
PymShard = Data.define(:number, :count) do
  def initialize(number:, count:)
    number = Integer(number)
    count = Integer(count)
    raise ArgumentError, "Poka-Yoke Mutation has no shard #{number} of #{count}" unless (1..count).cover?(number)

    super
  end

  def files(paths) = paths.select { Zlib.crc32(it) % count == number - 1 }
end

# The files that Poka-Yoke Mutation makes red rabbits from: `scope` in
# .config/pym/config.kdl, as a test of the gate checks.
PymShard::SCOPE = "lib/**/*.rb"
