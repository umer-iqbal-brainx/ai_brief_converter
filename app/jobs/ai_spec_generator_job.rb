class AiSpecGeneratorJob < ApplicationJob
  queue_as :default

  def perform(brief)
    spec_result = Ai::SpecGenerator.new(brief).call

    # Broadcast updates
    Turbo::StreamsChannel.broadcast_replace_to(
      brief, :generated_spec,
      target: "generated_spec",
      partial: "briefs/generated_spec",
      locals: { brief: brief }
    )
    Turbo::StreamsChannel.broadcast_replace_to(
      brief,
      target: "brief_#{brief.id}",
      partial: "briefs/brief",
      locals: { brief: brief }
    )

    if spec_result[:error]
      # Handle error, maybe update brief status to error
      brief.update(status: 'error', ai_analysis_data: brief.ai_analysis_data.merge(spec_error: spec_result[:error]))
    else
      # After spec generation, trigger task generation
      AiTaskGeneratorJob.perform_later(brief, brief.generated_spec)
    end
  end
end