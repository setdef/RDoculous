# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"

# The project's files: those git tracks, and those it would add. The checks of
# the gate read these, so that no file that git ignores can fail one, whether
# the file is there as the check starts or another check writes it meanwhile.
module ProjectFiles
  # Those that match any of +globs+, git's :(glob) pathspecs, or every one
  # without a glob.
  def self.matching(*globs) = list("--cached", "--others", paths: globs.map { ":(glob)#{it}" })

  # Writes a copy of the files into +folder+, for a tool that reads whatever a
  # folder has. It leaves out symbolic links.
  def self.copy_into(folder) = matching.reject { File.symlink?(it) }.each { copy(it, File.join(folder, it)) }

  def self.copy(file, path)
    FileUtils.mkdir_p(File.dirname(path))
    FileUtils.cp(file, path)
  end

  # git also lists a tracked file that someone has deleted.
  def self.list(*options, paths:)
    names, error, status = Open3.capture3("git", "ls-files", "-z", *options, "--exclude-standard", "--", *paths, binmode: true)
    raise "git ls-files failed: #{error.strip}" unless status.success?

    names.force_encoding(Encoding::UTF_8).split("\0").select { File.file?(it) }
  end
  private_class_method :copy, :list
end
