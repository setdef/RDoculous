# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class PlainSource < Data.define(:text, :path)
    def leading_comment = LeadingComment::NONE

    def format = File.extname(path).delete_prefix(".").to_sym
  end
end
