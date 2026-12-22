# frozen_string_literal: true

module RDoculous
  class FolderFiles
    def initialize(root:, output:)
      @folder = RealFolder.of(root)
      @outputs = [output].compact.select { File.exist?(it) }.map { RealFolder.of(it) }
    end

    def root = @folder.path

    def place = "the project's folder"

    def hosting = NoHosting::NONE

    def listed = @listed ||= Dir.glob("**/*", base: root).select { kept?(File.join(root, it)) }

    def among(files) = files.map { @folder.relative(it) } & listed

    def read(paths) = (listed & paths).to_h { [it, File.binread(File.join(root, it))] }

    private def kept?(file) = File.file?(file) && inside?(File.realpath(file))

    private def inside?(file) = @folder.holds?(file) && @outputs.none? { it.holds?(file) }
  end
end
