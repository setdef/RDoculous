# frozen_string_literal: true

module RDoculous
  module ClassPage
    class CallSeq < Data.define(:code_object)
      def lines = (code_object.call_seq || plain).lines

      # RDoc can say that a method has a call-seq and give none, as for an
      # alias of a method documented in C, whose parameters it doesn't know.
      private def plain = "#{code_object.name}#{code_object.param_seq unless code_object.has_call_seq?}"
    end
  end
end
