# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LeftOutFiles
    def left_out_files = @left_out_files ||= {}

    def leave_out(path, error)
      remove_file(path)
      left_out_files[path] = ParseFailure.new(error:).reason
    end
  end
end
