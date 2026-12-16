# frozen_string_literal: true

module RDoculous
  class RubySource < Data.define(:text, :path, :including)
    def leading_comment = LeadingComment.new(text, path, including).text

    def format = :ruby
  end
end
