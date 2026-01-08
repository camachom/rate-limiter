# frozen_string_literal: true

require 'redis'

module RateLimiter
  module Stores
    class Redis < Base
      def initialize(url: nil, prefix: 'rate_limit')
        @redis = url ? ::Redis.new(url: url) : ::Redis.new
        @prefix = prefix
      end

      def get(key)
        value = @redis.get(prefixed_key(key))
        return nil unless value

        JSON.parse(value, symbolize_names: true)
      rescue JSON::ParserError
        value.to_i
      end

      def set(key, value, ttl:)
        serialized = value.is_a?(Hash) ? value.to_json : value.to_s
        if ttl
          @redis.setex(prefixed_key(key), ttl.to_i, serialized)
        else
          @redis.set(prefixed_key(key), serialized)
        end
        value
      end

      def increment(key, ttl:)
        full_key = prefixed_key(key)
        count = @redis.incr(full_key)
        @redis.expire(full_key, ttl.to_i) if count == 1 && ttl
        count
      end

      def clear
        keys = @redis.keys("#{@prefix}:*")
        @redis.del(*keys) if keys.any?
      end

      private

      def prefixed_key(key)
        "#{@prefix}:#{key}"
      end
    end
  end
end
