class AiBriefAnalyzerJob < ApplicationJob
  queue_as :default

  def perform(brief)
    Ai::BriefAnalyzer.new(brief).call

    # Broadcast updates to the brief_analysis and clarification_questions turbo frames
    # This will re-render the partials with the updated brief data
    broadcast_brief_updates(brief)

    # If the brief is finalized, trigger spec generation
    if brief.finalized?
      AiSpecGeneratorJob.perform_later(brief)
    end
  end

  private

  def broadcast_brief_updates(brief)
    # Re-render the brief analysis section
    Turbo::StreamsChannel.broadcast_replace_to(
      brief, :brief_analysis,
      target: "brief_analysis",
      partial: "briefs/brief_analysis",
      locals: { brief: brief }
    )

    # Re-render the clarification questions section
    Turbo::StreamsChannel.broadcast_replace_to(
      brief, :clarification_questions,
      target: "clarification_questions",
      partial: "briefs/clarification_questions",
      locals: { brief: brief }
    )

    # Re-render the entire brief show page to update the status and Finalize button
    Turbo::StreamsChannel.broadcast_replace_to(
      brief,
      target: "brief_#{brief.id}", # Assuming the main brief content is wrapped in a turbo_frame_tag with this ID
      partial: "briefs/brief",
      locals: { brief: brief }
    )
  end
end