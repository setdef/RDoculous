# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  class AnchorText < Data.define(:path, :derived, :from, :written)
    def self.at(path, derived) = new(path:, derived:, from: derived, written: nil)

    def self.folder(path) = at(path.join("/"), path.fetch(-1))

    def self.source(file) = at(file, File.basename(file, ".*"))

    def call(text) = written ? self : with(written: text)

    def rewrite(pattern, replacement) = with(derived: derived.gsub(pattern, replacement))

    def humanized = written || Inflection.anchor_text(derived)

    def verbatim = written || derived

    def html(unchanged) = rewritten? ? ERB::Util.h(verbatim) : unchanged

    private def rewritten? = written || derived != from
  end
end
