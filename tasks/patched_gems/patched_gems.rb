# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "fileutils"
require "open3"
require "rubygems/package"
require "stringio"
require "tmpdir"
require_relative "../git_local_variables"

# Makes the gems that RDoculous changes, each from its release and the patches
# in build/patches/. It runs with Ruby alone, since bin/setup runs it before
# there is a bundle, and puts the gems in vendor/cache/, or in the folder given as
# its argument. Bundler and Fledge look in vendor/cache/ for the gems
# that Gemfile.lock lists. docs/contributors/building-the-app.md says why
# RDoculous changes them, and how to change a patch.
module PatchedGems
  # A gem didn't come out as Gemfile.lock has it, or can't be made.
  class Error < StandardError; end

  ROOT = File.expand_path("../..", __dir__)
  PATCHES = File.join(ROOT, "build/patches")
  PAGE = "docs/contributors/building-the-app.md, \"RDoculous's changes to commonmarker and selma\""

  # What a gem needs of magnus to compile it, and magnus's license.
  MAGNUS_FILES = %w[Cargo.toml LICENSE build.rs src].freeze

  # A gem file that has the same bytes on every system, since Gemfile.lock has
  # one SHA-256 for it. zlib writes the system that it runs on into byte 9 of
  # each gzip file, where 255 stands for an unknown one.
  class Package < Gem::Package
    def gzip_to(io, &)
      buffer = StringIO.new("".b)
      super(buffer, &)
      buffer.string.setbyte(9, 255)
      io.write(buffer.string)
    end
  end

  # A changed gem. The name of its patch gives its version: the release's, and a
  # number that counts RDoculous's changes to it.
  Change = Data.define(:patch) do
    def self.of(name)
      patches = Dir.glob(File.join(PATCHES, "#{name}-*.patch"))
      raise Error, "build/patches/ has #{patches.size} patches for #{name}, not one" unless patches.one?

      new(patch: patches.first)
    end

    def full_name = File.basename(patch, ".patch")

    def version = full_name[/[^-]+\z/]

    # The SHA-256 that Gemfile.lock has for the gem, if it lists it.
    def locked = File.read(File.join(ROOT, "Gemfile.lock"))[/^  #{Regexp.escape(full_name.delete_suffix("-#{version}"))} \(#{Regexp.escape(version)}\) sha256=(\h{64})$/, 1]

    # Makes the gem in +folder+ from the folder of its release and magnus's,
    # unless the folder has it.
    def make(release, magnus, folder)
      file = File.join(folder, "#{full_name}.gem")
      return if File.exist?(file) && sha256(file) == locked

      write(Gem::Package.new(File.join(release, Dir.children(release).first)), magnus, file)
      check(sha256(file))
    end

    private def sha256(file) = Digest::SHA256.file(file).hexdigest

    private def check(actual)
      puts "#{full_name}.gem has the SHA-256 #{actual}"
      raise Error, "Gemfile.lock has another SHA-256 for #{full_name}. #{PAGE} says what to do after a change of a patch, and after a move of Ruby." if locked && locked != actual
    end

    private def write(release, magnus, file)
      raise Error, "#{File.basename(patch)} isn't for #{release.spec.full_name}, which mise.toml has" unless full_name.start_with?("#{release.spec.full_name}.")

      Dir.mktmpdir("rdoculous-patched-gem-") do |work|
        release.extract_files(work)
        add(magnus, File.join(work, "vendor/magnus"))
        PatchedGems.apply(patch, work)
        pack(release.spec, work, file)
      end
    end

    private def add(magnus, folder)
      FileUtils.mkdir_p(folder)
      FileUtils.cp_r(MAGNUS_FILES.map { File.join(magnus, it) }, folder)
      PatchedGems.apply(Change.of("magnus").patch, folder)
    end

    # The gem's date is its release's, and its files get one mode, whatever this
    # computer's umask is.
    private def pack(release, work, file)
      FileUtils.mkdir_p(File.dirname(file))
      spec = release.dup.tap { it.version = version }
      ENV["SOURCE_DATE_EPOCH"] = release.date.to_i.to_s
      Dir.chdir(work) do
        spec.files |= Dir.glob("vendor/**/*").select { File.file?(it) }.sort
        FileUtils.chmod(0o644, spec.files)
        Package.build(spec, true, false, file)
      end
    end
  end

  # Applies a patch to a folder. git would convert line endings as this
  # computer's settings say, and in a repository it would pass over a folder
  # that the patch doesn't name.
  def self.apply(patch, folder)
    environment = { **GitLocalVariables.unset, "GIT_CEILING_DIRECTORIES" => File.dirname(File.realpath(folder)) }
    output, status = Open3.capture2e(environment, "git", "-c", "core.autocrlf=false", "apply", "--whitespace=nowarn", patch, chdir: folder)
    raise Error, "#{File.basename(patch)} doesn't apply: #{output}" unless status.success?
  end

  # mise sets each variable, as mise.toml says, to the folder of a release.
  def self.make(folder)
    magnus = ENV.fetch("RDOCULOUS_MAGNUS")
    { "commonmarker" => "RDOCULOUS_COMMONMARKER", "selma" => "RDOCULOUS_SELMA" }.each { |name, variable| Change.of(name).make(ENV.fetch(variable), magnus, File.expand_path(folder)) }
  end
end

if $PROGRAM_NAME == __FILE__
  Gem::DefaultUserInteraction.ui = Gem::SilentUI.new
  begin
    PatchedGems.make(ARGV.fetch(0, File.join(PatchedGems::ROOT, "vendor/cache")))
  rescue PatchedGems::Error => error
    abort error.message
  end
end
