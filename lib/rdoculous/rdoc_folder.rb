# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "rdoc/rdoc"

module RDoculous
  class RDocFolder
    # The rest of RDoc's message is about --op, which RDoculous calls --output.
    REASON = /\S.*?(?=\.?$)/

    def initialize(path)
      @path = path
      @options = RDoc::Options.new
      @rdoc = RDoc::RDoc.new.tap { it.options = @options }
    end

    def admit
      @rdoc.setup_output_dir(@path, @options.force_update)
    rescue RDoc::Error => error
      raise Error, "#{error.message[REASON]}. Name another folder with --output."
    end

    def mark(time) = @rdoc.update_output_dir(@path, time)
  end
end
