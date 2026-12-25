# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require_relative "../test_helper"

class AssemblyTest < Minitest::Test
  Versions = Data.define(:asides) do
    def parts(aside)
      asides << aside
      []
    end
  end

  def test_sets_the_latest_version_s_docs_aside_in_a_hidden_folder_of_the_site_s = Dir.mktmpdir do |site|
    asides = []
    RDoculous::Site::Assembly.new(folder: site, versions: Versions.new(asides), others: []).write

    assert_equal([[site, "."]], asides.map { [File.dirname(it), File.basename(it)[0]] })
  end
end
