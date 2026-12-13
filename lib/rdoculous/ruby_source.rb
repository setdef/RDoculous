# frozen_string_literal: true

module RDoculous
  class RubySource < Data.define(:text, :path)
    def leading_comment = LeadingComment.new(text, path).text

    def format = :ruby
  end
end
