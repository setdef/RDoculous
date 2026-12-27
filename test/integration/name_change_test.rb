# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require_relative "../test_helper"

class NameChangeTest < Minitest::Test
  def setup
    @folder = Dir.mktmpdir("rdoculous-name-change-test-")
    @change = RDoculous::NameChange.new(folder: @folder, old: "Docs", new: "docs")
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_renames_a_folder_with_what_is_in_it
    FileUtils.mkdir_p(File.join(@folder, "Docs"))
    File.write(File.join(@folder, "Docs", "Price List.pdf"), "")

    assert @change.make(RDoculous::NoPatience::NONE)
    assert_equal %w[docs], Dir.children(@folder)
    assert_equal ["Price List.pdf"], Dir.children(File.join(@folder, "docs"))
  end

  # Only the error of a folder that is in use can go away while a build waits.
  def test_isn_t_made_and_doesn_t_wait_when_nothing_has_the_old_name
    pauses = []
    clock = Object.new
    clock.define_singleton_method(:sleep) { |seconds| pauses << seconds }

    refute @change.make(RDoculous::Patience.new(pauses: [1], clock:))
    assert_empty pauses
  end
end
