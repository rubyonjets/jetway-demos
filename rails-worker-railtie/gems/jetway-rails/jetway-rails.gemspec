Gem::Specification.new do |spec|
  spec.name = "jetway-rails"
  spec.version = "0.0.1"
  spec.authors = ["Jetway"]
  spec.summary = "Mount the Jetway worker endpoint in a Rails app"
  spec.files = Dir["lib/**/*.rb"]
  spec.metadata["allowed_push_host"] = "https://example.invalid"
  spec.add_dependency "railties", "~> 8.1"
  spec.add_dependency "activejob", "~> 8.1"
end
