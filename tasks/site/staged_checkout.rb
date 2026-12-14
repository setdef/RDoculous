# frozen_string_literal: true

require "open3"

# A clone of a repository whose HEAD is the commit that git would make from
# the repository's index: the files about to be committed, without unstaged
# changes or untracked files. `rake site` builds RDoculous's site in one, since
# a build reads trunk's files from HEAD.
#
# Inside a commit hook, GIT_INDEX_FILE is the path of the index that git is
# about to commit, which `git commit --all` and a commit of named paths keep
# apart from the repository's index, and in a linked worktree GIT_DIR is the
# path of the worktree's git folder. StagedCheckout reads the index with
# those variables, and runs every command in the clone without them, since a
# git command that inherited them would read and write the repository's index
# instead of the clone's.
class StagedCheckout
  # git needs a name and an email to make a commit, and a build machine's git
  # has neither.
  IDENTITY = ["-c", "user.name=rake site", "-c", "user.email=site@rdoculous.invalid"].freeze

  attr_reader :folder

  def initialize(repository, folder)
    @repository = repository
    @folder = folder
  end

  # The variables of a command run in the checkout: those of git's variables
  # local to a repository (`git rev-parse --local-env-vars`) that this process
  # has, unset.
  def environment = @environment ||= git({}, "rev-parse", "--local-env-vars").split.filter_map { [it, nil] if ENV.key?(it) }.to_h

  def write
    git(environment, "clone", "--quiet", "--shared", "--no-checkout", "--no-tags", "--single-branch", @repository, folder)
    in_checkout("update-index", "-z", "--index-info", input: staged_entries)
    commit = in_checkout("commit-tree", "--no-gpg-sign", "-p", "HEAD", "-m", "Files staged for the next commit", in_checkout("write-tree").chomp)
    in_checkout("reset", "--quiet", "--hard", commit.chomp)
  end

  # `git add --intent-to-add` puts an entry in the index that `git commit`
  # leaves out and `ls-files --stage` lists as an empty file. With
  # --ita-invisible-in-index, `diff-files` lists each such entry as a file
  # added in the work tree.
  private def staged_entries
    intended = in_repository("diff-files", "--name-only", "-z", "--diff-filter=A", "--ita-invisible-in-index").split("\0")
    in_repository("ls-files", "--stage", "-z").split("\0").reject { intended.include?(it.split("\t", 2).last) }.map { "#{it}\0" }.join
  end

  private def in_repository(*) = git({}, "-C", @repository, *)

  private def in_checkout(*, input: "") = git(environment, "-C", folder, *IDENTITY, *, input:)

  private def git(environment, *arguments, input: "")
    output, error, status = Open3.capture3(environment, "git", *arguments, stdin_data: input, binmode: true)
    raise "git #{arguments.join(' ')} failed: #{error.strip}" unless status.success?

    output
  end
end
