# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rdoculous"

class CountingGit < RDoculous::Git
  attr_reader :tree_listings

  def initialize(folder)
    super
    @tree_listings = 0
  end

  def list(arguments)
    @tree_listings += 1 if arguments.first == "ls-tree"
    super
  end
end
