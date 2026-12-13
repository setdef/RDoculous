# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    module Reading
      def read_file(filename, *conversion) = Choice::FILE.match?(filename) ? GitHubMarkdown.unicode(File.binread(filename)) : super
    end
  end
end

RDoc::Encoding.singleton_class.prepend(RDoculous::GitHubMarkdown::Reading)
