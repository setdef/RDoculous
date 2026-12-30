# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GivenFile < Data.define(:path, :head)
    def copy(folder) = Copy.new(folder).write(contents)

    # RDoc copies a style sheet into a version's folder in this way.
    def copy_flat(folder) = Copy.new(folder).write(contents.transform_keys { File.basename(it) })

    def template = IndexTemplate.of(path, contents.fetch(path))

    private def contents = head.read([path])
  end
end
