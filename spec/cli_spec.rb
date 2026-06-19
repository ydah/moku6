# frozen_string_literal: true

RSpec.describe "moku6 CLI" do
  def run(args)
    `bundle exec exe/moku6 #{args} 2>&1`
  end

  it "shows the version" do
    expect(run("version")).to include("moku6 #{Moku6::VERSION}")
  end

  it "exits 1 for a broken catalog" do
    run("lint --catalog spec/fixtures/catalog_invalid")
    expect($?.exitstatus).to eq(1)
  end

  it "exits 0 for a valid catalog" do
    run("lint --catalog spec/fixtures/catalog_valid")
    expect($?.exitstatus).to eq(0)
  end

  it "exits 2 for a missing catalog" do
    run("lint --catalog spec/fixtures/does_not_exist")
    expect($?.exitstatus).to eq(2)
  end

  it "outputs JSON with lint --format json" do
    out = run("lint --catalog spec/fixtures/catalog_valid --format json")
    expect(out).to include('"summary"')
    expect(out).to include('"offenses"')
  end

  it "exits 0 for a warning-only catalog without --strict" do
    run("lint --catalog spec/fixtures/catalog_warn")
    expect($?.exitstatus).to eq(0)
  end

  it "exits 1 for a warning-only catalog with --strict" do
    run("lint --catalog spec/fixtures/catalog_warn --strict")
    expect($?.exitstatus).to eq(1)
  end

  it "exits 1 on a breaking diff" do
    run("diff spec/fixtures/catalog_valid spec/fixtures/diff_new")
    expect($?.exitstatus).to eq(1)
  end

  it "exits 0 on a non-breaking diff" do
    run("diff spec/fixtures/catalog_valid spec/fixtures/catalog_valid")
    expect($?.exitstatus).to eq(0)
  end
end
