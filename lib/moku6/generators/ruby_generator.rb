# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Generators
    # Emits Ruby constants for every action (design section 12.4).
    class RubyGenerator < BaseGenerator
      #: () -> String
      def render
        consts = @catalog.sorted.map { |e| [const_name(e), e.action] }
        out = ["# frozen_string_literal: true", "# #{AUTOGEN_NOTE}", "module AuditEvents"]
        consts.each { |name, action| out << "  #{name} = #{action.inspect}" }
        out << ""
        out << "  ALL = [#{consts.map(&:first).join(", ")}].freeze"
        out << "end"
        out << ""
        out.join("\n")
      end

      private

      def const_name(e)
        e.action.split(/[._]/).join("_").upcase
      end
    end
  end
end
