# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Overview < Data.define(:links, :members)
      def blocks
        # A long description would put the signatures out of reach of an agent
        # that reads only the start of a file.
        Outline.sections({ "Signatures" => signatures, "Description" => description, "Definition" => definition })
      end

      private def signatures = SignatureList.new(members: members.select(&:signed?)).blocks

      private def description = Commentary.new(object: klass, links:).of(ClassPage::Description.new(klass).document)

      private def definition = RelationLine.all(ClassPage::Origins.new(klass).relations, links)

      private def klass = links.klass
    end
  end
end
