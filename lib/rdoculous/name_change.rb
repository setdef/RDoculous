# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NameChange < Data.define(:folder, :old, :new)
    def make(patience)
      # Windows gives this error while another program is using a folder.
      patience.outlast(Errno::EACCES) { rename }
      true
    rescue SystemCallError, Patience::Spent
      # The old name stays, as with rdoc.
      false
    end

    def to_s = "#{at(old)}, which is #{File.basename(new)} in the links"

    private def rename = File.rename(at(old), at(new))

    private def at(path) = File.join(folder, path)
  end
end
