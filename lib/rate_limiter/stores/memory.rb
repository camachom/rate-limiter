# frozen_string_literal: true

module RateLimiter
  module Stores
    class Memory < Base
      def initialize
        @data = {}
        @mutex = Mutex.new
      end

      def get(key)
        @mutex.synchronize do
          entry = @data[key]
          return nil unless entry

          if entry[:expires_at] && Time.now > entry[:expires_at]
            @data.delete(key)
            return nil
          end

          entry[:value]
        end
      end

      def set(key, value, ttl:)
        @mutex.synchronize do
          @data[key] = {
            value: value,
            expires_at: ttl ? Time.now + ttl : nil
          }
        end
        value
      end

      def increment(key, ttl:)
        @mutex.synchronize do
          entry = @data[key]

          if entry.nil? || (entry[:expires_at] && Time.now > entry[:expires_at])
            @data[key] = {
              value: 1,
              expires_at: ttl ? Time.now + ttl : nil
            }
            return 1
          end

          entry[:value] += 1
          entry[:value]
        end
      end

      def clear
        @mutex.synchronize { @data.clear }
      end
    end
  end
end
