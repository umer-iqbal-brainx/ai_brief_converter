class AiTaskGeneratorJob < ApplicationJob
  queue_as :default

  def perform(brief, generated_spec)
    task_result = Ai::TaskGenerator.new(brief, generated_spec).call

    # Broadcast updates
    Turbo::StreamsChannel.broadcast_replace_to(
      brief, :developer_tasks,
      target: "developer_tasks",
      partial: "briefs/developer_tasks",
      locals: { brief: brief }
    )
    Turbo::StreamsChannel.broadcast_replace_to(
      brief,
      target: "brief_#{brief.id}",
      partial: "briefs/brief",
      locals: { brief: brief }
    )

    if task_result[:error]
      # Handle error, maybe update brief status to error
      brief.update(status: 'error', ai_analysis_data: brief.ai_analysis_data.merge(task_error: task_result[:error]))
    end
  end
end