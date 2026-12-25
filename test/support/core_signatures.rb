# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# RDoc parses RBS's signatures of Ruby's core classes in every run, which takes
# longer than the rest of a run over a few files. A call without folders loads
# only those, so the tests load them once.
module CoreSignatures
  def load_signatures(*folders) = folders.empty? ? (@core_signatures ||= super.freeze) : super
end

RDoc::RbsHelper.singleton_class.prepend(CoreSignatures)
