# frozen_string_literal: true

class Api::V1::EnlistmentsController < ApplicationController
  helper EnlistmentsHelper
  helper ProjectsHelper

  include JwtHelper

  skip_before_action :verify_authenticity_token
  before_action :authenticate_jwt
  before_action :get_enlistments, only: [:unsubscribe]
  before_action :build_code_location, only: [:enlist]
  before_action :find_project, only: [:enlist]

  def unsubscribe
    @enlistments.each do |en|
      en.create_edit.undo!(current_user)
      delete_all_subscriptions(en.code_location_id)
    end
    if @enlistments.empty?
      json_response_with_deprecation('No Code Locations', status: :not_found)
    else
      json_response_with_deprecation(@enlistments, status: :ok)
    end
  end

  def enlist
    @code_location.create_enlistment_for_project(current_user, @project)
    CodeLocationSubscription.create(code_location_id: @code_location.id,
                                    client_relation_id: @project.id)
    json_response_with_deprecation(@code_location, status: :ok)
  end

  private

  def get_enlistments
    url = params[:url]
    branch = params[:branch]
    join_string = 'join code_locations on code_location_id = code_locations.id join repositories ' \
                  'on code_locations.repository_id = repositories.id'
    @enlistments = Enlistment.not_deleted.joins(:project).joins(join_string)
                             .where('code_locations.module_branch_name' => branch, 'repositories.url' => url)
  end

  def build_code_location
    @code_location = CodeLocation.new(code_location_params.merge(client_relation_id: params[:project]))
    render json: 'Unable to create code Location', status: :bad_request unless @code_location.save
  end

  def code_location_params
    params[:code_location] = { 'scm_type' => params[:scm_type], 'url' => params[:url], 'branch' => params[:branch] }
  end

  def find_project
    @project = Project.find params[:project]
  rescue ActiveRecord::RecordNotFound
    render json: 'Project Not Found', status: :bad_request
    false
  end

  def delete_all_subscriptions(code_location_id)
    quoted_id = Enlistment.connection.quote(code_location_id.to_i)
    Enlistment.connection.execute("DELETE FROM fis.subscriptions WHERE code_location_id = #{quoted_id};")
  end
end
