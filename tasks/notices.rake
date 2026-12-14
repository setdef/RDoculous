# frozen_string_literal: true

# LICENSE-crates.txt changes only when a gem that compiles crates moves, so this task
# runs then, by hand, and a test of the gate fails until it has.
desc "Write LICENSE-crates.txt, the licenses of the crates that the app's gems compile in"
task :notices do
  require_relative "notices/notices"
  File.write("LICENSE-crates.txt", Notices.document("build/notices"))
end
