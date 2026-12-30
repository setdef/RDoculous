# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require_relative "../test_helper"
require_relative "../support/repository"
require_relative "../../tasks/git_local_variables"

# A check of the gate doesn't fail for a file that git ignores and another
# check writes while it runs.
class IgnoredFilesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  HEADER = "# SPDX-FileCopyrightText: 2026 setdef\n# SPDX-License-Identifier: AGPL-3.0-or-later\n"

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_reuse_lint_passes_when_an_ignored_file_appears_while_it_runs
    copy "tasks/quality.rake", "tasks/project_files.rb", "tasks/git_local_variables.rb", "LICENSES/AGPL-3.0-or-later.txt"
    write "Rakefile" => "#{HEADER}import \"tasks/quality.rake\"\n", ".gitignore" => "#{HEADER}tmp/\n"
    @repository.commit
    appearing = File.join(@repository.root, "tmp/report.html")

    output, status = rake("reuse:lint", "PYTHONPATH" => File.join(ROOT, "test/support/appearing_file"), "PYTHONDONTWRITEBYTECODE" => "1", "APPEARING_FILE" => appearing)

    assert_path_exists appearing
    assert_predicate status, :success?, output
  end

  private def write(files) = @repository.write(files)

  private def copy(*paths)
    paths.map { File.join(ROOT, it) }.select { File.exist?(it) }.each do |source|
      target = File.join(@repository.root, source.delete_prefix("#{ROOT}/"))
      FileUtils.mkdir_p(File.dirname(target))
      FileUtils.cp_r(source, target)
    end
  end

  # Under a commit hook, git's variables name this repository.
  private def rake(*tasks, **environment) = Open3.capture2e(GitLocalVariables.unset.merge(Repository::ENV_FOR_GIT, environment.transform_keys(&:to_s)), Gem.ruby, "-S", "rake", *tasks, chdir: @repository.root)
end
