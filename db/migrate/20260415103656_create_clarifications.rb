class CreateClarifications < ActiveRecord::Migration[8.1]
  def change
    create_table :clarifications do |t|
      t.references :brief, null: false, foreign_key: true
      t.text :question
      t.text :answer
      t.string :status

      t.timestamps
    end
  end
end
