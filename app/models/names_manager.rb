require 'set'

module NamesManager
  extend HardCodedAuthors
  extend FalsePositives
  extend CanonicalNames
  extend AiAgents

  # Returns a SHA1 of the contents of the names manager files, together with
  # their names relative to +dir+, so a rename also counts as a change.
  #
  # Repo.sync stores it with each update and rebuilds all contributions when
  # it differs from the previous one. File timestamps are not reliable for
  # this, deploys may set them to the time of the commit.
  def self.digest(dir = __dir__)
    filenames = Dir.glob(%w(names_manager.rb names_manager/*.rb), base: dir).sort

    Digest::SHA1.new.tap do |sha1|
      filenames.each do |filename|
        sha1 << "#{filename}\0#{Digest::SHA1.file(File.join(dir, filename))}\n"
      end
    end.hexdigest
  end

  # Removes email addresses (anything between <...>), and strips whitespace.
  def self.sanitize(name)
    name.sub(/<[^>]+>/, '').strip
  end
end
