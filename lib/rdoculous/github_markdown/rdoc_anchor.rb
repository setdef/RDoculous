# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RDocAnchor < Data.define(:name, :id)
      # RDoc's class for an element that has a heading's older id. Its theme
      # makes room over one, and marks the heading after one.
      CLASS = "legacy-anchor"

      def self.of(heading) = new(name: heading.label, id: heading.legacy_label)

      def numbered(formatter) = with(name: formatter.deduplicate_heading_id(name), id: formatter.deduplicate_heading_id(id))

      def put_before(heading) = heading.insert_before(Commonmarker::Node.new(:html_block, literal: html))

      private def html = %(<a id="#{id}"#{%( name="#{name}") unless name.empty?} class="#{CLASS}"></a>)
    end
  end
end
