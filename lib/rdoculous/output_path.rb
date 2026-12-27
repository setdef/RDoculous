# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OutputPath < Data.define(:path)
    def self.at(path) = new(path: Pathname(path))

    def beneath(name) = with(path: path + name)

    def take(source)
      source.directory? ? path.mkpath : replace_with(source)
    rescue SystemCallError => reason
      refuse(reason)
    end

    private def replace_with(file)
      file.rename(path)
    rescue Errno::EACCES
      OldFile.new(path:).rewrite(file)
    end

    private def refuse(reason)
      # The system's message can also have a path in the hidden folder, which the
      # build deletes.
      raise Error, "#{path}: couldn't put the site in place: #{SystemCallError.new(nil, reason.errno).message}"
    end
  end
end
