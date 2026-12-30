# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Request
    class Line < Data.define(:arguments)
      def request = Parsed.new(output:).request

      private def output
        Ferro::UsageLib::Parser.new(Help::SPEC).parse([Help::SPEC.bin, *arguments])
      rescue Ferro::UsageLib::Miette::Error => error
        raise Mistake, "#{error.message}\nrun rdoculous --help to see how to use RDoculous"
      end
    end
  end
end
