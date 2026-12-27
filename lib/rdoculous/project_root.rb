# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ProjectRoot < Data.define(:top, :prefix)
    def self.of(git) = new(top: git.top, prefix: git.prefix)

    def path = folder.ascend.find { root?(it) }.to_s

    private def folder = Pathname(File.join(top, prefix)).cleanpath

    private def root?(folder) = folder.to_s == top || SettingsFile.in_folder?(folder)
  end
end
