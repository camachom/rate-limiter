# frozen_string_literal: true

module RateLimiter
  class Configuration
    attr_accessor :algorithm, :limit, :window, :store, :redis_url, :key_prefix, :identifier

    def initialize
      @algorithm = :token_bucket
      @limit = 100
      @window = 60
      @store = :memory
      @redis_url = ENV['REDIS_URL']
      @key_prefix = 'rate_limit'
      @identifier = ->(request) { request.ip }
    end

    def build_store
      case store
      when :memory
        Stores::Memory.new
      when :redis
        Stores::Redis.new(url: redis_url, prefix: key_prefix)
      when Stores::Base
        store
      else
        raise ArgumentError, "Unknown store: #{store}"
      end
    end

    def build_algorithm(store_instance)
      case algorithm
      when :token_bucket
        Algorithms::TokenBucket.new(store: store_instance, limit: limit, window: window)
      when :fixed_window
        Algorithms::FixedWindow.new(store: store_instance, limit: limit, window: window)
      when Algorithms::Base
        algorithm
      else
        raise ArgumentError, "Unknown algorithm: #{algorithm}"
      end
    end
  end
end
