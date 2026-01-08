# frozen_string_literal: true

module RateLimiter
  class Middleware
    def initialize(app)
      @app = app
      @store = RateLimiter.configuration.build_store
      @algorithm = RateLimiter.configuration.build_algorithm(@store)
    end

    def call(env)
      request = Rack::Request.new(env)
      identifier = extract_identifier(request)

      if @algorithm.allowed?(identifier)
        status, headers, body = @app.call(env)
        add_rate_limit_headers(headers, identifier)
        [status, headers, body]
      else
        rate_limited_response(identifier)
      end
    end

    private

    def extract_identifier(request)
      RateLimiter.configuration.identifier.call(request)
    end

    def add_rate_limit_headers(headers, identifier)
      headers['X-RateLimit-Limit'] = @algorithm.limit.to_s
      headers['X-RateLimit-Remaining'] = @algorithm.remaining(identifier).to_s
      headers['X-RateLimit-Reset'] = @algorithm.reset_at(identifier).to_i.to_s
    end

    def rate_limited_response(identifier)
      headers = {
        'Content-Type' => 'application/json',
        'X-RateLimit-Limit' => @algorithm.limit.to_s,
        'X-RateLimit-Remaining' => '0',
        'X-RateLimit-Reset' => @algorithm.reset_at(identifier).to_i.to_s,
        'Retry-After' => (@algorithm.reset_at(identifier) - Time.now).ceil.to_s
      }

      body = { error: 'Rate limit exceeded' }.to_json

      [429, headers, [body]]
    end
  end
end
