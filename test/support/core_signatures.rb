# frozen_string_literal: true

# RDoc parses RBS's signatures of Ruby's core classes in every run, which takes
# longer than the rest of a run over a few files. For a project without a sig/
# folder it loads only those, so the tests load them once.
module CoreSignatures
  def load_signatures(*folders) = folders.empty? ? (@core_signatures ||= super.freeze) : super
end

RDoc::RbsHelper.singleton_class.prepend(CoreSignatures)
