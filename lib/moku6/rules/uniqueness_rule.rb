# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Rules
    class UniquenessRule < BaseRule
      # catalog-level rule
      #: (Catalog catalog) -> Array[Offense]
      def check_catalog(catalog)
        dupes = catalog.actions.compact.tally.select { |_, n| n > 1 }.keys
        dupes.map do |action|
          files = catalog.events.select { |e| e.action == action }.map(&:source_path)
          Offense.new(
            rule: "uniqueness", severity: :error, action: action,
            file: files.join(", "),
            message: "action '#{action}' is duplicated."
          )
        end
      end
    end
  end
end
