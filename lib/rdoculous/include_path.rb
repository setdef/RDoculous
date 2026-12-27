# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "delegate"

module RDoculous
  class IncludePath < SimpleDelegator
    def initialize(folders, root:)
      super(folders)
      @root = File.expand_path(root)
    end

    def holds?(file) = File.expand_path(file).start_with?(File.join(@root, ""))

    def relative(file) = Pathname.new(File.expand_path(file)).relative_path_from(@root).to_s
  end
end
