class Brief < ApplicationRecord
  has_many :clarifications
  has_many :generated_specs
  has_many :tasks

  attribute :status, default: :draft

  enum :status, {
    draft: 0,
    analyzing: 1,
    needs_clarification: 2,
    finalized: 3,
    spec_generated: 4,
    tasks_generated: 5,
    error: 6
  }

  def ai_analysis_results
    ai_analysis_data || {}
  end

  def finalized?
    status == 'finalized' || status == 'spec_generated' || status == 'tasks_generated'
  end

  def needs_clarification?
    clarifications.pending.any?
  end
end