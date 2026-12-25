# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Theme
    module AlternateLinks
      PARTIAL = File.expand_path("_agent_links.rhtml", __dir__)

      def generate
        super
        links.settle
      end

      def generate_index = links.write(Page::MAIN) { open_main_page.then { super() } }

      def generate_class(klass, template_file) = links.write(klass.path) { super(with_actions(klass), template_file) }

      def generate_page(file) = links.write(file.path) { super(under_title(file)) }

      def assemble_template(body_file) = super(BodyTemplate.new(body_file))

      def alternate(out_file) = links.of(out_file.relative_path_from(outputdir).to_s)

      def actions(out_file) = Actions.on(alternate(out_file))

      private def under_title(page) = page.with_under_title(first_actions(page))

      private def first_actions(page) = Actions.on(links.of(page.path)).at("first")

      private def open_main_page = MainPageCopy.of(files).each { under_title(it.file) }

      private def links = @links ||= alternates
    end
  end
end
