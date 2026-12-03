# frozen_string_literal: true

require 'test_helper'

class JwtHelperTest < ActiveSupport::TestCase
  include JwtHelper

  before do
    ENV['JWT_SECRET_API_KEY'] = Faker::Alphanumeric.alpha(number: 5)
  end

  describe 'validate_token_expiration!' do
    it 'raises ExpiredSignature when legacy expiration field is in the past' do
      payload = { 'exp' => Time.now.to_i + 3600, 'expiration' => 1.hour.ago.to_i }
      assert_raises(JWT::ExpiredSignature) { validate_token_expiration!(payload) }
    end

    it 'does not raise when legacy expiration field is in the future' do
      payload = { 'exp' => Time.now.to_i + 3600, 'expiration' => 1.hour.from_now.to_i }
      assert_nothing_raised { validate_token_expiration!(payload) }
    end
  end
end
