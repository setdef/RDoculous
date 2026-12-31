# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HtmlPage
    class Srcset
      class Candidate < Data.define(:text)
        URL = /[^\s,](?:\S*[^\s,])?/

        def url = text[URL].to_s

        def lead = "#{yield(url)}#{text.delete_prefix(url)}"
      end
    end
  end
end
