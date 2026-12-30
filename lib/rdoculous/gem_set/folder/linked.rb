# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Folder
      module Linked
        def self.of?(folder) = folder.way.any?(&:symlink?)

        def self.to_s = "a symbolic link leads to"
      end
    end
  end
end
