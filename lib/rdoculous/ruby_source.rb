# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class RubySource < Data.define(:text, :path, :including)
    def leading_comment = LeadingComment.new(text, path, including).comment

    def format = :ruby
  end
end
