# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Origin < Data.define(:root, :config, :output)
      def set = read(Checkout.at(root, output:))

      private def read(checkout) = GemSet.new(checkout:, file: file(checkout))

      private def file(checkout) = SettingsFile::Choice.new(path: config, folder: root).file(checkout, SettingPlaces::OfAProject)
    end
  end
end
