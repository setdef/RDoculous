# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"
require_relative "repository"
require_relative "../../tasks/git_local_variables"

# A repository with some of the project's tools, to run the gate's checks in.
class GateRepository < Repository
  PROJECT = File.expand_path("../..", __dir__)

  # Copies these files and folders of the project.
  def copy(*paths)
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      FileUtils.cp_r(File.join(PROJECT, path), File.join(root, path))
    end
    self
  end

  # Under a commit hook, git's variables name the project's repository.
  def rake(*tasks, **environment) = Open3.capture2e(GitLocalVariables.unset.merge(ENV_FOR_GIT, environment.transform_keys(&:to_s)), Gem.ruby, "-S", "rake", *tasks, chdir: root)
end
