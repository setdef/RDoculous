# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class EndTag < Data.define(:text, :element)
        def read(open) = open.finish(element) ? text : ""
      end
    end
  end
end
