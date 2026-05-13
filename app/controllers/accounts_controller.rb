# frozen_string_literal: true

# rubocop:disable Metrics/ClassLength

class AccountsController < ApplicationController
  include RedirectIfDisabled

  helper MapHelper

  skip_before_action :store_location, only: %i[new create]
  before_action :session_required,
                only: %i[edit destroy confirm_delete me theme_preference set_theme_preference]
  before_action :set_account,
                only: %i[destroy show update edit confirm_delete disabled settings theme_preference
                         set_theme_preference]
  before_action :redirect_if_disabled, only: %i[show update edit]
  before_action :redirect_unverified_account, only: %i[edit update me]
  before_action :disabled_during_read_only_mode, only: %i[edit update]
  before_action :account_context, only: %i[edit update confirm_delete]
  before_action :must_own_account, only: %i[edit update destroy confirm_delete theme_preference set_theme_preference]
  before_action :find_claimed_people, only: :index
  before_action :redirect_if_logged_in, only: :new
  before_action :check_honeypot, only: :create
  before_action :check_submission_timing, only: :create
  before_action :captcha_verify, only: :create

  rescue_from ActionController::ParameterMissing, with: :handle_parameter_missing

  # Prevent clickjacking (CWE-1021): block account pages from being embedded in external iframes.
  # Uses after_action (not content_security_policy DSL) so it runs even when a before_action redirects.
  after_action :set_clickjacking_headers

  def index
    @cbp_map = PeopleDecorator.new(@people).commits_by_project_map
    @positions_map = Position.where(id: @cbp_map.values.map(&:first).flatten)
                             .preload(project: [{ best_analysis: :main_language }, :logo])
                             .index_by(&:id)
  end

  def show
    @projects, @logos = @account.project_core.used
    @twitter_detail = TwitterDetail.new(@account)
    page_context[:page_header] = 'accounts/show/header'
  end

  def new
    @account = Account.new
  end

  def edit; end

  def create
    @account = Account.new(account_params)
    @account.build_manual_verification

    if @account.save
      clearance_session.sign_in @account
      redirect_to @account
    else
      render :new
    end
  end

  # :nocov:
  def me
    redirect_to account_path(current_user)
  end
  # :nocov:

  def update
    if @account.update(account_params)
      redirect_to account_path(@account), notice: t('.success')
    else
      render 'edit'
    end
  end

  def destroy
    @account.destroy
    unless current_user_is_admin?
      cookies.delete(:remember_token)
      reset_session
    end
    redirect_to edit_deleted_account_path(@account.login)
  end

  def unsubscribe_emails
    account_id = Ohloh::Cipher.decrypt(CGI.escape(params[:key].to_s))
    @account = Account.where(id: account_id).first
    @notification_type = params[:notification_type].try(:to_sym)
    @status = @account.try(:email_master)
    Account::Subscription.new(@account).unsubscribe(@notification_type) if @status
  end

  def confirm_delete; end

  def disabled; end

  def settings; end

  def theme_preference
    respond_to do |format|
      format.json { render json: { theme_preference: @account.theme_preference } }
    end
  end

  def set_theme_preference
    @account.theme_preference = params[:theme]
    render json: { success: true, theme: @account.theme_preference }
  rescue ArgumentError
    render json: { error: 'Invalid theme preference' }, status: :unprocessable_entity
  end

  private

  def set_clickjacking_headers
    response.headers['X-Frame-Options'] = 'SAMEORIGIN'
    if (policy = request.content_security_policy)
      modified = policy.clone
      modified.frame_ancestors :self
      request.content_security_policy = modified
    end
  end

  def find_claimed_people
    total_entries = params[:query].blank? ? Person::Count.claimed : nil
    @people = Person.find_claimed(params[:query], params[:sort])
                    .paginate(page: page_param, per_page: 10, total_entries: total_entries)
  end

  def set_account
    set_account_by_email_md5
    @account ||= if params[:id] == 'me'
                   return redirect_to new_session_path if current_user.nil?

                   current_user
                 else
                   AccountFind.by_id_or_login(params[:id])
                 end
    raise ParamRecordNotFound unless @account
  end

  def set_account_by_email_md5
    @account = Account.find_by(email_md5: params[:id]) if request_format == 'xml'
  end

  def create_action_record
    Action.create(account: @account, _action: params[:_action], status: :after_activation)
  end

  def account_params
    params.require(:account).permit(
      :login, :email, :password, :name, :country_code, :location, :latitude, :longitude,
      :twitter_account, :organization_id, :organization_name, :affiliation_type, :invite_code,
      :about_raw, :url
    )
  end

  def handle_parameter_missing(exception)
    Airbrake.notify(exception)
    redirect_to new_account_path
  end

  def redirect_if_logged_in
    redirect_to account_path(current_user), notice: t('password_resets.already_logged_in') if logged_in?
  end

  def check_submission_timing
    elapsed = Time.current.to_i - params[:visitor_id].to_i
    head :ok and return unless elapsed.between?(5, 1.hour.to_i)
  end

  def check_honeypot
    head :ok and return if params[:mandatory_age].present?
  end

  def captcha_verify
    return if verify_recaptcha

    @account = Account.new(account_params)
    flash.now[:error] = t('.recaptcha_failure')
    render :new, status: :unauthorized
  end
end
# rubocop:enable Metrics/ClassLength
