class AddAiAnalysisDataToBriefs < ActiveRecord::Migration[8.1]
  def change
    add_column :briefs, :ai_analysis_data, :jsonb
  end
end
