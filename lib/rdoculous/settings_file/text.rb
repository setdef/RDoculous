# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsFile
    class Text < Data.define(:string, :name)
      def document
        Ferro::Kdl::KdlDocument.parse(string)
      rescue Ferro::Kdl::KdlError => error
        stop(diagnosed(error), "#{name} isn't KDL")
      rescue EncodingError
        stop([], "#{name} isn't UTF-8 text")
      end

      def checked(rules) = document.tap { |read| refuse(rules.faults(read)) }

      private def refuse(faults) = (stop(faults) unless faults.empty?)

      private def stop(faults, *summary) = raise(Error, [*summary, *lines(faults)].join("\n"))

      private def lines(faults) = faults.map { it.report(name, string) }

      private def diagnosed(error) = error.diagnostics.map { Fault.of(it) }
    end
  end
end
