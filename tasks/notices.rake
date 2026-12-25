# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# LICENSE-crates.txt changes only when a gem that compiles crates moves, so
# this task runs then, by hand, and a test of the gate fails until it has.
desc "Write LICENSE-crates.txt, the licenses of the crates that the app's gems compile in"
task :notices do
  require_relative "notices/notices"
  File.write(Notices::FILE, Notices.document("build/notices"))
end

# The app contains the source of each crate that LICENSE-crates.txt lists under
# MPL-2.0, so this task runs before each build of the app, and fledge build
# fails without the folder it writes.
desc "Download into build/sources/ the source of each crate that LICENSE-crates.txt says the app contains"
task :sources do
  require_relative "notices/notices"
  Notices::Source.in(File.read(Notices::FILE)).each { it.write(".", Notices::Download) }
end
