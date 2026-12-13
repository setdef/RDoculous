# frozen_string_literal: true

module RDoculous
  class LedNotes < Data.define(:notes, :folder)
    def self.of(store, folder) = new(notes: store.page_notes.anchor_all(ClassPageAnchors.new(store).to_h), folder:)

    def links = notes.links.map { |link| link.with(page: led(link.page)) }

    def anchors = notes.anchors.transform_keys { led(it) }

    private def led(page) = Pathname(folder).join(page).to_s
  end
end
