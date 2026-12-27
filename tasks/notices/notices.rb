# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"
require "digest"
require "fileutils"
require "json"
require "net/http"
require "open3"

# The notices of what the app's gems compile into their extensions: crates
# from crates.io or a git repository, whose licenses the gems' folders don't
# hold. `rake notices` writes them into LICENSE-crates.txt, and `rake sources`
# downloads the source that the file says the app holds.
# docs/contributors/building-the-app.md says why the file has this shape.
module Notices
  # `rake notices` can't write the notices: a crate has no license text, or a
  # folder of build/notices/ is for a crate that no gem compiles. Or `rake
  # sources` got a crate whose SHA-256 isn't the one its gem locks.
  class Error < StandardError; end

  # The file that `rake notices` writes, at the project's top, which the app
  # ships in its app/ folder.
  FILE = "LICENSE-crates.txt"

  # The licenses under which a crate compiled into the app must also be
  # available as source: MPL-2.0's section 3.2(a).
  SOURCE_LICENSES = %w[MPL-2.0].freeze

  # The platforms that a release ships an app for, each with the target that
  # Rust compiles its extensions for.
  TARGETS = {
    "x86_64-linux" => "x86_64-unknown-linux-gnu",
    "aarch64-linux" => "aarch64-unknown-linux-gnu",
    "x64-mingw-ucrt" => "x86_64-pc-windows-gnu",
    "aarch64-mingw-ucrt" => "aarch64-pc-windows-gnullvm",
    "arm64-darwin" => "aarch64-apple-darwin",
  }.freeze

  # A gem of the app whose extension cargo builds from the Cargo.lock that the
  # gem ships.
  RustGem = Data.define(:name, :version, :folder) do
    def self.app = Bundler.definition.specs_for([:default]).filter_map { from(it) }.sort_by(&:name)

    def self.from(spec)
      new(name: spec.name, version: spec.version.to_s, folder: spec.full_gem_path) if File.exist?(File.join(spec.full_gem_path, "Cargo.lock"))
    end

    def heading = "#{name} #{version}, whose Cargo.lock has the SHA-256 #{Digest::SHA256.hexdigest(lockfile)}"

    # The SHA-256 of each crate from crates.io that the gem locks, by its name
    # and version. Cargo writes a package's name, version, source, and
    # checksum in that order.
    def checksums = lockfile.scan(/^name = "(.+)"\nversion = "(.+)"\nsource = ".+"\nchecksum = "(\h{64})"$/).to_h { |name, version, checksum| ["#{name} #{version}", checksum] }

    # Every target's crates, since a dependency can be for one platform alone.
    def crates = TARGETS.values.flat_map { Dependencies.new(Cargo.metadata(File.join(folder, "Cargo.toml"), it)).crates }.uniq.sort_by(&:to_s)

    # Bundler checks a gem of a git source out with git, which can give
    # Cargo.lock CRLF line endings on Windows.
    private def lockfile = File.read(File.join(folder, "Cargo.lock")).gsub("\r\n", "\n")
  end

  # The names that crates' authors give the files of their licenses and notices.
  LICENSE_FILE = /\A(licen[cs]e|copying|copyright|notice|unlicense)/i

  # The names of the files that contain a license's text. A NOTICE or
  # COPYRIGHT file contains notices that go beside a license, or only a link
  # to it.
  LICENSE_TEXT = /\A(licen[cs]e|copying|unlicense)/i

  # The source that cargo gives a crate from a git repository: the
  # repository's URL, what the gem asked for there, and the commit.
  GIT_SOURCE = /\Agit\+([^?#]+)[^#]*#(\h{40})\z/

  # A crate at one version, in the folder where cargo unpacked it, with the
  # source that cargo got it from.
  Crate = Data.define(:name, :version, :license, :folder, :source) do
    def self.from(package) = new(name: package["name"], version: package["version"], license: package["license"], folder: File.dirname(package["manifest_path"]), source: package["source"])

    def to_s = "#{name} #{version}"

    # The file that crates.io serves, or the commit of the git repository.
    def url
      repository, commit = GIT_SOURCE.match(source)&.captures
      repository ? "#{repository}/tree/#{commit}" : "https://static.crates.io/crates/#{name}/#{name}-#{version}.crate"
    end

    # A file in a folder of the crate's is a notice of what the crate holds
    # there, such as the Unicode data that regex-syntax builds its tables from.
    def license_files = Dir.glob("**/*", base: folder).select { File.basename(it).match?(LICENSE_FILE) }.sort.map { File.join(folder, it) }.select { File.file?(it) }

    # Only a text at the crate's top is the crate's own license: one in a
    # folder is the license of something the crate took from elsewhere.
    def license_text? = license_files.any? { File.dirname(it) == folder && File.basename(it).match?(LICENSE_TEXT) }

    def label(file) = "#{self}: #{file.delete_prefix("#{folder}/")}"

    # Whether every choice the license gives includes one of SOURCE_LICENSES,
    # so the app holds the crate's source.
    def source? = license.split(/\s+AND\s+/).any? { SOURCE_LICENSES.include?(it.delete("()")) }
  end

  # The folder of the app that holds the sources, from the project's top.
  SOURCES = "build/sources"

  # A line of LICENSE-crates.txt that lists a source, whose file stays in
  # SOURCES, since `rake sources` writes where the line says.
  SOURCE_LINE = %r{\A  (#{SOURCES}/[\w.-]+\.crate), from (https://static\.crates\.io/\S+), SHA-256 (\h{64})\z}

  # The source of a crate that the app contains in build/sources/, as crates.io
  # serves it, with the SHA-256 that the crate's gem locks. LICENSE-crates.txt
  # lists each one on a line of its own, which `rake sources` reads back.
  Source = Data.define(:file, :url, :sha256) do
    def self.of(crate, sha256) = new(file: "#{SOURCES}/#{crate.name}-#{crate.version}.crate", url: crate.url, sha256:)

    def self.in(document) = document.lines(chomp: true).filter_map { SOURCE_LINE.match(it) }.map { new(file: it[1], url: it[2], sha256: it[3]) }

    def to_s = "  #{file}, from #{url}, SHA-256 #{sha256}"

    # Writes the crate that fetch gives for its URL under root, and nothing
    # when its SHA-256 isn't the one its gem locks.
    def write(root, fetch)
      bytes = fetch.call(url)
      actual = Digest::SHA256.hexdigest(bytes)
      raise Error, "#{url} has the SHA-256 #{actual}, not the #{sha256} that its gem's Cargo.lock has" unless actual == sha256

      path = File.join(root, file)
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, bytes)
    end
  end

  # The crates that a workspace's members depend on, from cargo metadata's
  # output for one target: what they depend on, and what that depends on,
  # except through build and dev dependencies, which only build or test them.
  # A proc-macro crate counts, since the code it writes is compiled into the
  # members. A crate of a path, such as the extension's crate or a copy the gem
  # vendors, ships in the gem's folder with its license, so only those that
  # cargo downloads are listed.
  class Dependencies
    def initialize(metadata) = @metadata = metadata

    def crates
      packages = @metadata["packages"].to_h { [it["id"], it] }
      ids.map { packages.fetch(it) }.select { it["source"] }.map { Crate.from(it) }
    end

    private def ids
      nodes = @metadata.dig("resolve", "nodes").to_h { [it["id"], it] }
      found = []
      pending = @metadata["workspace_members"].dup
      until pending.empty?
        id = pending.shift
        next if found.include?(id)

        found << id
        pending.concat(nodes.fetch(id)["deps"].select { normal?(it) }.map { it["pkg"] })
      end
      found
    end

    private def normal?(dependency) = dependency["dep_kinds"].any? { it["kind"].nil? }
  end

  # The license texts and notices of a set of crates, each text once, with
  # every crate's file that holds it. A folder of build/notices/ named for a
  # crate and its version, such as onig_sys-69.9.3, adds its files to that
  # crate's: notices of what the crate compiles in from other projects, or
  # the license its repository gives where the crate ships none.
  class Texts
    def initialize(crates, extra_folder)
      @crates = crates
      @extra_folder = extra_folder
    end

    def to_h
      check_extras
      @crates.flat_map { files_of(it) }.group_by { text_of(it.last) }.transform_values { |files| files.map(&:first) }
    end

    # Git checks LICENSE-crates.txt out with LF line endings (.gitattributes), so a
    # text with CR in it would differ from the file that `rake notices` writes.
    private def text_of(file) = "#{File.read(file).gsub(/\r\n?/, "\n").chomp}\n"

    private def files_of(crate)
      extras = Dir.glob(File.join(@extra_folder, "#{crate.name}-#{crate.version}", "*"))
      raise Error, "#{crate} has no license file. Add one from its repository to #{@extra_folder}/#{crate.name}-#{crate.version}/." unless crate.license_text? || extras.any?

      crate.license_files.map { [crate.label(it), it] } + extras.map { ["#{crate}: #{File.basename(it)}", it] }
    end

    private def check_extras
      folders = @crates.map { "#{it.name}-#{it.version}" }
      stale = Dir.children(@extra_folder).reject { folders.include?(it) } if File.directory?(@extra_folder)
      raise Error, "No gem compiles the crate at the version of #{@extra_folder}/#{stale.first}. Read what the version they compile holds, then rename the folder for it or remove it." if stale&.any?
    end
  end

  # LICENSE-crates.txt: each gem's crates, with where to get each one's source, then
  # every license text and notice.
  class Document
    INTRODUCTION = <<~TEXT
      Notices of the crates that the gems of RDoculous's app compile in

      This file is for RDoculous's app, the archive that RDoculous publishes
      for each platform with each release. The app's notices/ folder holds the
      notices of Ruby and of what Fledge, which builds the app, compiles into
      it, and each gem holds its own license files in its folder under
      lib/ruby/gems/. The gems that this file lists compile crates into their
      extensions when the app is built, and this file holds those crates'
      license texts and notices.

      Each crate is compiled unchanged from the source at the URL beside it:
      the file that crates.io serves, or a commit of a git repository.
    TEXT

    SOURCES_INTRODUCTION = <<~TEXT
      The app contains the source of each crate under the Mozilla Public
      License 2.0 (MPL-2.0), the file that crates.io serves, at the path
      below in the app's app/ folder. Each file has the SHA-256 beside it.
    TEXT

    def initialize(crates_of_gems, texts, sources)
      @crates_of_gems = crates_of_gems
      @texts = texts
      @sources = sources
    end

    def to_s = [INTRODUCTION, *sources_section, *@crates_of_gems.map { |rust_gem, crates| listing(rust_gem, crates) }, "License texts and notices\n", *@texts.to_h.map { texts_section(*it) }].join("\n")

    private def sources_section = @sources.empty? ? [] : [[SOURCES_INTRODUCTION, *@sources.map(&:to_s)].join("\n") << "\n"]

    private def listing(rust_gem, crates) = [rust_gem.heading, *crates.map { "  #{it} (#{it.license}): #{it.url}" }].join("\n") << "\n"

    private def texts_section(text, files) = [*files.map { "---- #{it}" }, "", text].join("\n")
  end

  # LICENSE-crates.txt as the app's gems and build/notices/ give it.
  def self.document(extra_folder)
    crates_of_gems = RustGem.app.to_h { [it, it.crates] }
    sources = crates_of_gems.flat_map { |rust_gem, crates| crates.select(&:source?).map { Source.of(it, rust_gem.checksums.fetch(it.to_s)) } }
    Document.new(crates_of_gems, Texts.new(crates_of_gems.values.flatten.uniq, extra_folder), sources.uniq.sort_by(&:file)).to_s
  end

  # Gets a crate from crates.io for `rake sources`.
  module Download
    # Seconds to wait on crates.io to connect, and then for each read.
    TIMEOUT = 30

    def self.call(url)
      warn "rake sources: downloads #{url}"
      uri = URI(url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: TIMEOUT, read_timeout: TIMEOUT) { it.get(uri.request_uri) }
      raise Error, "#{url} answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      response.body
    end
  end

  # The cargo that mise.toml pins, which reads a gem's workspace as the gem's
  # build does.
  module Cargo
    # Seconds cargo waits on crates.io for each request before it gives up.
    TIMEOUT = "30"

    def self.metadata(manifest, target)
      warn "rake notices: cargo reads #{manifest} for #{target}, and downloads from crates.io each crate it hasn't unpacked"
      command = ["cargo", "metadata", "--format-version", "1", "--locked", "--manifest-path", manifest, "--filter-platform", target]
      output, status = Open3.capture2({ "CARGO_HTTP_TIMEOUT" => TIMEOUT }, *command)
      raise Error, "cargo metadata failed for #{manifest}" unless status.success?

      JSON.parse(output)
    end
  end
end
