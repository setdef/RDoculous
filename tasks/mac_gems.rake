# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

desc "Print the name of macos.yml's artifact that has the app's gems, compiled for macOS"
task :mac_gems do
  require_relative "mac_gems/mac_gems"
  puts MacGems.of_app
end
