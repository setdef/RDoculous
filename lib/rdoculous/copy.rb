# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  class Copy
    def initialize(folder) = @folder = folder

    def write(files) = files.filter_map { |path, bytes| place(path, bytes) }

    private def place(path, bytes)
      file = inside(path)
      return if File.exist?(file)

      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, bytes)
      file
    end

    private def inside(path) = File.expand_path(path, @folder).tap { raise Error, "#{path} names a file outside the version's folder" unless inside?(it) }

    private def inside?(file) = file.start_with?(File.join(@folder, ""))
  end
end
