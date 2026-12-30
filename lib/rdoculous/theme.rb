# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

# Ruby warns of a circular require when RDoc::Generator::Aliki is named before
# this file has loaded.
require "rdoc/rdoc"

module RDoculous
  class Theme < RDoc::Generator::Aliki
    prepend AlternateLinks

    FOLDER = File.expand_path("theme", __dir__)

    STYLESHEET = "#{FOLDER}/rdoculous.css"

    SCRIPT = "#{FOLDER}/rdoculous.js"

    FRONT_SCHEME_SCRIPT = "#{FOLDER}/front-scheme.js"

    def self.style_sheets = [STYLESHEET]

    def self.version_files = [SCRIPT, FRONT_SCHEME_SCRIPT, *Notices::ALL]

    def self.head_links(docs, _shared) = HeadLinks.of_aliki(docs)

    def self.partials = Partials::ALIKI

    def self.beside_versions = []

    def initialize(store, options, look, part)
      super(store, options)
      @partials = self.class.partials
      @branding = Branding.new(options:, look:)
      @navigation = Navigation.new(look.pages(store), part.version)
    end

    def write_style_sheet
      super
      write_rdoculous_files
    end

    def render(file_name) = @partials.rendering(file_name).map { |partial| @branding.titled { super(partial) } }.join

    def switcher = look.switcher

    def site_root(prefix) = look.folder.root_from(prefix)

    def libraries(prefix) = look.location.shared_from(prefix).join(Libraries::NAME)

    def contents(prefix, current) = @navigation.contents(prefix, current)

    def excerpt(comment) = GitHubMarkdown::Comment.description(comment) { super }

    def generate_file_files
      super
      added_pages.each { generate_page(it) }
    end

    private def with_actions(klass) = ClassWithActions.new(klass, first_actions(klass))

    private def look = @branding.look

    private def write_rdoculous_files = FileUtils.cp(self.class.version_files, ".", noop: dry_run)

    private def added_pages = @navigation.run.added.map { AddressedPage.of(it, look) }
  end
end
