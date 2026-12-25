# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "delegate"

module RDoculous
  class Theme
    class BodyTemplate < SimpleDelegator
      HEAD = "<%= render RDoculous::Theme::AlternateLinks::PARTIAL %>\n"

      # RDoc puts a page's template right after its _head.rhtml and leaves the
      # head open, so what comes first in the template is in the head.
      def read(...) = "#{HEAD}#{super}"
    end
  end
end
