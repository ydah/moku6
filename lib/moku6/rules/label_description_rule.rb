# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class LabelDescriptionRule < BaseRule
      #: (Event event) -> Array[Offense]
      def check(event)
        offenses = []
        offenses << offense(event, :error, "label is missing.") if blank?(event.label)
        offenses << offense(event, :error, "description is missing.") if blank?(event.description)
        offenses
      end

      private

      #: (untyped value) -> bool
      def blank?(value) = value.nil? || value.to_s.strip.empty?
    end
  end
end
