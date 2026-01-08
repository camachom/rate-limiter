# frozen_string_literal: true

module RateLimiter
  module Algorithms
    class Base
      attr_reader :store, :limit, :window

      def initialize(store:, limit:, window:)
        @store = store
        @limit = limit
        @window = window
      end

      def allowed?(key)
        raise NotImplementedError
      end

      def remaining(key)
        raise NotImplementedError
      end

      def reset_at(key)
        raise NotImplementedError
      end
    end
  end
end
