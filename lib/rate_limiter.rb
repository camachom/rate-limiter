# frozen_string_literal: true

require_relative 'rate_limiter/configuration'
require_relative 'rate_limiter/middleware'
require_relative 'rate_limiter/algorithms/base'
require_relative 'rate_limiter/algorithms/token_bucket'
require_relative 'rate_limiter/algorithms/fixed_window'
require_relative 'rate_limiter/stores/base'
require_relative 'rate_limiter/stores/memory'
require_relative 'rate_limiter/stores/redis'

module RateLimiter
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end
