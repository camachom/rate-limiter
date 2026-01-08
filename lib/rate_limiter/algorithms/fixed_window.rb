# frozen_string_literal: true

module RateLimiter
  module Algorithms
    class FixedWindow < Base
      def allowed?(key)
        window_key = current_window_key(key)
        count = store.increment(window_key, ttl: window)
        count <= limit
      end

      def remaining(key)
        window_key = current_window_key(key)
        count = store.get(window_key) || 0
        [limit - count, 0].max
      end

      def reset_at(key)
        window_start = (Time.now.to_i / window) * window
        Time.at(window_start + window)
      end

      private

      def current_window_key(key)
        window_id = Time.now.to_i / window
        "window:#{key}:#{window_id}"
      end
    end
  end
end
