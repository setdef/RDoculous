# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class PageIds < Data.define(:names)
      ATTRIBUTE = /\s(?:id|name)="#{ID_PREFIX}([^"]*)"/

      def self.of(html) = new(names: html.scan(ATTRIBUTE).flatten)

      def anchor(fragment) = names.include?(PercentEscapes.read(fragment)) ? "#{ID_PREFIX}#{fragment}" : fragment
    end
  end
end
