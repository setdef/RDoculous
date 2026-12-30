# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ProjectRoot < Data.define(:top, :prefix)
    def self.of(git) = new(top: git.top, prefix: git.prefix)

    def path = roots.first.to_s

    def above = roots.drop(1)

    private def roots = Ancestry.new(top:, folder:).with_settings

    private def folder = Pathname(File.join(top, prefix)).cleanpath
  end
end
