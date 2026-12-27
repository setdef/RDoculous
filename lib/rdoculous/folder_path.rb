# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FolderPath < Data.define(:path)
    def holds?(file) = File.expand_path(file).start_with?(prefix)

    def confine(file) = holds?(file) ? file : raise(Error, yield)

    def inside(name) = File.expand_path(name, path).then { it if holds?(it) }

    def relative(file) = File.expand_path(file).delete_prefix(prefix)

    private def prefix = File.join(path, "")
  end
end
