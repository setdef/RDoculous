# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OptionPaths < Data.define(:paths)
    # Stands for the project's root, so that .. leads out of it.
    ROOT = "/project"

    def self.full(path) = File.join(File.expand_path(path, ROOT), "")

    def among(files) = files.select { covers?(it) }

    def covers?(file) = paths.any? { OptionPaths.full(file).start_with?(OptionPaths.full(it)) }

    def present(folder) = paths.map { File.expand_path(it, folder) }.select { File.exist?(it) }
  end
end
