# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module LeftOut
    def left_out = @left_out ||= Set.new

    def leave_out(path, error)
      remove_file(path)
      left_out << "leaving out #{path}, which RDoc can't parse: #{ParseFailure.new(error:).reason}"
    end
  end
end
