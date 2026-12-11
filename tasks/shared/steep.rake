# frozen_string_literal: true

namespace :steep do
  desc "Run Steep type checker"
  task :check do
    sh "bundle", "exec", "steep", "check"
  end
end

desc "Run Steep type checker"
task steep: %w[steep:check]
