# frozen_string_literal: true

# The parts of a version that one run of RDoc renders, for a test that places
# a run at one.
module Parts
  def self.viewer(class_pages: nil) = RDoculous::ExampleViewer.of("v1.0", {}, class_pages)
end
