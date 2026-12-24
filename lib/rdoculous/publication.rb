# frozen_string_literal: true

module RDoculous
  class Publication < Data.define(:version, :err, :look)
    def publish(store, folder)
      added = additions(store)
      report(added)
      Copy.new(folder.to_s).write(added.files)
      notes(store)
    end

    private def additions(store) = Additions.new(run: look.pages(store), version:, look:)

    private def notes(store) = LedNotes.of(store, version.folder)

    private def report(added) = added.left_out.each { err.puts "rdoculous: #{version.label}: #{it}" }
  end
end
