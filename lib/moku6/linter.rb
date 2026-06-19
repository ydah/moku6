# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  class Linter
    EVENT_RULES = [
      Rules::SchemaRule,
      Rules::ActionNamingRule,
      Rules::LabelDescriptionRule,
      Rules::PrivacyMaskingRule,
      Rules::VisibilityRule,
      Rules::RetentionRule,
      Rules::ExampleConsistencyRule,
      Rules::PiiFieldNameHeuristicRule
    ].freeze #: Array[singleton(Rules::BaseRule)]

    CATALOG_RULES = [
      Rules::UniquenessRule
    ].freeze #: Array[singleton(Rules::BaseRule)]

    # @rbs @catalog: Catalog
    # @rbs @config: Config

    class << self
      # Extension points for consumers to register custom rules (design section 13).

      #: (singleton(Rules::BaseRule) klass) -> Array[singleton(Rules::BaseRule)]
      def register_event_rule(klass) = custom_event_rules << klass

      #: (singleton(Rules::BaseRule) klass) -> Array[singleton(Rules::BaseRule)]
      def register_catalog_rule(klass) = custom_catalog_rules << klass

      #: () -> Array[singleton(Rules::BaseRule)]
      def custom_event_rules = @custom_event_rules ||= []

      #: () -> Array[singleton(Rules::BaseRule)]
      def custom_catalog_rules = @custom_catalog_rules ||= []
    end

    #: (Catalog catalog, Config config) -> void
    def initialize(catalog, config)
      @catalog = catalog
      @config = config
    end

    #: () -> Result
    def run
      offenses = []
      (CATALOG_RULES + self.class.custom_catalog_rules).each do |rule_class|
        offenses.concat(rule_class.new(@config).check_catalog(@catalog)) # steep:ignore NoMethod
      end
      @catalog.events.each do |event|
        (EVENT_RULES + self.class.custom_event_rules).each do |rule_class|
          offenses.concat(rule_class.new(@config).check(event))
        end
      end
      Result.new(offenses)
    end
  end
end
