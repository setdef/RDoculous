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
  end
end
