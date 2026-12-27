# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RealFolder < FolderPath
    def self.of(folder) = new(path: LongPath.of(File.realpath(folder)))
  end
end
