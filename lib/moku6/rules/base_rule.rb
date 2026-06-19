# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class BaseRule
      # @rbs @config: Config

      #: (Config config) -> void
      def initialize(config) = @config = config

      #: (Event event) -> Array[Offense]
      def check(_event) = raise NotImplementedError

      private

      #: (Event event, Symbol severity, String message, ?rule: String) -> Offense
      def offense(event, severity, message, rule: rule_id)
        Offense.new(
          rule: rule,
          severity: severity,
          action: event.action,
          file: event.source_path,
          message: message
        )
      end

      #: () -> String
      def rule_id
        self.class.name.split("::").last
          .gsub(/Rule\z/, "")
          .gsub(/([a-z])([A-Z])/, '\1_\2')
          .downcase
      end
    end
  end
end
