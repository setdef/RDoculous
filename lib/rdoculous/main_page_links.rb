# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MainPageLinks
    def gen_url(url, text) = super(from_folder(url), text)

    def handle_RDOCLINK(url) = super(image_from_folder(url) || url)

    private def image_from_folder(url) = url[FileLinks::IMAGE, 1]&.then { with_source(url, it) }

    private def with_source(url, source) = "rdoc-image:#{from_folder(source)}#{url.delete_prefix("rdoc-image:#{source}")}"

    private def from_folder(url) = main? ? PageUrl.new(text: url, path: @from_path, file: @context).from_folder : url

    private def main? = @from_path == Page::MAIN
  end
end
