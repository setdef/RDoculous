# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "repository"

# A repository with several gems.
class GemRepository < Repository
  SETTINGS = RDoculous::SettingsFile::PATH

  def self.of(settings, **gems) = new.write(SETTINGS => settings).tap { |repository| gems.each { |name, text| repository.gem("gems/#{name}", text) } }.commit

  def gem(folder, settings, readme: "# #{File.basename(folder)}\n")
    name = File.basename(folder)
    write("#{folder}/#{SETTINGS}" => settings, "#{folder}/README.md" => readme, "#{folder}/lib/#{name}.rb" => "# The #{name}.\nclass #{name.capitalize}\nend\n")
  end

  # Runs the command in +folder+ of the repository.
  def rdoculous(*arguments, folder: ".", err: StringIO.new)
    out = StringIO.new
    status = RDoculous::CommandLine.new(out:, err:, folder: File.expand_path(folder, root)).run(arguments)
    [status, out.string, err.string.gsub(root, "ROOT").lines(chomp: true).map { it.delete_prefix("rdoculous: ") }]
  end

  def files(folder) = Dir.glob("**/*", File::FNM_DOTMATCH, base: File.join(root, folder)).select { File.file?(File.join(root, folder, it)) }.sort

  def read(path) = File.read(File.join(root, path), encoding: Encoding::UTF_8)

  def exist?(path) = File.exist?(File.join(root, path))
end
