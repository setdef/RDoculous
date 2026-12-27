# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Refuses to put a file at a path that ends with +name+, as Windows does while
# another program has the file open, until a build pauses. Ruby can't undo a
# prepend, so #let_go ends its effect.
class Refusal < Module
  def self.of(name) = new(name).tap { File.singleton_class.prepend(it) }

  def initialize(name)
    super()
    @taken = true
    shape = self
    define_method(:rename) { |from, to| (shape.taken? && to.end_with?(name)) ? raise(Errno::EACCES, to) : super(from, to) }
  end

  def taken? = @taken

  def let_go = @taken = false

  def sleep(_seconds) = let_go
end
