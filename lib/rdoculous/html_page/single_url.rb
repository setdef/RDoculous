# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class SingleUrl < Data.define(:text)
      def map_urls = yield(text)
    end
  end
end
