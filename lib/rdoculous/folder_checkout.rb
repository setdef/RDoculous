# frozen_string_literal: true

module RDoculous
  class FolderCheckout
    attr_reader :head

    def initialize(root:, output:, reason:)
      @head = FolderFiles.new(root:, output:)
      @reason = reason
      @chosen = RDocFiles.new(head.root)
    end

    def root = head.root

    def announce(err) = err.puts("rdoculous: reading the files in #{root}, since #{@reason}")

    def releases(_sources, _latest_folder, _selection) = NoReleases::NONE

    def documented = @documented ||= head.among(@chosen.to_a).to_set
  end
end
