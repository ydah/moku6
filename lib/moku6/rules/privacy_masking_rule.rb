# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class PrivacyMaskingRule < BaseRule
      #: (Event event) -> Array[Offense]
      def check(event)
        privacy = event.privacy
        return [] unless privacy && privacy["contains_personal_data"]

        masked = privacy["masked_fields"]
        return [] if masked.is_a?(Array) && masked.any?

        [offense(event, :error,
          "contains personal data (contains_personal_data: true) but masked_fields is not set. " \
          "List the fields to mask under privacy.masked_fields.")]
      end
    end
  end
end
