# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class VisibilityRule < BaseRule
      #: (Event event) -> Array[Offense]
      def check(event)
        visibility = event.visibility
        unless visibility.is_a?(Hash) &&
            visibility.key?("customer_visible") && visibility.key?("internal_only")
          return [offense(event, :error,
            "customer_visible / internal_only must be set explicitly.",
            rule: "visibility_explicit")]
        end

        if visibility["customer_visible"] && visibility["internal_only"]
          return [offense(event, :warning,
            "customer_visible and internal_only are contradictory.",
            rule: "visibility_consistency")]
        end

        []
      end
    end
  end
end
