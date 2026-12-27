require 'test_helper'
require 'set'

class ContributorTest < ActiveSupport::TestCase
  def test_the_name_writer_sets_url_id
    c = Contributor.new(name: 'Jeremy Daer')
    assert_equal 'jeremy-daer', c.url_id
  end

  def test_to_param_returns_the_url_id
    c = contributors(:jeremy)
    assert_equal c.url_id, c.to_param
  end

  def test_find_by_param
    c = contributors(:jeremy)
    assert_equal c, Contributor.find_by_param(c.to_param)
  end

  def test_with_no_commits
    jeremy = contributors(:jeremy)
    xavier = contributors(:xavier)

    jeremy.contributions.delete_all
    xavier.contributions.delete_all

    assert_equal [jeremy, xavier].to_set, Contributor.with_no_commits.to_set
  end

  def test_all_with_ncommits_ignores_separators_when_sorting_ties
    Contribution.delete_all
    ['Rich Collins', 'Richard Desmarais', '_why the lucky stiff', 'Zubek', 'Wes', 'Wil'].each do |name|
      Contributor.create!(name: name).commits << commits(:commit_e0ef631)
    end

    assert_equal %w(richard-desmarais rich-collins wes _why-the-lucky-stiff wil zubek),
      Contributor.all_with_ncommits.map(&:url_id)
  end
end
