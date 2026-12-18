# frozen_string_literal: true

module RDoculous
  class PlainSource < Data.define(:text, :path)
    def leading_comment = LeadingComment::NONE

    def format = File.extname(path).delete_prefix(".").to_sym
  end
end
