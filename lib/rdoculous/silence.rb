# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Silence
    # RDoc prints its warnings on Ruby's streams, and has no option for all of
    # them.
    def self.during
      streams = [$stdout, $stderr]
      File.open(File::NULL, "w") do |null|
        direct(null, null)
        yield
      end
    ensure
      direct(streams.fetch(0), streams.fetch(1))
    end

    def self.direct(out, err)
      $stdout = out
      $stderr = err
    end

    private_class_method :direct
  end
end
