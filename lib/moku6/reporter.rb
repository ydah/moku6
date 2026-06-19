# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Reporter
    #: (String? format) -> untyped
    def self.for(format)
      case format
      when "json" then Json
      when "markdown" then Markdown
      else Text
      end
    end

    module Text
      #: (Result result) -> void
      def self.report(result)
        result.offenses.each do |o|
          tag = (o.severity == :error) ? "ERROR" : "WARN "
          puts "#{tag}  #{o.file}  #{o.action}  #{o.message}"
        end
        e = result.errors.size
        w = result.warnings.size
        puts "\n#{e} error#{"s" if e != 1}, #{w} warning#{"s" if w != 1}"
      end
    end

    module Json
      #: (Result result) -> void
      def self.report(result)
        puts JSON.pretty_generate(
          summary: {errors: result.errors.size, warnings: result.warnings.size},
          offenses: result.offenses.map(&:to_h)
        )
      end
    end

    # Review-friendly Markdown report (e.g. for posting as a PR comment).
    module Markdown
      #: (Result result) -> void
      def self.report(result) = puts render(result)

      #: (Result result) -> String
      def self.render(result)
        errors = result.errors
        warnings = result.warnings
        out = ["# Audit catalog report", ""]
        if result.empty?
          out << "No issues detected. ✅"
          return out.join("\n") + "\n"
        end
        out << "**#{errors.size} error#{"s" if errors.size != 1}, " \
               "#{warnings.size} warning#{"s" if warnings.size != 1}** detected."
        out.concat(section("❌ Errors", errors))
        out.concat(section("⚠️ Warnings", warnings))
        out.join("\n") + "\n"
      end

      #: (String title, Array[Offense] offenses) -> Array[String]
      def self.section(title, offenses)
        return [] if offenses.empty?

        lines = ["", "## #{title}", ""]
        offenses.each do |o|
          lines << "- `#{o.action}` — #{o.message} (`#{o.file}`)"
        end
        lines
      end
    end
  end
end
