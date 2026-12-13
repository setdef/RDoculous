# frozen_string_literal: true

module RDoculous
  class LeadingComment
    def initialize(source, path)
      @comments = RubyComments.new(source: RDoc::Encoding.remove_magic_comment(source))
      @path = path
    end

    def text = texts.grep(/\S/).first.to_s

    private def texts = @comments.blocks(@path).select(&:leads?).map(&:text)
  end
end
