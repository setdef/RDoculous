# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Theme
    module AlternateLinks
      PARTIAL = File.expand_path("_agent_links.rhtml", __dir__)

      def generate_index
        open_main_page
        super
      end

      def generate_class(klass, template_file) = super(with_actions(klass), template_file)

      def generate_page(file) = super(under_title(file))

      def assemble_template(body_file) = super(BodyTemplate.new(body_file))

      def alternate(out_file) = MarkdownFiles::Counterpart.beside(out_file.relative_path_from(outputdir).to_s)

      def actions(out_file) = Actions.new(file: alternate(out_file))

      private def under_title(page) = page.with_under_title(first_actions(page))

      private def first_actions(page) = actions(outputdir.join(page.path)).at("first")

      private def open_main_page = MainPageCopy.of(files).each { under_title(it.file) }
    end
  end
end
