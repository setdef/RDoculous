# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "delegate"

module RDoculous
  class StageFolder < SimpleDelegator
    def initialize(path, part)
      super(FolderPath.new(path))
      @part = part
    end

    def supply(files) = Copy.new(path).write(@part.read(missing(files)))

    # Each read starts git, and many pages can include one file.
    private def missing(files) = files.reject { File.exist?(it) }.map { relative(it) }
  end
end
