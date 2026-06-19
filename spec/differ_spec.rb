# frozen_string_literal: true

RSpec.describe Moku6::Differ do
  def event(action, fields = {})
    Moku6::Event.new({"action" => action, "fields" => fields}, source_path: "#{action}.yaml")
  end

  def catalog(*events)
    Moku6::Catalog.new(events)
  end

  it "flags a removed action as breaking" do
    old = catalog(event("a.b"), event("c.d"))
    new = catalog(event("a.b"))
    result = described_class.new(old, new).run
    expect(result.errors.map(&:rule)).to eq(["diff_action_removed"])
  end

  it "flags an added required field as breaking" do
    old = catalog(event("a.b"))
    new = catalog(event("a.b", {"x" => {"type" => "string", "required" => true}}))
    result = described_class.new(old, new).run
    expect(result.errors.map(&:rule)).to eq(["diff_required_field_added"])
  end

  it "does not flag an added optional field" do
    old = catalog(event("a.b"))
    new = catalog(event("a.b", {"x" => {"type" => "string", "required" => false}}))
    result = described_class.new(old, new).run
    expect(result.errors).to be_empty
  end

  it "flags a field type change as breaking" do
    old = catalog(event("a.b", {"x" => {"type" => "string", "required" => true}}))
    new = catalog(event("a.b", {"x" => {"type" => "integer", "required" => true}}))
    result = described_class.new(old, new).run
    expect(result.errors.map(&:rule)).to eq(["diff_field_type_changed"])
  end

  it "reports no breaking change for an added action" do
    old = catalog(event("a.b"))
    new = catalog(event("a.b"), event("c.d"))
    result = described_class.new(old, new).run
    expect(result.errors).to be_empty
  end
end
