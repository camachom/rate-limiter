# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RateLimiter::Middleware do
  include Rack::Test::Methods

  let(:inner_app) do
    ->(_env) { [200, { 'Content-Type' => 'text/plain' }, ['OK']] }
  end

  let(:app) { RateLimiter::Middleware.new(inner_app) }

  before do
    RateLimiter.configure do |config|
      config.algorithm = :fixed_window
      config.limit = 5
      config.window = 60
      config.store = :memory
    end
  end

  describe 'rate limiting' do
    it 'allows requests under the limit' do
      3.times do
        get '/'
        expect(last_response.status).to eq(200)
      end
    end

    it 'blocks requests over the limit' do
      5.times { get '/' }

      get '/'
      expect(last_response.status).to eq(429)
    end

    it 'returns rate limit headers on success' do
      get '/'

      expect(last_response.headers['X-RateLimit-Limit']).to eq('5')
      expect(last_response.headers['X-RateLimit-Remaining']).not_to be_nil
      expect(last_response.headers['X-RateLimit-Reset']).not_to be_nil
    end

    it 'returns rate limit headers on 429' do
      6.times { get '/' }

      expect(last_response.headers['X-RateLimit-Limit']).to eq('5')
      expect(last_response.headers['X-RateLimit-Remaining']).to eq('0')
      expect(last_response.headers['Retry-After']).not_to be_nil
    end

    it 'returns JSON error body on 429' do
      6.times { get '/' }

      body = JSON.parse(last_response.body)
      expect(body['error']).to eq('Rate limit exceeded')
    end
  end
end
