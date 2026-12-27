# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class NamesOnDisk
    class Folder
      def initialize(disk, path)
        @disk = disk
        @path = Pathname(path)
      end

      def in_place_of(path)
        # The disk is asked, not a rule about letters, since disks differ in the
        # names that they take for one.
        paths_by_entry[@disk.entry(path)] unless paths.include?(path)
      end

      private def paths = @paths ||= @disk.names(@path.to_s).to_set { (@path + it).to_s }

      private def paths_by_entry = @paths_by_entry ||= paths.to_h { [@disk.entry(it), it] }
    end
  end
end
