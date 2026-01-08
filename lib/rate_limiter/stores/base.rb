# frozen_string_literal: true

module RateLimiter
  module Stores
    class Base
      def get(key)
        raise NotImplementedError
      end

      def set(key, value, ttl:)
        raise NotImplementedError
      end

      def increment(key, ttl:)
        raise NotImplementedError
      end

      def clear
        raise NotImplementedError
      end
    end
  end
end
