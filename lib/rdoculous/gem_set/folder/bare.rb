# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Folder
      module Bare
        def self.of?(folder) = !SettingsFile.in_folder?(folder.full_path)

        def self.to_s = "has no settings file"
      end
    end
  end
end
