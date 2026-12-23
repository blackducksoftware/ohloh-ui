# frozen_string_literal: true

desc 'Restore code locations deleted by Anonymous Coward on July 22 2026'
task restore_code_location_deletions: :environment do
  incident_start = Time.zone.parse('2026-07-22 00:00:00').freeze
  incident_end   = Time.zone.parse('2026-07-22 23:59:59').freeze

  anon = Account.find_by(login: AnonymousAccount::LOGIN)
  abort 'Anonymous Coward account not found' unless anon

  redoer = Account.hamster
  abort 'Hamster account not found' unless redoer

  deletion_edits = Edit.where(
    account_id: anon.id,
    undone: true
  ).where(
    undone_at: incident_start..incident_end
  ).includes(:target)

  total   = deletion_edits.count
  success = 0
  failed  = 0
  skipped = 0

  puts '=' * 80
  puts 'RESTORE CODE LOCATION DELETIONS — July 22 2026'
  puts "Total edits to restore: #{total}"
  puts '=' * 80

  deletion_edits.find_each do |edit|
    target = edit.target

    if target.nil?
      skipped += 1
      AppLogger.warn "restore_code_locations: edit ##{edit.id} " \
                     "target missing (#{edit.target_type} ##{edit.target_id}), skipped"
      next
    end

    begin
      Edit.transaction(requires_new: true) { edit.redo!(redoer) }
      success += 1
    rescue StandardError => e
      failed += 1
      AppLogger.error "restore_code_locations: edit ##{edit.id} redo failed: #{e.message}"
      puts "  FAILED edit ##{edit.id} (#{edit.target_type} ##{target.id}): #{e.message}"
    end
  end

  puts "\nDone. restored=#{success} failed=#{failed} skipped=#{skipped} total=#{total}"
end
