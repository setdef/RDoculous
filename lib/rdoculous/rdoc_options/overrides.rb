# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    module Overrides
      # RDoculous chooses the files and the theme of every run. RDoc finds a
      # theme's templates by the generator's name.
      OF_EVERY_RUN = {
        "exclude" => nil,
        "generator_name" => "aliki",
        "page_dir" => nil,
        "static_path" => [], #: Array[String]
      }.freeze

      # Aliki's templates have characters that few other encodings have.
      OF_ANOTHER_ENCODING = { **OF_EVERY_RUN, "encoding" => "UTF-8", "charset" => "UTF-8" }.freeze

      def self.of(options) = (options.encoding == Encoding::UTF_8) ? OF_EVERY_RUN : OF_ANOTHER_ENCODING
    end
  end
end
