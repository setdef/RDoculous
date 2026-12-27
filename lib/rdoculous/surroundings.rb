# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Surroundings < Data.define(:root, :files)
    NONE = new(root: RootPath.new(""), files: NoHosting::NONE)

    def from_project(path) = root.to(path)

    def around?(link) = link.out_of_root&.then { root.in_repository?(it) }

    def destination(link) = address(link)&.then { link.at(it) }

    private def address(link) = (files.file(link.out_of_root.to_s) if around?(link))
  end
end
