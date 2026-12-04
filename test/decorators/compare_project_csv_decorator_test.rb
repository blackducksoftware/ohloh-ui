# frozen_string_literal: true

require 'test_helper'

class CompareProjectCsvDecoratorTest < ActionView::TestCase
  before do
    @project = create(:project)
    @decorator = CompareProjectCsvDecorator.new(@project, 'example.com')
  end

  describe 'unimplemented methods' do
    it 'should be delegated to the project' do
      _(@decorator.name).must_equal @project.name
    end
  end

  describe 'respond_to_missing?' do
    it 'returns true for methods the project responds to' do
      _(@decorator.respond_to?(:name)).must_equal true
    end

    it 'returns false for methods no delegate responds to' do
      _(@decorator.respond_to?(:completely_nonexistent_xyz123)).must_equal false
    end
  end

  describe 'method_missing' do
    it 'raises NoMethodError when no delegate responds to method' do
      assert_raises(NoMethodError) { @decorator.completely_nonexistent_xyz123 }
    end
  end
end
