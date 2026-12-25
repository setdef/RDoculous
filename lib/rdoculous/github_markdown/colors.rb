# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    module Colors
      RUBY = %w[ruby-constant ruby-keyword ruby-ivar ruby-operator ruby-identifier ruby-comment ruby-regexp ruby-value ruby-string].freeze

      SCOPE = /\Ahl-[a-z0-9-]+\z/
    end
  end
end
