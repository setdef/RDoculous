# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Member < Data.define(:checkout, :written)
      def self.at(set, folder)
        checkout = set.checkout.within(folder.path)
        new(checkout:, written: MemberSettings.new(set:, folder:, file: folder.settings_file(checkout)))
      end

      def at_home(checkout, file) = with(checkout:, written: written.with(file:))

      def name = MemberName.new(given: settings.name, folder:, head: checkout.head).to_s

      def settings = written.settings

      def project = MemberProject.new(checkout, settings:)

      def job(stage, origin) = Job.new(name:, folder: folder.path, site: folder.site(stage), origin:)

      private def folder = written.folder
    end
  end
end
