# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Job < Data.define(:name, :folder, :site, :origin)
      include ByName

      def self.from(values) = new(**values, site: GemSite.new(path: values.fetch(:site)), origin: Origin.new(**values.fetch(:origin)))

      def values = { name:, folder:, site: site.path, origin: origin.to_h }

      def build(console) = Site.new(project:, output: site.output, console:, shared: SharedFiles::BesideTheSite).build

      private def project = origin.set.member(folder).project
    end
  end
end
