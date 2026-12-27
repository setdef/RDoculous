# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "delegate"

module RDoculous
  class IncludePath < SimpleDelegator
    attr_reader :root

    def initialize(folders, root:)
      super(folders)
      @root = root
    end

    # RDoc takes the file from the first of them that has it.
    def places(name, page) = [File.dirname(page), *to_a].map { File.join(it, name) }
  end
end
