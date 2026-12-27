# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class VersionDocs < Data.define(:look, :console)
      def parts(aside) = after(SetAside.of(of(look.switcher.latest), aside))

      protected def beside(latest) = by_folder.merge(latest.folder => latest).values

      private def after(latest) = with(look: look.knowing(latest.notes)).beside(latest)

      private def by_folder = look.versions.to_h { [it.folder, of(it)] }

      private def of(version) = Announced.new(reference: Reference.new(look:, version:, console:), label: version.label, console:)
    end
  end
end
