# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Folder
      module Elsewhere
        # Git lists no file of one repository in another, and a build of the gem
        # alone doesn't look for settings outside its repository.
        def self.of?(folder) = folder.way.any? { it.join(".git").exist? }

        def self.to_s = "is in another Git repository"
      end
    end
  end
end
