# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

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
