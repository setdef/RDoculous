# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoDocs
    # Not the project's version-index template, which can count on a version.
    class Page < Data.define(:look)
      TEMPLATE = Template.read("no_docs/page.html.erb")

      def folder = SiteFolder::ROOT

      def write(site) = File.write(File.join(site, RDoculous::Page::MAIN), TEMPLATE.result_with_hash(locals))

      private def locals = { name: look.name, notice: Notice::TEXT, canonical_url: look.address(RDoculous::Page::MAIN) }
    end
  end
end
