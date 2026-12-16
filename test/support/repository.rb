# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"

# A git repository in a temporary folder, for a test to build docs from. It
# commits as a made-up author, and reads no git settings but its own, so a
# setting of the computer's, such as a signing key or a hook, changes
# nothing.
class Repository
  ENV_FOR_GIT = { "GIT_CONFIG_GLOBAL" => File::NULL, "GIT_CONFIG_NOSYSTEM" => "1" }.freeze

  IDENTITY = %w[-c user.name=Fixture -c user.email=fixture@example.com -c commit.gpgsign=false -c tag.gpgsign=false].freeze

  attr_reader :root

  def initialize
    @root = RDoculous::LongPath.of(File.realpath(Dir.mktmpdir("rdoculous-test-")))
    git("init", "--quiet", "--initial-branch=trunk")
  end

  def write(files)
    files.each do |path, text|
      file = File.join(root, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, text)
    end
    self
  end

  def commit(tag: nil)
    git("add", "--all")
    git("commit", "--quiet", "--allow-empty", "--no-verify", "--message", "Change")
    git("tag", tag) if tag
    self
  end

  def git(*arguments, input: "")
    output, status = Open3.capture2e(ENV_FOR_GIT, "git", *IDENTITY, *arguments, chdir: root, stdin_data: input, binmode: true)
    raise "git #{arguments.join(' ')} failed: #{output}" unless status.success?

    output
  end

  def delete = FileUtils.rm_rf(root)
end
