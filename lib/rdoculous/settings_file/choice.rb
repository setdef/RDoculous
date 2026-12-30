# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Choice < Data.define(:path, :folder)
      def file(checkout, places) = path&.then { given(it, checkout, places) } || SettingsFile.in(checkout, places:)

      def full_path = path&.then { File.expand_path(it, folder) }

      private def given(name, checkout, places)
        file = full_path.to_s
        raise Error, "--config takes the path of a file, and #{name} isn't one" unless File.file?(file)

        SettingsFile.new(file, head: checkout.head, name:, places:)
      end
    end
  end
end
