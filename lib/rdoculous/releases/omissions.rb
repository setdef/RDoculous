# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Releases
    class Omissions
      WITHOUT_FOLDER = "%s, whose commit doesn't have the project's folder"

      WITHOUT_DOCS = "%s, whose commit has nothing to document"

      attr_reader :to_a

      def initialize(without_folder) = @to_a = without_folder.map { format(WITHOUT_FOLDER, it.label) }

      def without_docs(tag) = to_a << format(WITHOUT_DOCS, tag.label)
    end
  end
end
