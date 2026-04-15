class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.references :brief, null: false, foreign_key: true
      t.string :title
      t.text :description
      t.text :acceptance_criteria
      t.string :priority

      t.timestamps
    end
  end
end
