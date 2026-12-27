# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class GitBlobsTest < Minitest::Test
  def test_reads_no_blobs_without_starting_git = assert_empty RDoculous::Git.new("shop", program: "rdoculous-missing-git").blobs([])
end
