# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Choice < Data.define(:path, :folder)
      def file(checkout) = path&.then { given(it, checkout.head) } || SettingsFile.in(checkout)

      private def given(name, head)
        file = File.expand_path(name, folder)
        raise Error, "--config takes the path of a file, and #{name} isn't one" unless File.file?(file)

        SettingsFile.new(file, head:, name:)
      end
    end
  end
end
