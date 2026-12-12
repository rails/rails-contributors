require 'test_helper'

module Credits
  class AiAgentsTest < ActiveSupport::TestCase
    include AssertContributorNames

    test 'AI agents in Co-authored-by trailers are not credited' do
      assert_contributor_names '7e0b107', 'William T. Nelson', equal: true # Claude
      assert_contributor_names '1b4fab3', 'Akira Matsuda', equal: true     # Claude Fable 5.1
      assert_contributor_names 'e8c44cb', 'William T. Nelson', equal: true # Claude Opus 5.5
      assert_contributor_names '369d6bc', 'Hugo Vacher', equal: true       # AI (Pi/GPT-5.5)
      assert_contributor_names 'bcb575d', 'Hugo Vacher', equal: true       # AI (Pi/Claude Opus 4.7)
      assert_contributor_names '4cb62a6', 'Edilbek', equal: true           # Cursor
      assert_contributor_names '43f969a', 'Alexander Senko', equal: true   # Copilot
      assert_contributor_names 'a60785c', 'Guillermo Iguaran', equal: true # ChatGPT, no email
    end

    test 'AI agents authoring a commit are not credited' do
      assert_contributor_names '7236ae9', 'Kengo Johira', equal: true            # Cursor Agent
      assert_contributor_names '61f9d51', 'Rafael Mendonça França', equal: true  # copilot-swe-agent[bot]
    end

    test 'people with names that resemble AI agents or bots are credited' do
      assert_contributor_names '0d3b5fc', 'Annie-Claude Côté', equal: true
      assert_contributor_names '47d678d', 'Devin Christensen', equal: true
      assert_contributor_names 'c221b5b', 'Shawn Allen' # shawnbot@github.com
    end
  end
end
