# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class CallSeq < Data.define(:code_object)
      def lines = (code_object.call_seq || plain).lines

      private def plain
        # RDoc can say that an alias of a method documented in C has a call-seq,
        # and then give none. It doesn't know that method's parameters.
        "#{code_object.name}#{code_object.param_seq unless code_object.has_call_seq?}"
      end
    end
  end
end
