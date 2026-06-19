# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class ActionNamingRule < BaseRule
      #: (Event event) -> Array[Offense]
      def check(event)
        pattern = Regexp.new(@config.naming_pattern.to_s)
        return [] if event.action.to_s.match?(pattern)

        [offense(event, :error,
          "action '#{event.action}' violates the naming convention " \
          "(expected: namespace.verb form, lowercase, dot-separated).")]
      end
    end
  end
end
