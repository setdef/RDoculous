# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module RelativeUrl
    def self.between(page, url) = RDoc::Markup::ToHtml.gen_relative_url(page, url)

    def self.to_file(page, path) = PercentEscapes.write(between(page, path))

    def self.below(folder, path) = "#{folder}/#{PercentEscapes.write(path)}"

    def self.folder(page, file) = File.dirname(to_file(page, file))
  end
end
