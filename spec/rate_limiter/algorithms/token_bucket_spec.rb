# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RateLimiter::Algorithms::TokenBucket do
  let(:store) { RateLimiter::Stores::Memory.new }
  let(:algorithm) { described_class.new(store: store, limit: 10, window: 60) }

  describe '#allowed?' do
    it 'allows requests when tokens are available' do
      expect(algorithm.allowed?('test-key')).to be true
    end

    it 'blocks requests when tokens are exhausted' do
      10.times { algorithm.allowed?('test-key') }
      expect(algorithm.allowed?('test-key')).to be false
    end

    it 'tracks different keys separately' do
      10.times { algorithm.allowed?('key-1') }
      expect(algorithm.allowed?('key-1')).to be false
      expect(algorithm.allowed?('key-2')).to be true
    end
  end

  describe '#remaining' do
    it 'returns remaining tokens' do
      expect(algorithm.remaining('test-key')).to eq(10)
      algorithm.allowed?('test-key')
      expect(algorithm.remaining('test-key')).to eq(9)
    end
  end

  describe 'token refill' do
    let(:algorithm) { described_class.new(store: store, limit: 10, window: 1) }

    it 'refills tokens over time' do
      10.times { algorithm.allowed?('test-key') }
      expect(algorithm.allowed?('test-key')).to be false

      sleep(0.2)
      expect(algorithm.allowed?('test-key')).to be true
    end
  end
end
