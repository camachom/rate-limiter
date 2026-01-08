# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RateLimiter::Algorithms::FixedWindow do
  let(:store) { RateLimiter::Stores::Memory.new }
  let(:algorithm) { described_class.new(store: store, limit: 3, window: 60) }

  describe '#allowed?' do
    it 'allows requests under the limit' do
      expect(algorithm.allowed?('test-key')).to be true
      expect(algorithm.allowed?('test-key')).to be true
      expect(algorithm.allowed?('test-key')).to be true
    end

    it 'blocks requests over the limit' do
      3.times { algorithm.allowed?('test-key') }
      expect(algorithm.allowed?('test-key')).to be false
    end

    it 'tracks different keys separately' do
      3.times { algorithm.allowed?('key-1') }
      expect(algorithm.allowed?('key-1')).to be false
      expect(algorithm.allowed?('key-2')).to be true
    end
  end

  describe '#remaining' do
    it 'returns remaining requests' do
      expect(algorithm.remaining('test-key')).to eq(3)
      algorithm.allowed?('test-key')
      expect(algorithm.remaining('test-key')).to eq(2)
    end

    it 'returns 0 when exhausted' do
      4.times { algorithm.allowed?('test-key') }
      expect(algorithm.remaining('test-key')).to eq(0)
    end
  end

  describe '#reset_at' do
    it 'returns a future time' do
      expect(algorithm.reset_at('test-key')).to be > Time.now
    end
  end
end
