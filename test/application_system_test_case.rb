# frozen_string_literal: true

require 'test_helper'
require 'capybara/rails'
require 'capybara/minitest'
require 'axe-capybara'
require 'axe/matchers/be_axe_clean'
require 'axe/dsl'

# System tests run a subset of code — disable coverage minimum for this suite
SimpleCov.minimum_coverage 0

Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--disable-gpu')
  options.add_argument('--window-size=1400,900')
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.default_driver    = :headless_chrome
Capybara.javascript_driver = :headless_chrome
Capybara.default_max_wait_time = 5

class ApplicationSystemTestCase < ActionDispatch::IntegrationTest
  include Capybara::DSL
  include Capybara::Minitest::Assertions

  Capybara.app = Rails.application

  # Capybara spins up a local server; WebMock and VCR must allow it
  WebMock.disable_net_connect!(allow_localhost: true, allow: 'vcrlocalhost.org')
  VCR.configure do |c|
    c.ignore_localhost = true
    c.ignore_hosts 'vcrlocalhost.org'
  end

  # Point axe at the JS bundled inside the gem (no node_modules needed in project)
  axe_gem_root = Gem.loaded_specs['axe-core-api'].gem_dir
  Axe::Configuration.instance.jslib_path = File.join(axe_gem_root, 'node_modules', 'axe-core', 'axe.min.js')

  # Chrome (Selenium) runs in a separate thread with its own DB connection; it
  # cannot see uncommitted transactions from the test thread.  Disable
  # transactional fixtures and use truncation so every record we create is
  # immediately visible to the browser.
  self.use_transactional_tests = false

  setup do
    DatabaseCleaner.strategy = :truncation
    DatabaseCleaner.start
    # Re-seed global fixtures that tests rely on (cleared by truncation)
    self.class.create_hamster_account
    self.class.create_forges
  end

  # Full-document axe audit
  def assert_axe_clean(target = page)
    Axe::DSL.expect(target).to Axe::Matchers.be_axe_clean
  end

  # Axe audit for pages rendered without the application layout (e.g. modal fragments)
  FRAGMENT_SKIP_RULES = %i[document-title html-has-lang landmark-one-main region].freeze
  def assert_axe_clean_fragment(target = page)
    Axe::DSL.expect(target).to Axe::Matchers.be_axe_clean.skipping(*FRAGMENT_SKIP_RULES)
  end

  def teardown
    # Clean DB first so the next test always starts fresh, even if browser reset fails
    DatabaseCleaner.clean
    DatabaseCleaner.strategy = :transaction
    Capybara.reset_sessions!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    # Chrome CDP reset incompatibility — DB already cleaned above
    super
  end

  def system_login_as(account)
    visit new_session_path
    find('#sign-in-email').click if page.has_css?('#sign-in-email', visible: true)
    fill_in 'login_login', with: account.login
    password = account.instance_variable_get(:@test_password) || PasswordGenerator.generate
    fill_in 'login_password', with: password
    click_button 'Log In'
    # Wait for browser to navigate away from the login page
    assert_no_current_path new_session_path, wait: 10
  end
end
