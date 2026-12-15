# frozen_string_literal: true

require 'test_helper'
require 'rake'

class CleanupVulnerabilitiesTaskTest < ActiveSupport::TestCase
  setup do
    Rake::Task.define_task(:environment)
    unless Rake::Task.task_defined?('cleanup_vulnerabilities')
      load Rails.root.join('lib/tasks/cleanup_vulnerabilities.rake')
    end
    Rake::Task['cleanup_vulnerabilities'].reenable
  end

  it 'deletes stale PSS, its releases, and exclusively linked vulnerabilities' do
    project = create(:plain_project)
    stale_set = create_stale_security_set(project)
    stale_release = create(:release, project_security_set: stale_set)
    null_set_release = create(:release, project_security_set: nil)
    stale_vuln = create(:vulnerability)
    safe_vuln = create(:vulnerability)
    create(:releases_vulnerability, release: stale_release, vulnerability: stale_vuln)
    create(:releases_vulnerability, release: null_set_release, vulnerability: safe_vuln)

    run_cleanup

    _(ProjectSecuritySet.exists?(stale_set.id)).must_equal false
    _(Release.exists?(stale_release.id)).must_equal false
    _(Release.exists?(null_set_release.id)).must_equal true
    _(Vulnerability.exists?(stale_vuln.id)).must_equal false
    _(Vulnerability.exists?(safe_vuln.id)).must_equal true
  end

  private

  def create_stale_security_set(project)
    ProjectSecuritySet.create!(project_id: project.id, uuid: SecureRandom.uuid)
  end

  def run_cleanup
    Rake::Task['cleanup_vulnerabilities'].invoke
  end
end
