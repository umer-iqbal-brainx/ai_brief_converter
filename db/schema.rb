# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_15_103917) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "briefs", force: :cascade do |t|
    t.jsonb "ai_analysis_data"
    t.datetime "created_at", null: false
    t.text "raw_text"
    t.string "status"
    t.datetime "updated_at", null: false
  end

  create_table "clarifications", force: :cascade do |t|
    t.text "answer"
    t.bigint "brief_id", null: false
    t.datetime "created_at", null: false
    t.text "question"
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["brief_id"], name: "index_clarifications_on_brief_id"
  end

  create_table "generated_specs", force: :cascade do |t|
    t.bigint "brief_id", null: false
    t.jsonb "content"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brief_id"], name: "index_generated_specs_on_brief_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.text "acceptance_criteria"
    t.bigint "brief_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "priority"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["brief_id"], name: "index_tasks_on_brief_id"
  end

  add_foreign_key "clarifications", "briefs"
  add_foreign_key "generated_specs", "briefs"
  add_foreign_key "tasks", "briefs"
end
