# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"
require "digest"

# The app's gems that a Mac compiles with `fledge vendor`, for Linux to build
# the macOS app from. macos.yml uploads them as a workflow artifact whose name
# says what they were compiled from, so that a commit which moves one of them
# never gets another commit's. docs/contributors/building-the-app.md says why.
module MacGems
  # The version in mise.toml of the Fledge that builds the macOS app.
  FLEDGE = %r{^\[\[tools\."github:setdef/Fledge"\]\]\nversion = "([^"]+)"\nos = \[[^\]]*"macos/arm64"}

  def self.of_app = artifact(Bundler.definition.specs_for([:default]), File.read("mise.toml"))

  # The artifact's name, from all that makes Fledge compile a gem again: the
  # version or commit of a gem with an extension, those of the gems it depends
  # on, and Fledge's Ruby.
  def self.artifact(specs, mise)
    fledge = mise[FLEDGE, 1] || raise(KeyError, "mise.toml has no Fledge for macOS")
    "mac-gems-#{Digest::SHA256.hexdigest([fledge, *compiled(specs)].join("\n"))[0, 16]}"
  end

  private_class_method def self.compiled(specs)
    named = specs.to_h { [it.name, it] }
    found = specs.reject { it.extensions.empty? }.flat_map { with_dependencies(it, named) }
    found.map { "#{it.name} #{it.version} #{it.source.options['revision']}" }.uniq.sort
  end

  private_class_method def self.with_dependencies(spec, named) = [spec, *spec.runtime_dependencies.flat_map { with_dependencies(named.fetch(it.name), named) }]
end
