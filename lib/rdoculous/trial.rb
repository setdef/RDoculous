# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "rdoc/rdoc"

module RDoculous
  class Trial < Data.define(:part)
    def self.of(version, path) = new(Docs.new(version:, files: version.read([path]), sections: version.sources.sections))

    # The build of the version prints RDoc's warnings.
    def documents? = Silence.during { RunFolder.open { parsed_in?(it) } }

    private def parsed_in?(folder) = RDoc::RDoc.new.parses_any?(part.options, arguments(folder))

    private def arguments(folder) = part.stage(folder).arguments
  end
end
