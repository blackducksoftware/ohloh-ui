# frozen_string_literal: true

require 'test_helper'

describe LoadAverage do
  describe 'too_high?' do
    it 'returns true when current exceeds max' do
      la = LoadAverage.new(current: 0.9, max: 0.5)
      _(la.too_high?).must_equal true
    end

    it 'returns false when current is below max' do
      la = LoadAverage.new(current: 0.3, max: 0.5)
      _(la.too_high?).must_equal false
    end
  end
end
