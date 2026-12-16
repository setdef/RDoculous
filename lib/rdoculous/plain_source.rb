# frozen_string_literal: true

module RDoculous
  class PlainSource < Data.define(:text, :path, :including)
    def leading_comment = ""

    def format = File.extname(path).delete_prefix(".").to_sym
  end
end
