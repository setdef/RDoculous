# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Remote < Data.define(:host, :repository)
    # An address can hold a password, so the groups take only what a page can
    # show. A port can follow the host only in a URL: in host:path, the path
    # follows the colon.
    ADDRESS = %r{\A(?<scheme>(?:https?|ssh|git)://)?(?:[^/@]*@)?(?<host>[^/:@]+)(?(<scheme>)(?::\d+)?/|:/?)(?<repository>[\w.-]+(?:/[\w.-]+?)+?)(?:\.git)?/?\z}

    def self.of(git)
      # Without a name, git takes the remote that the current branch follows, or
      # else origin. It only prints the address, and fails without a remote.
      at(git.run("ls-remote", "--get-url").chomp)
    rescue Error
      nil
    end

    def self.at(address) = ADDRESS.match(address)&.then { new(host: it[:host], repository: it[:repository]) }

    def hosting(ref, prefix) = files&.then { Hosting.new(root: "https://#{host}/#{repository}/#{it}", ref:, prefix:) }

    private def files = Hosting::HOSTS[host]
  end
end
