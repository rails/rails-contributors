class AddNamesManagerDigestToRepoUpdates < ActiveRecord::Migration[8.1]
  def change
    add_column :repo_updates, :names_manager_digest, :string
  end
end
