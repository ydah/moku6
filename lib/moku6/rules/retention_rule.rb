# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class RetentionRule < BaseRule
      #: (Event event) -> Array[Offense]
      def check(event)
        retention = event.retention
        years = retention.is_a?(Hash) ? retention["years"] : nil
        return [] if years.is_a?(Integer) && years >= 1

        [offense(event, :error,
          "retention.years must be a positive integer.",
          rule: "retention_present")]
      end
    end
  end
end
