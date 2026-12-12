module NamesManager
  module AiAgents
    # This website credits people. AI agents and bots show up in commits too,
    # mostly in Co-authored-by trailers, but they are not credited.
    #
    # Agents are matched by email when there is one, because their names vary
    # with the model (Claude Opus 5.5 (1M context), Claude Fable 5.1, ...), and
    # a real person could be called Claude or Cursor.
    AI_AGENT_EMAILS = %w(
      noreply@anthropic.com
      noreply@pi.dev
      cursoragent@cursor.com
    )

    # GitHub Copilot, as in 223556219+Copilot@users.noreply.github.com.
    AI_AGENT_EMAIL_REGEXP = /\A\d+\+Copilot@users\.noreply\.github\.com\z/i

    # Some trailers have no email.
    AI_AGENT_NAMES = %w(ChatGPT)

    # Returns whether +identity+, a "Name <email>" string as in Git metadata
    # or Co-authored-by trailers, belongs to an AI agent or a bot.
    #
    # GitHub logins cannot have brackets, so a name ending in "[bot]" is a
    # GitHub App, like dependabot[bot] or copilot-swe-agent[bot].
    def ai_agent?(identity)
      email = identity[/<([^>]+)>/, 1].to_s.strip.downcase
      name  = identity.sub(/<[^>]+>/, '').strip

      AI_AGENT_EMAILS.include?(email) ||
        AI_AGENT_EMAIL_REGEXP.match?(email) ||
        AI_AGENT_NAMES.include?(name) ||
        name.end_with?('[bot]')
    end
  end
end
