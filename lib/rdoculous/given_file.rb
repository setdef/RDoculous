# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GivenFile < Data.define(:path, :head)
    def copy(folder) = Copy.new(folder).write(contents)

    def template = IndexTemplate.of(path, contents.fetch(path))

    private def contents = head.read([path])
  end
end
