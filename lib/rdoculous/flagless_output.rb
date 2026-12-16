# frozen_string_literal: true

require "fileutils"

module RDoculous
  module FlaglessOutput
    def document(options)
      super
      FileUtils.rm_f(output_flag_file(@options.op_dir))
    end
  end
end
