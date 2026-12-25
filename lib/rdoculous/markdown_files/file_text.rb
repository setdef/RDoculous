# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    module FileText
      def self.of(file, counterpart) = file.parse(file.comment).then { it.is_a?(GitHubMarkdown::Document) ? Guide.of(it, file, counterpart) : MarkupText.new(document: it, prose: Prose.of(file, counterpart)) }
    end
  end
end
