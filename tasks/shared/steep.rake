# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

namespace :steep do
  desc "Run Steep type checker"
  task :check do
    sh "bundle", "exec", "steep", "check"
  end
end

desc "Run Steep type checker"
task steep: %w[steep:check]
