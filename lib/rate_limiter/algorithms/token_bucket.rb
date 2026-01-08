# frozen_string_literal: true

module RateLimiter
  module Algorithms
    class TokenBucket < Base
      def allowed?(key)
        bucket = get_bucket(key)
        refill_bucket(bucket)

        if bucket[:tokens] >= 1
          bucket[:tokens] -= 1
          save_bucket(key, bucket)
          true
        else
          save_bucket(key, bucket)
          false
        end
      end

      def remaining(key)
        bucket = get_bucket(key)
        refill_bucket(bucket)
        bucket[:tokens].floor
      end

      def reset_at(key)
        bucket = get_bucket(key)
        tokens_needed = limit - bucket[:tokens]
        return Time.now if tokens_needed <= 0

        seconds_until_full = tokens_needed / refill_rate
        Time.now + seconds_until_full
      end

      private

      def get_bucket(key)
        data = store.get(bucket_key(key))
        return { tokens: limit.to_f, last_refill: Time.now.to_f } unless data

        data
      end

      def save_bucket(key, bucket)
        store.set(bucket_key(key), bucket, ttl: window * 2)
      end

      def bucket_key(key)
        "bucket:#{key}"
      end

      def refill_bucket(bucket)
        now = Time.now.to_f
        elapsed = now - bucket[:last_refill]
        tokens_to_add = elapsed * refill_rate

        bucket[:tokens] = [bucket[:tokens] + tokens_to_add, limit.to_f].min
        bucket[:last_refill] = now
      end

      def refill_rate
        limit.to_f / window
      end
    end
  end
end
