# frozen_string_literal: true

module RDoculous
  module LeftOutFiles
    def left_out_files = @left_out_files ||= {}

    def leave_out(path, error)
      remove_file(path)
      left_out_files[path] = error.message[/\A(?:a\.rbs:)?(.*)/, 1].to_s
    end
  end
end

RDoc::Store.prepend(RDoculous::LeftOutFiles)
