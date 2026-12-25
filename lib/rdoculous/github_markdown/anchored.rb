# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Anchored < Data.define(:url, :destination)
      FRAGMENT = /(?<=#).*/m

      def to_s = url.sub(FRAGMENT) { destination.anchor(it) }
    end
  end
end
