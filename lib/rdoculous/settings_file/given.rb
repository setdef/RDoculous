# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Given
      def initialize(path, folder:, head:)
        @path = path
        @file = SettingsFile.new(File.expand_path(path, folder), head:, name: path)
      end

      def settings
        raise Error, "--config takes the path of a file, and #{@path} isn't one" unless @file.present?

        @file.settings
      end
    end
  end
end
