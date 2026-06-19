# frozen_string_literal: true

RSpec.describe "extension points" do
  it "runs a registered custom event rule" do
    klass = Class.new(Moku6::Rules::BaseRule) do
      def check(event)
        [offense(event, :warning, "custom event rule", rule: "custom")]
      end
    end
    Moku6::Linter.register_event_rule(klass)

    catalog = Moku6::Loader.new("spec/fixtures/catalog_valid").load
    result = Moku6::Linter.new(catalog, Moku6::Config.load({})).run
    expect(result.warnings.map(&:rule)).to include("custom")
  ensure
    Moku6::Linter.custom_event_rules.delete(klass)
  end

  it "runs a registered custom catalog rule" do
    klass = Class.new(Moku6::Rules::BaseRule) do
      def check_catalog(catalog)
        [Moku6::Offense.new(rule: "custom_catalog", severity: :warning,
          action: nil, file: nil, message: "#{catalog.events.size} events")]
      end
    end
    Moku6::Linter.register_catalog_rule(klass)

    catalog = Moku6::Loader.new("spec/fixtures/catalog_valid").load
    result = Moku6::Linter.new(catalog, Moku6::Config.load({})).run
    expect(result.warnings.map(&:rule)).to include("custom_catalog")
  ensure
    Moku6::Linter.custom_catalog_rules.delete(klass)
  end

  it "registers and builds a custom generator" do
    klass = Class.new(Moku6::Generators::BaseGenerator) do
      def render = "custom output"
    end
    Moku6::Generators.register(:custom_test, klass)

    gen = Moku6::Generators.build(:custom_test, Moku6::Catalog.new([]), Moku6::Config.load({}))
    expect(gen.render).to eq("custom output")
  ensure
    Moku6::Generators::REGISTRY.delete(:custom_test)
  end

  it "raises UsageError for an unknown generator" do
    expect {
      Moku6::Generators.build(:nope, Moku6::Catalog.new([]), Moku6::Config.load({}))
    }.to raise_error(Moku6::UsageError)
  end
end
