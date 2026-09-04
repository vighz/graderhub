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

ActiveRecord::Schema[7.2].define(version: 2025_10_23_174414) do
  create_table "courses", force: :cascade do |t|
    t.string "course_number", null: false
    t.string "title", null: false
    t.text "description"
    t.integer "credits"
    t.string "campus"
    t.string "term"
    t.string "subject", null: false
    t.string "catalog_number", null: false
    t.string "class_number"
    t.string "section"
    t.string "instruction_mode"
    t.string "start_time"
    t.string "end_time"
    t.string "days"
    t.string "location"
    t.string "instructor"
    t.integer "enrollment_total"
    t.integer "enrollment_capacity"
    t.integer "waitlist_total"
    t.integer "waitlist_capacity"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["catalog_number"], name: "index_courses_on_catalog_number"
    t.index ["course_number"], name: "index_courses_on_course_number"
    t.index ["subject", "catalog_number"], name: "index_courses_on_subject_and_catalog_number"
    t.index ["subject"], name: "index_courses_on_subject"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role"
    t.boolean "approved"
    t.string "name"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end
end
