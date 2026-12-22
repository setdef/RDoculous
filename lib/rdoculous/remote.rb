# frozen_string_literal: true

module RDoculous
  class Remote < Data.define(:host, :repository)
    REPOSITORY = %r{(?<repository>[\w.-]+(?:/[\w.-]+?)+?)(?:\.git)?/?\z}

    # An address can hold a password, so the groups take only what a page can
    # show.
    FORMS = [
      %r{\A(?:https?|ssh|git)://(?:[^/@]*@)?(?<host>[^/:@]+)(?::\d+)?/#{REPOSITORY}},
      %r{\A(?:[^/:@]+@)?(?<host>[^/:@]+):/?#{REPOSITORY}},
    ].freeze

    def self.of(git)
      # Without a name, git takes the remote that the current branch follows, or
      # else origin. It only prints the address, and fails without a remote.
      at(git.run("ls-remote", "--get-url").chomp)
    rescue Error
      new
    end

    def self.at(address) = new(**parts(address).first.to_h)

    def self.parts(address) = FORMS.filter_map { it.match(address)&.named_captures(symbolize_names: true) }

    private_class_method :parts

    def initialize(host: nil, repository: nil) = super

    def hosting(ref) = folder&.then { Hosting.new(root: "https://#{host}/#{repository}/#{it}", ref:) } || NoHosting::NONE

    private def folder = Hosting::HOSTS[host]
  end
end
