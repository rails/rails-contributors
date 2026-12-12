require 'test_helper'
require 'tmpdir'

# The heuristics of the names manager have no unit tests.
#
# In general, the application does not care about the exact methods used to
# give credit to contributors. Rather, we want to make sure a selected number
# of commits get their credit right.
#
# Please check the test/credits directory for integration coverage.
class NamesManagerTest < ActiveSupport::TestCase
  test '.digest is stable' do
    assert_match(/\A\h{40}\z/, NamesManager.digest)
    assert_equal NamesManager.digest, NamesManager.digest
  end

  test '.digest changes when the contents of a file change' do
    in_names_manager_dir do |dir|
      digest = NamesManager.digest(dir)

      File.write("#{dir}/names_manager/canonical_names.rb", "# revised\n")
      assert_not_equal digest, NamesManager.digest(dir)
    end
  end

  test '.digest changes when a file is renamed' do
    in_names_manager_dir do |dir|
      digest = NamesManager.digest(dir)

      File.rename("#{dir}/names_manager/canonical_names.rb", "#{dir}/names_manager/aliases.rb")
      assert_not_equal digest, NamesManager.digest(dir)
    end
  end

  test '.digest changes when a file is added' do
    in_names_manager_dir do |dir|
      digest = NamesManager.digest(dir)

      File.write("#{dir}/names_manager/aliases.rb", "")
      assert_not_equal digest, NamesManager.digest(dir)
    end
  end

  def in_names_manager_dir
    Dir.mktmpdir do |dir|
      FileUtils.mkdir("#{dir}/names_manager")
      File.write("#{dir}/names_manager.rb", "module NamesManager; end\n")
      File.write("#{dir}/names_manager/canonical_names.rb", "module CanonicalNames; end\n")
      File.write("#{dir}/names_manager/false_positives.rb", "module FalsePositives; end\n")

      yield dir
    end
  end
end
