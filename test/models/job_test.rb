# frozen_string_literal: true

require 'test_helper'

describe Job do
  describe '.worker_recent_jobs' do
    it 'returns an ActiveRecord::Relation' do
      _(Job.worker_recent_jobs).must_be_kind_of ActiveRecord::Relation
    end

    it 'accepts a custom count' do
      _(Job.worker_recent_jobs(5)).must_be_kind_of ActiveRecord::Relation
    end
  end
end
