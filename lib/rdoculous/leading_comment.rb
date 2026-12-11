# frozen_string_literal: true

module RDoculous
  class LeadingComment
    def initialize(source, path)
      @source = RDoc::Encoding.remove_magic_comment(source)
      @path = path
    end

    def text = texts.grep(/\S/).first.to_s

    private def texts = blocks.select(&:leads?).map(&:text)

    private def blocks = matches.map { CommentBlock.of(it, @path) }

    private def matches = @source.enum_for(:scan, RubyLine::COMMENTS).filter_map { Regexp.last_match }
  end
end
