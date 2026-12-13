# frozen_string_literal: true

module RDoculous
  class Publication < Data.define(:version, :err)
    def publish(store, site)
      report(store)
      copy(store, site)
      notes(store)
    end

    private def notes(store) = LedNotes.of(store, version.folder)

    private def copy(store, site) = folder(site).write(linked(store))

    private def folder(site) = Copy.new(File.join(site, version.folder))

    private def linked(store) = version.copies(store.linked_files.to_a)

    private def report(store) = store.left_out_files.each { |file, reason| err.puts "rdoculous: #{version.label}: leaving out #{file}, which RDoc can't parse: #{reason}" }
  end
end
