# rbs_inline: enabled
# frozen_string_literal: true

require "yaml"

module Moku6
  class Config
    DEFAULTS = {
      "catalog_dir" => "catalog",
      "output_dir" => "generated",
      "naming" => {"pattern" => '^[a-z0-9_]+(\.[a-z0-9_]+)+$'},
      "rules" => {"strict" => false, "warn_pii_field_names" => true}
    }.freeze #: Hash[String, untyped]

    DEFAULT_CONFIG_PATH = ".moku6.yml" #: String

    #: (?Hash[Symbol, untyped] options) -> Config
    def self.load(options = {})
      path = options[:config] || DEFAULT_CONFIG_PATH
      file = File.exist?(path) ? (YAML.safe_load_file(path) || {}) : {}
      new(deep_merge(DEFAULTS, file), options)
    end

    #: (Hash[String, untyped] base, Hash[String, untyped] override) -> Hash[String, untyped]
    def self.deep_merge(base, override)
      base.merge(override) do |_key, b, o|
        (b.is_a?(Hash) && o.is_a?(Hash)) ? deep_merge(b, o) : o
      end
    end

    attr_reader :data #: Hash[String, untyped]
    attr_reader :options #: Hash[Symbol, untyped]

    #: (Hash[String, untyped] data, ?Hash[Symbol, untyped] options) -> void
    def initialize(data, options = {})
      @data = data
      @options = options
    end

    #: () -> String?
    def catalog_dir = options[:catalog] || data["catalog_dir"]

    #: () -> String?
    def output_dir = data["output_dir"]

    #: () -> String?
    def naming_pattern = data.dig("naming", "pattern")

    #: () -> bool
    def strict? = options.fetch(:strict) { !!data.dig("rules", "strict") }

    #: () -> bool
    def warn_pii_field_names? = !!data.dig("rules", "warn_pii_field_names")

    #: () -> String
    def examples_dir = data["examples_dir"] || "examples/valid"

    #: (String | Symbol name) -> String?
    def generator_out(name) = data.dig("generators", name.to_s, "out")
  end
end
