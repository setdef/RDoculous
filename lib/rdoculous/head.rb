# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Head
    def initialize(git) = @git = git

    def name = "HEAD"

    def id = @id ||= @git.run("rev-list", "--max-count=1", name, "--").chomp

    alias ref id
  end
end
