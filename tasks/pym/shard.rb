# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "zlib"

# One of the shards into which mutation.yml splits Poka-Yoke Mutation's scope,
# one for each of its jobs, since verifying all of it in one job could take
# longer than GitHub lets a job run (docs/contributors/releasing.md, which also
# says when to delete this file). A file's shard comes from a CRC-32 of its
# path, so adding or removing a file leaves every other file in its shard. With
# andon 0, a miss in any shard fails that shard's verification, so the shards
# together pass only what a single verification of the whole scope would pass.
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
