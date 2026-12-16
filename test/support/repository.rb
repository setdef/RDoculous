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
    @root = long_path(File.realpath(Dir.mktmpdir("rdoculous-test-")))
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

  # path with each folder named by its long name, as git names it. Windows
  # gives TMP the short 8.3 name of a folder, such as a GitHub runner's
  # RUNNER~1, and File.realpath keeps it, while File.absolute_path names only
  # the last part of a path by its long name, so the path is rebuilt from its
  # root one folder at a time.
  private def long_path(path)
    parent = File.dirname(path)
    return path if parent == path

    File.absolute_path(File.basename(path), long_path(parent))
  end
end
