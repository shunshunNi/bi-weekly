Gem::Specification.new do |spec|
  spec.name = "bi-weekly"
  spec.version = "0.1.0"
  spec.authors = ["shunshunNi"]
  spec.summary = "Biweekly schedules for Ruby, literally."
  spec.homepage = "https://github.com/shunshunNi/bi-weekly"
  spec.license = "MIT"
  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.0"

  spec.files = ["LICENSE", "README.md", "lib/bi_weekly.rb"]
  spec.require_paths = ["lib"]
end
