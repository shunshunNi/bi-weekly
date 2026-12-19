Gem::Specification.new do |spec|
  spec.name = "bi-weekly"
  spec.version = "0.1.0"
  spec.authors = ["bi-weekly contributors"]
  spec.summary = "Weekly and biweekly cron schedules for Ruby."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"

  spec.files = ["LICENSE", "README.md", "exe/bi-weekly", "lib/bi_weekly.rb"]
  spec.bindir = "exe"
  spec.executables = ["bi-weekly"]
  spec.require_paths = ["lib"]
end
