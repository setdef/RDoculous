# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class PageFiles < Data.define(:urls)
      NONE = new(urls: {})

      def of(page) = urls[page]
    end
  end
end
