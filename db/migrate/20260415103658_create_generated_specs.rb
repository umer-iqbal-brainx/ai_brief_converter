class CreateGeneratedSpecs < ActiveRecord::Migration[8.1]
  def change
    create_table :generated_specs do |t|
      t.references :brief, null: false, foreign_key: true
      t.jsonb :content

      t.timestamps
    end
  end
end
