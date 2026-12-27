# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  module RunFolder
    # RDoc finds the folders that its options give from the current one.
    def self.open(&) = Dir.mktmpdir { enter(RealFolder.of(it).path, &) }

    def self.enter(folder) = Dir.chdir(folder) { yield folder }

    private_class_method :enter
  end
end
