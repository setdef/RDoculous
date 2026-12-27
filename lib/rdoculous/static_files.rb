# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class StaticFiles < Data.define(:paths, :contents)
    def self.of(version) = at(version.rdoc_options.static_path, version)

    def self.at(paths, version) = new(paths:, contents: version.copies(paths.among(version.listed)))

    def arguments(folder)
      Copy.new(folder).write(contents)
      paths.present(folder).flat_map { ["--copy-files", it] }
    end

    NONE = new(paths: OptionPaths.new(paths: []), contents: {})
  end
end
