# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = 'rate_limiter'
  spec.version       = '0.1.0'
  spec.authors       = ['Developer']
  spec.email         = ['dev@example.com']

  spec.summary       = 'Rate limiting middleware for Rails'
  spec.description   = 'A configurable rate limiter with pluggable algorithms and storage backends'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.0.0'

  spec.files = Dir['lib/**/*', 'LICENSE', 'README.md']
  spec.require_paths = ['lib']

  spec.add_dependency 'rack', '>= 2.0'
  spec.add_dependency 'redis', '>= 4.0'
end
