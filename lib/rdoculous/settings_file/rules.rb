# frozen_string_literal: true

module RDoculous
  class SettingsFile
    class Rules < Data.define(:schema, :head)
      def faults(document)
        # The checks beyond the schema read values that a file of the wrong shape
        # can lack.
        schema.faults(document).then { it.empty? ? beyond_schema(document) : it }
      end

      private def beyond_schema(document) = [*CommittedFile.faults(document, head), *Call.faults(document), *OldestVersion.faults(document), *CanonicalRoot.faults(document), *RootClash.faults(document)]
    end
  end
end
