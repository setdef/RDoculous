# frozen_string_literal: true

module RDoculous
  module RootClash
    # Each value of versions and of root, in that order, that leaves the
    # root setting nothing to mean, with the fault's message.
    MESSAGES = {
      %w[latest trunk] => "root trunk puts trunk's docs at the site's root, and versions latest leaves trunk out of the site; write root latest to put the latest release's docs there",
      %w[trunk latest] => "root latest puts the latest release's docs at the site's root, and versions trunk leaves every release out of the site; write root trunk to put trunk's docs there",
    }.freeze

    def self.faults(document) = Setting.by_name(document).then { |named| named.fetch("root", []).filter_map { fault(it, named.fetch("versions", []).first) } }

    def self.fault(root, versions) = MESSAGES[[versions&.string, root.string]]&.then { Fault.at(root, it) }
  end
end
