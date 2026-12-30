# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Text < Data.define(:string, :name)
      VALUE_CHECKS = [Call, *TextCheck::ALL].freeze

      def document
        Ferro::Kdl::KdlDocument.parse(string)
      rescue Ferro::Kdl::KdlError => error
        stop(diagnosed(error), "#{name} isn't KDL")
      rescue EncodingError
        stop([], "#{name} isn't UTF-8 text")
      end

      def misshapen
        lines(Schema::SETTINGS.faults(document))
      rescue Error => error
        error.message.lines(chomp: true)
      end

      # These checks read values that a file of the wrong shape can lack.
      def wrong_values = lines(VALUE_CHECKS.flat_map { it.faults(document) })

      def lines(faults) = faults.map { it.report(name, string) }

      private def stop(faults, *summary) = raise(Error, [*summary, *lines(faults)].join("\n"))

      private def diagnosed(error) = error.diagnostics.map { Fault.of(it) }
    end
  end
end
