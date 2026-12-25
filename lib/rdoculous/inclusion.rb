# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Inclusion < Data.define(:preprocess, :encoding)
    def self.of(file, options, encoding) = new(preprocess: RDoc::Markup::PreProcess.new(file.absolute_name, options.rdoc_include), encoding:)

    def to_proc = -> (name, indent) { preprocess.include_file(name, indent, encoding) }
  end
end
