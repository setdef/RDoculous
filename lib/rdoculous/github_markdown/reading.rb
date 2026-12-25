# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    module Reading
      def read_file(filename, *conversion) = Choice::FILE.match?(filename) ? GitHubMarkdown.unicode(File.binread(filename)) : super
    end
  end
end
