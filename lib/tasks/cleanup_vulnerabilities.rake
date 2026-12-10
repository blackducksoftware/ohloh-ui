# frozen_string_literal: true

desc 'Cleanup old unused vulnerabilities data'
task cleanup_vulnerabilities: :environment do
  conn = ActiveRecord::Base.connection
  batch_num = 0
  failed_batches = 0

  stale_pss = ProjectSecuritySet.select('distinct project_security_sets.id')
                                .joins('left join jobs on jobs.project_id = project_security_sets.project_id')
                                .joins(<<~SQL.squish)
                                  LEFT JOIN projects
                                    ON projects.best_project_security_set_id = project_security_sets.id
                                SQL
                                .where(projects: { best_project_security_set_id: nil })
                                .where("(jobs.type = 'VulnerabilityJob' AND jobs.status IN (3,5)) OR jobs.type IS NULL")

  stale_pss.find_in_batches(batch_size: 500) do |batch|
    batch_num += 1
    pss_ids = batch.map(&:id).map(&:to_i)
    ids_list = pss_ids.join(',')

    begin
      conn.transaction do
        # delete only vulns exclusively linked to stale releases — before join table is wiped
        conn.execute(<<~SQL.squish)
          DELETE FROM vulnerabilities
          WHERE id IN (
            SELECT DISTINCT rv.vulnerability_id
            FROM releases_vulnerabilities rv
            INNER JOIN releases r ON r.id = rv.release_id
            WHERE r.project_security_set_id IN (#{ids_list})
          )
          AND NOT EXISTS (
            SELECT 1
            FROM releases_vulnerabilities rv2
            INNER JOIN releases r2 ON r2.id = rv2.release_id
            WHERE rv2.vulnerability_id = vulnerabilities.id
              AND (
                r2.project_security_set_id IS NULL
                OR r2.project_security_set_id NOT IN (#{ids_list})
              )
          );
        SQL

        conn.execute(<<~SQL.squish)
          DELETE FROM releases_vulnerabilities
          WHERE release_id IN (
            SELECT id FROM releases
            WHERE project_security_set_id IN (#{ids_list})
          );
        SQL

        conn.execute(<<~SQL.squish)
          DELETE FROM releases
          WHERE project_security_set_id IN (#{ids_list});
        SQL

        conn.execute(<<~SQL.squish)
          DELETE FROM project_security_sets
          WHERE id IN (#{ids_list});
        SQL
      end

      puts "Batch ##{batch_num} (#{pss_ids.size} PSS) done."
    rescue StandardError => e
      failed_batches += 1
      AppLogger.error("Batch ##{batch_num} error: #{e.message}")
    end
  end

  raise "cleanup_vulnerabilities: #{failed_batches} of #{batch_num} batches failed" if failed_batches.positive?
end
