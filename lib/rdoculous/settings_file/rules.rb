# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Rules < Data.define(:schema, :head)
      VALUE_CHECKS = [Call, TagsSetting, OldestVersion, CanonicalRoot, RootClash].freeze

      def faults(document)
        # The checks beyond the schema read values that a file of the wrong shape
        # can lack.
        schema.faults(document).then { it.empty? ? beyond_schema(document) : it }
      end

      private def beyond_schema(document) = [*CommittedFile.faults(document, head), *VALUE_CHECKS.flat_map { it.faults(document) }]
    end
  end
end
