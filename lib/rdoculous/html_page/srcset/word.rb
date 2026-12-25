# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class Srcset
      class Word < Data.define(:text)
        def url? = !DESCRIPTOR.match?(text)

        def url = text.delete_suffix(",")

        def lead = url? ? "#{yield(url)}#{text.delete_prefix(url)}" : text
      end
    end
  end
end
