# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module RootedOptions
    # RDoc looks for these from the output folder, and stops without one.
    def static_path = super.map { File.expand_path(it, root) }.select { File.exist?(it) }

    def finish = super.tap { @exclude = @exclude&.then { from_root(it) } }

    # RDoc matches a file's whole path, where a folder above the project can have
    # a name such as tmp.
    private def from_root(pattern) = /\A#{Regexp.escape(root.to_s)}.*?(?:#{pattern})/m
  end
end
