# frozen_string_literal: true

module RDoculous
  class LedNotes < Data.define(:notes, :folder, :files)
    def self.of(store, folder, files) = new(notes: store.page_notes.anchor_all(ClassPageAnchors.new(store).to_h), folder:, files:)

    def links = notes.links.map { |link| link.with(page: led(link.page)) }

    def anchors = notes.anchors.transform_keys { led(it) }

    private def led(page) = folder.join(page)
  end
end
