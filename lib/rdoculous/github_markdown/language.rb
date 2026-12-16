# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Language < Data.define(:name)
      RUBY = %w[ruby jruby macruby rake rb rbx].freeze

      DRAWN = %w[mermaid].freeze

      class Unnamed
        def colored? = false

        def ruby? = false
      end

      UNNAMED = Unnamed.new

      def self.of(info) = info.split.first&.then { new(name: it.downcase) } || UNNAMED

      def colored? = !DRAWN.include?(name)

      def ruby? = RUBY.include?(name)

      def to_s = name
    end
  end
end
