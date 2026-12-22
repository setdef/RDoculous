# frozen_string_literal: true

require "fileutils"

module RDoculous
  module FlaglessOutput
    def document(options)
      super
      # No later run writes into the folder, so none needs RDoc's record of when
      # this one did.
      FileUtils.rm_f(output_flag_file(@options.op_dir))
    end
  end
end
