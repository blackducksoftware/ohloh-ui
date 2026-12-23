# frozen_string_literal: true

require 'application_system_test_case'

class AccessibilityTest < ApplicationSystemTestCase
  # ─── Home ────────────────────────────────────────────────────────────────────

  describe 'home' do
    it 'root page passes axe audit' do
      visit root_path
      assert_axe_clean page
    end
  end

  # ─── Sessions / Auth ─────────────────────────────────────────────────────────

  describe 'sessions' do
    it 'new (login) page passes axe audit' do
      visit new_session_path
      assert_axe_clean page
    end
  end

  describe 'passwords' do
    it 'new (forgot password) page passes axe audit' do
      visit new_password_path
      assert_axe_clean page
    end
  end

  # ─── Accounts ────────────────────────────────────────────────────────────────

  describe 'accounts' do
    it 'index page passes axe audit' do
      visit accounts_path
      assert_axe_clean page
    end

    it 'new (signup) page passes axe audit' do
      visit new_account_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      account = create(:account)
      visit account_path(account)
      assert_axe_clean page
    end

    it 'edit page passes axe audit' do
      account = create(:account)
      system_login_as account
      visit edit_account_path(account)
      assert_axe_clean page
    end

    it 'settings page passes axe audit' do
      account = create(:account)
      system_login_as account
      visit settings_account_path(account)
      assert_axe_clean page
    end
  end

  # ─── People ──────────────────────────────────────────────────────────────────

  describe 'people' do
    it 'index page passes axe audit' do
      visit people_path
      assert_axe_clean page
    end

    it 'rankings page passes axe audit' do
      visit rankings_people_path
      assert_axe_clean page
    end
  end

  # ─── Projects ────────────────────────────────────────────────────────────────

  describe 'projects' do
    it 'index (explore) page passes axe audit' do
      visit projects_path
      assert_axe_clean page
    end

    it 'new page passes axe audit' do
      account = create(:account)
      system_login_as account
      visit new_project_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      project = create(:project)
      visit project_path(project)
      assert_axe_clean page
    end

    it 'edit page passes axe audit' do
      account = create(:account)
      project = create(:project, editor_account: account)
      system_login_as account
      visit edit_project_path(project)
      assert_axe_clean page
    end

    it 'users page passes axe audit' do
      project = create(:project)
      visit users_project_path(project)
      assert_axe_clean page
    end

    it 'reviews page passes axe audit' do
      project = create(:project)
      visit project_reviews_path(project)
      assert_axe_clean page
    end

    it 'similar page passes axe audit' do
      project = create(:project)
      visit similar_project_path(project)
      assert_axe_clean page
    end
  end

  # ─── Organizations ───────────────────────────────────────────────────────────

  describe 'organizations' do
    it 'index page passes axe audit' do
      visit organizations_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      org = create(:organization)
      visit organization_path(org)
      assert_axe_clean page
    end

    it 'new page passes axe audit' do
      account = create(:account)
      account.update_column(:level, Account::Access::ADMIN)
      system_login_as account
      visit new_organization_path
      assert_axe_clean page
    end

    it 'edit page passes axe audit' do
      account = create(:account)
      org = create(:organization)
      create(:manage, account: account, target: org)
      system_login_as account
      visit edit_organization_path(org)
      assert_axe_clean page
    end
  end

  # ─── Explore ─────────────────────────────────────────────────────────────────

  describe 'explore' do
    it 'projects page passes axe audit' do
      visit explores_path
      assert_axe_clean page
    end

    it 'orgs page passes axe audit' do
      visit orgs_explores_path
      assert_axe_clean page
    end
  end

  # ─── Languages ───────────────────────────────────────────────────────────────

  describe 'languages' do
    it 'index page passes axe audit' do
      visit languages_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      language = create(:language)
      visit language_path(language)
      assert_axe_clean page
    end
  end

  # ─── Licenses ────────────────────────────────────────────────────────────────

  describe 'licenses' do
    it 'index page passes axe audit' do
      visit licenses_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      license = create(:license)
      visit license_path(license)
      assert_axe_clean page
    end
  end

  # ─── Forums ──────────────────────────────────────────────────────────────────

  describe 'forums' do
    it 'index page passes axe audit' do
      visit forums_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      forum = create(:forum)
      visit forum_path(forum)
      assert_axe_clean page
    end
  end

  # ─── Topics ──────────────────────────────────────────────────────────────────

  describe 'topics' do
    it 'show page passes axe audit' do
      topic = create(:topic)
      visit topic_path(topic)
      assert_axe_clean page
    end
  end

  # ─── Tags ────────────────────────────────────────────────────────────────────

  describe 'tags' do
    it 'index page passes axe audit' do
      visit tags_path
      assert_axe_clean page
    end

    it 'show page passes axe audit' do
      tag = create(:tag)
      visit tag_path(tag)
      assert_axe_clean page
    end
  end

  # ─── Stacks ──────────────────────────────────────────────────────────────────

  describe 'stacks' do
    it 'show page passes axe audit' do
      stack = create(:stack)
      visit stack_path(stack)
      assert_axe_clean page
    end
  end

  # ─── Reviews ─────────────────────────────────────────────────────────────────

  describe 'reviews' do
    it 'new page passes axe audit' do
      account = create(:account)
      project = create(:project)
      system_login_as account
      visit new_project_review_path(project)
      assert_axe_clean page
    end
  end

  # ─── Kudos ───────────────────────────────────────────────────────────────────

  describe 'kudos' do
    it 'new page passes axe audit' do
      sender = create(:account)
      receiver = create(:account)
      system_login_as sender
      visit new_kudo_path(kudo: { account_id: receiver.id })
      assert_axe_clean_fragment page
    end
  end

  # ─── Abouts ──────────────────────────────────────────────────────────────────

  describe 'abouts' do
    it 'tools page passes axe audit' do
      visit tools_path
      assert_axe_clean page
    end

    it 'markdown syntax page passes axe audit' do
      visit markdown_syntax_path
      assert_axe_clean page
    end
  end

  # ─── Committers ──────────────────────────────────────────────────────────────

  describe 'committers' do
    it 'index page passes axe audit' do
      visit committers_path
      assert_axe_clean page
    end
  end

  # ─── Project sub-pages ───────────────────────────────────────────────────────

  describe 'project enlistments' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_enlistments_path(project)
      assert_axe_clean page
    end

    it 'new page passes axe audit' do
      account = create(:account)
      project = create(:project, editor_account: account)
      system_login_as account
      visit new_project_enlistment_path(project)
      assert_axe_clean page
    end
  end

  describe 'project links' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_links_path(project)
      assert_axe_clean page
    end

    it 'new page passes axe audit' do
      account = create(:account)
      project = create(:project, editor_account: account)
      system_login_as account
      visit new_project_link_path(project)
      assert_axe_clean page
    end
  end

  describe 'project aliases' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_aliases_path(project)
      assert_axe_clean page
    end
  end

  describe 'project managers' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_managers_path(project)
      assert_axe_clean page
    end
  end

  describe 'project factoids' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_factoids_path(project)
      assert_axe_clean page
    end
  end

  describe 'project security' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit security_project_path(project)
      assert_axe_clean page
    end
  end

  describe 'project edits' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_edits_path(project)
      assert_axe_clean page
    end
  end

  describe 'project settings' do
    it 'page passes axe audit' do
      account = create(:account)
      project = create(:project, editor_account: account)
      system_login_as account
      visit settings_project_path(project)
      assert_axe_clean page
    end
  end

  describe 'project contributors' do
    it 'index page passes axe audit' do
      project = create(:project)
      visit project_contributors_path(project)
      assert_axe_clean page
    end
  end

  # ─── Account sub-pages ───────────────────────────────────────────────────────

  describe 'account positions' do
    it 'index page passes axe audit' do
      account = create(:account)
      visit account_positions_path(account)
      assert_axe_clean page
    end
  end

  describe 'account edits' do
    it 'index page passes axe audit' do
      account = create(:account)
      visit account_edits_path(account)
      assert_axe_clean page
    end
  end

  # ─── Privacy ─────────────────────────────────────────────────────────────────

  describe 'privacy' do
    it 'edit page passes axe audit' do
      account = create(:account)
      system_login_as account
      visit edit_account_privacy_account_path(account)
      assert_axe_clean page
    end
  end

  # ─── Topics new ──────────────────────────────────────────────────────────────

  describe 'topics (new)' do
    it 'new page passes axe audit' do
      account = create(:account)
      forum = create(:forum)
      system_login_as account
      visit new_forum_topic_path(forum)
      assert_axe_clean page
    end
  end
end
