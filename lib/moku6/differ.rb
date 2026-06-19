# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  # Detects breaking changes between two catalogs (design sections 13 / 16).
  # Breaking changes (error): action removed, required field added, field type changed.
  class Differ
    # @rbs @old: Catalog
    # @rbs @new: Catalog

    #: (Catalog old_catalog, Catalog new_catalog) -> void
    def initialize(old_catalog, new_catalog)
      @old = old_catalog
      @new = new_catalog
    end

    #: () -> Result
    def run
      offenses = removed_actions
      @new.events.each do |new_event|
        old_event = @old.find(new_event.action)
        next unless old_event

        offenses.concat(field_changes(old_event, new_event))
      end
      Result.new(offenses)
    end

    private

    #: () -> Array[Offense]
    def removed_actions
      new_actions = @new.actions
      @old.events.reject { |e| new_actions.include?(e.action) }.map do |e|
        breaking(e, "action '#{e.action}' was removed (breaking change).", "diff_action_removed")
      end
    end

    #: (Event old_event, Event new_event) -> Array[Offense]
    def field_changes(old_event, new_event)
      old_fields = old_event.fields
      offenses = []
      new_event.fields.each do |name, nf|
        of = old_fields[name]
        if of.nil?
          if nf["required"]
            offenses << breaking(new_event,
              "required field '#{name}' was added (breaking change).",
              "diff_required_field_added")
          end
          next
        end

        if !of["required"] && nf["required"]
          offenses << breaking(new_event,
            "field '#{name}' became required (breaking change).",
            "diff_required_field_added")
        end
        if of["type"] != nf["type"]
          offenses << breaking(new_event,
            "field '#{name}' type changed from #{of["type"]} to #{nf["type"]} (breaking change).",
            "diff_field_type_changed")
        end
      end
      offenses
    end

    #: (Event event, String message, String rule) -> Offense
    def breaking(event, message, rule)
      Offense.new(rule: rule, severity: :error, action: event.action,
        file: event.source_path, message: message)
    end
  end
end
