# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class LinklessHtml
    module Heading
      def to_html = @linkless_html ||= LinklessHtml.new
    end
  end
end
