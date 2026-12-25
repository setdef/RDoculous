# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module Titled
    def with_under_title(html)
      formatter.put_under_title(html)
      self
    end
  end
end
