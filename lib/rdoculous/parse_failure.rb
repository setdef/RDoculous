# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class ParseFailure < Data.define(:error)
    BUFFER_NAME = "a.rbs:"

    def reason = error.message[/.*/].to_s.delete_prefix(BUFFER_NAME)
  end
end
