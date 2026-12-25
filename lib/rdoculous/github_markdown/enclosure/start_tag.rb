# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Enclosure
      class StartTag < Data.define(:text, :element)
        def read(open) = text.tap { open.start(element) }
      end
    end
  end
end
