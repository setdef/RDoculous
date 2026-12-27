# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Surroundings < Data.define(:root, :files)
    NONE = new(root: RootPath.new(""), files: NoHosting::NONE)

    def from_project(path) = root.to(path)

    def destination(link) = link.out_of_root&.then { address(it) }&.then { link.at(it) }

    private def address(path) = (files.file(path) if root.in_repository?(path))
  end
end
