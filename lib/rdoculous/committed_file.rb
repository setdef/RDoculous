# frozen_string_literal: true

module RDoculous
  class CommittedFile < Data.define(:setting, :head)
    NAMES = %w[style-sheet version-index].freeze

    def self.faults(document, head) = settings(document).filter_map { new(setting: it, head:).fault }

    def self.settings(document) = Setting.by_name(document).fetch_values(*NAMES) { [] }.flatten

    def fault = (Fault.at(setting, complaint) unless head.read([path]).any?)

    private def complaint = "#{setting.name} takes the path of a plain file in the commit that HEAD points to, and #{path} isn't one"

    private def path = setting.string
  end
end
