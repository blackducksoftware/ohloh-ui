# frozen_string_literal: true

require 'test_helper'

class JwtLoginLockoutTest < ActiveSupport::TestCase
  include JwtLoginLockout

  describe 'send_lockout_notification' do
    it 'logs warning when notification raises StandardError' do
      account = create(:account)
      AccountMailer.stubs(:notify_jwt_temporary_lockout).raises(StandardError, 'mail error')
      expected_msg = "JWT lockout notification failed for account #{account.id}: StandardError: mail error"
      Rails.logger.expects(:warn).with(expected_msg)
      send_lockout_notification(account)
    end
  end
end
