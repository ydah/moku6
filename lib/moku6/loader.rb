# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  class Loader
    PERMITTED_CLASSES = [Symbol].freeze #: Array[Class]

    # @rbs @catalog_dir: String

    #: (String catalog_dir) -> void
    def initialize(catalog_dir) = @catalog_dir = catalog_dir

    #: () -> Catalog
    def load
      unless Dir.exist?(@catalog_dir)
        raise UsageError, "catalog directory not found: #{@catalog_dir}"
      end

      paths = Dir.glob(File.join(@catalog_dir, "**", "*.{yml,yaml}")).sort
      events = paths.map do |path|
        data = begin
          YAML.safe_load_file(path, permitted_classes: PERMITTED_CLASSES)
        rescue Psych::SyntaxError => e
          raise UsageError, "failed to parse YAML (#{path}): #{e.message}"
        end
        Event.new(data, source_path: path)
      end
      Catalog.new(events)
    end
  end
end
