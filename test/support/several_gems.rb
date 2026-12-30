# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Has the command in ARGV build a repository with several gems, and fails when
# the command fails or leaves out the site of a gem.
#
# A build of several gems starts RDoculous again for each one, which an app can
# fail to do while its build of one project passes. So CI and macos.yml run this
# file with each app's Ruby and the app, and the gate runs it with the checkout's
# exe/rdoculous (test/gate/several_gems_test.rb). It uses only Ruby and git,
# since the app's Ruby runs it without the app's gems.
require_relative "../../lib/rdoculous/long_path"
require_relative "../../lib/rdoculous/settings_file"
require_relative "gem_repository"

GEMS = %i[api cart].freeze

repository = GemRepository.of(%(gems "gems/*"\n), **GEMS.to_h { [it, ""] })
begin
  system(*ARGV, "build", chdir: repository.root, exception: true)
  missing = GEMS.reject { repository.exist?("tmp/site/#{it}/index.html") }
  abort "no site for #{missing.join(' and ')}" unless missing.empty?
ensure
  repository.delete
end
