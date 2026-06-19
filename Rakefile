# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

desc "Type check with Steep"
task :steep do
  sh "steep check"
end

desc "Regenerate inline RBS under sig/generated"
task :rbs_inline do
  sh "rbs-inline --output lib"
end

task default: %i[spec steep]
