# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    # Warns when a field name looks like PII (email/phone/ssn, ...) but is not
    # covered by privacy.masked_fields (design section 10.1, v0.2).
    class PiiFieldNameHeuristicRule < BaseRule
      PII_PATTERN = /
        email | phone | tel | mobile | fax |
        ssn | mynumber | my_number | passport | license |
        credit_?card | card_?number | cvv |
        address | postal | zip |
        birth | dob | password | secret
      /xi #: Regexp

      #: (Event event) -> Array[Offense]
      def check(event)
        return [] unless @config.warn_pii_field_names?

        masked = masked_field_tokens(event)
        event.fields.filter_map do |name, _f|
          next unless name.to_s.match?(PII_PATTERN)
          next if masked.include?(name.to_s)

          offense(event, :warning,
            "field '#{name}' looks like personal data but is not listed in privacy.masked_fields.",
            rule: "pii_field_name_heuristic")
        end
      end

      private

      # Tokens that count a field as masked: the full masked path and each of its
      # dot-separated segments (e.g. "before.email" covers "email").
      #: (Event event) -> Array[String]
      def masked_field_tokens(event)
        list = (event.privacy.is_a?(Hash) ? event.privacy["masked_fields"] : nil) #: Array[untyped]?
        return [] unless list.is_a?(Array)

        list.flat_map { |path| [path.to_s] + path.to_s.split(".") }
      end
    end
  end
end
