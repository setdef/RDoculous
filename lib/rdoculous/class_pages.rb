# frozen_string_literal: true

module RDoculous
  class ClassPages < Data.define(:store)
    def self.key(name) = name.gsub("::", "/").delete("_").downcase

    def documenting(path) = by_key.values_at(*keys(path)).compact.first

    private def keys(path) = SourceFile.new(path).names.map { ClassPages.key(it) }

    private def by_key = displayed.to_h { [ClassPages.key(it.full_name), it] }

    private def displayed = store.all_classes_and_modules.select(&:display?)
  end
end
