require 'test_helper'

class RepoTest < ActiveSupport::TestCase
  test '#sync_ranks' do
    Repo.new.send(:sync_ranks)

    {jeremy: 1, david: 2, jose: 3, xavier: 3, vijay: 3}.each do |c, r|
      assert_equal r, contributors(c).rank
    end
  end

  test '#sync_first_contributed_timestamps' do
    Contributor.update_all(first_contribution_at: nil)
    Repo.new.send(:sync_first_contribution_timestamps)

    assert_first_contribution :commit_e0ef631, :david
    assert_first_contribution :commit_5b90635, :jeremy
    assert_first_contribution :commit_5b90635, :jose
    assert_first_contribution :commit_26c024e, :xavier
    assert_first_contribution :commit_6c65676, :vijay
  end

  test '#sync_first_contributed_timestamps rebuilding all' do
    Contributor.update_all(
      first_contribution_at: Commit.minimum(:committer_date) - 1.year
    )

    Repo.new(rebuild_all: true).send(:sync_first_contribution_timestamps)

    assert_first_contribution :commit_e0ef631, :david
    assert_first_contribution :commit_5b90635, :jeremy
    assert_first_contribution :commit_5b90635, :jose
    assert_first_contribution :commit_26c024e, :xavier
    assert_first_contribution :commit_6c65676, :vijay
  end

  test '#sync_names rebuilding all assigns the contributors of every commit' do
    commit = commits(:commit_b821094)
    commit.update!(author_name: 'David Heinemeier Hansson', message: 'Two authors [Jeremy Kemper & Xavier Noria]')
    Repo.new(rebuild_all: true).send(:sync_names)

    assert_equal ['Jeremy Daer', 'Xavier Noria'], commit.contributors.map(&:name).sort
    assert_empty Commit.with_no_contributors
    assert_empty Contributor.with_no_commits
  end

  test 'rebuilds all if there are no previous updates' do
    assert Repo.new.rebuild_all
  end

  test 'rebuilds all if the previous update has no names manager digest' do
    create_repo_update(names_manager_digest: nil)

    assert Repo.new.rebuild_all
  end

  test 'rebuilds all if the names manager digest changed' do
    create_repo_update(names_manager_digest: 'a' * 40)

    assert Repo.new.rebuild_all
  end

  test 'does not rebuild all if the names manager digest did not change' do
    create_repo_update(names_manager_digest: NamesManager.digest)

    assert_not Repo.new.rebuild_all
    assert Repo.new(rebuild_all: true).rebuild_all
  end

  test '#sync stores the names manager digest' do
    create_repo_update(names_manager_digest: NamesManager.digest)

    repo = Repo.new
    def repo.fetch; end
    def repo.sync_commits = 0
    def repo.sync_releases = 0

    assert_difference 'RepoUpdate.count' do
      repo.sync
    end
    assert_equal NamesManager.digest, RepoUpdate.last.names_manager_digest
  end

  def create_repo_update(names_manager_digest:)
    RepoUpdate.create!(
      ncommits:             0,
      nreleases:            0,
      started_at:           1.hour.ago,
      ended_at:             1.hour.ago,
      rebuild_all:          false,
      names_manager_digest: names_manager_digest
    )
  end

  def assert_first_contribution(commit, contributor)
    expected = commits(commit).committer_date
    actual   = contributors(contributor).first_contribution_at

    assert_equal expected, actual
  end
end
