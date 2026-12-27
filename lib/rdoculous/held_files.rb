# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class HeldFiles
    def initialize(git:, point:, hosting:)
      @git = git
      @point = point
      @hosting = hosting
      @addresses = {}
    end

    def file(path) = @addresses.fetch(path) { @addresses[path] = address(path) }

    private def address(path) = @hosting.file(path)&.then { it if held?(path) }

    private def held?(path) = @git.list(["ls-tree", "-z", @point.id, path]).any? { !TreeEntry.parse(it).submodule? }
  end
end
