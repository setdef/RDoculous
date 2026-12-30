# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module SiteOptions
    def writes_options? = @write_options

    # What a site can't follow gives way to what it has.
    def keep_to_a_site
      @pipe = @dry_run = @write_options = @coverage_report = @server_port = false
      override(RDocOptions::Overrides.of(self))
    end
  end
end
