# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Introduction < Data.define(:root)
      # RDoc's limit for a description.
      LIMIT = 150

      WHOLE_WORDS = /\A.{1,#{LIMIT}}(?=\s)/

      def self.cut(words) = (words.length > LIMIT) ? "#{words[WHOLE_WORDS] || words[0...LIMIT]}…" : words

      def self.words(node) = Text.without_images(node).split.join(" ")

      def to_s = Introduction.cut(texts.find { !it.empty? }.to_s)

      private def texts = blocks.lazy.map { Introduction.words(it) }

      private def blocks = nodes(:paragraph) + nodes(:heading)

      private def nodes(type) = root.walk.select { it.type == type }
    end
  end
end
