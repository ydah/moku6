# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"

module Moku6
  # Backs `moku6 init`. Copies templates/init into ./ (never overwrites existing files).
  class Initializer
    TEMPLATE_DIR = File.expand_path("../../templates/init", __dir__.to_s) #: String

    # @rbs @options: Hash[Symbol, untyped]
    # @rbs @dest_root: String

    #: (?Hash[Symbol, untyped] options) -> void
    def initialize(options = {})
      @options = options
      @dest_root = Dir.pwd
    end

    #: () -> void
    def run
      entries.each do |src|
        rel = src.delete_prefix("#{TEMPLATE_DIR}/")
        dest = File.join(@dest_root, rel)
        if File.exist?(dest)
          puts "skip (exists): #{rel}"
          next
        end
        FileUtils.mkdir_p(File.dirname(dest))
        FileUtils.cp(src, dest)
        puts "create: #{rel}"
      end
    end

    private

    #: () -> Array[String]
    def entries
      Dir.glob(File.join(TEMPLATE_DIR, "**", "*"), File::FNM_DOTMATCH)
        .reject { |p| File.directory?(p) }
        .sort
    end
  end
end
