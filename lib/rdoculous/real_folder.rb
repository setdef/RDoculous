# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RealFolder < Data.define(:path)
    def self.of(folder) = new(path: LongPath.of(File.realpath(folder)))

    def holds?(file) = file.start_with?(prefix)

    def relative(file) = file.delete_prefix(prefix)

    private def prefix = File.join(path, "")
  end
end
