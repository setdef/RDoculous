# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  class OldFile < Data.define(:path)
    def rewrite(file) = (write(file) unless File.identical?(file, path))

    private def write(file)
      # RDoc hard-links its style sheets into a site, so writing into such a file
      # would change an installed gem.
      raise Errno::EACCES if names > 1

      # Windows doesn't replace a file that a program has open, but lets a build
      # write into it, as RDoc does, when the program shares it for writing.
      FileUtils.copy_file(file, path)
    end

    private def names = path.exist? ? path.stat.nlink : 0
  end
end
