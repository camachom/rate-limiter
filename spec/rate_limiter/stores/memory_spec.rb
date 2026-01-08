# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RateLimiter::Stores::Memory do
  let(:store) { described_class.new }

  describe '#get and #set' do
    it 'stores and retrieves values' do
      store.set('key', 'value', ttl: 60)
      expect(store.get('key')).to eq('value')
    end

    it 'returns nil for missing keys' do
      expect(store.get('missing')).to be_nil
    end

    it 'expires values after ttl' do
      store.set('key', 'value', ttl: 0.1)
      sleep(0.15)
      expect(store.get('key')).to be_nil
    end

    it 'stores hash values' do
      data = { tokens: 5.0, last_refill: Time.now.to_f }
      store.set('key', data, ttl: 60)
      expect(store.get('key')).to eq(data)
    end
  end

  describe '#increment' do
    it 'increments from 0' do
      expect(store.increment('counter', ttl: 60)).to eq(1)
    end

    it 'increments existing values' do
      store.increment('counter', ttl: 60)
      expect(store.increment('counter', ttl: 60)).to eq(2)
    end

    it 'resets after expiry' do
      store.increment('counter', ttl: 0.1)
      sleep(0.15)
      expect(store.increment('counter', ttl: 60)).to eq(1)
    end
  end

  describe '#clear' do
    it 'removes all data' do
      store.set('key1', 'value1', ttl: 60)
      store.set('key2', 'value2', ttl: 60)
      store.clear
      expect(store.get('key1')).to be_nil
      expect(store.get('key2')).to be_nil
    end
  end
end
