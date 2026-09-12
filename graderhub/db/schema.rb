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

ActiveRecord::Schema[7.2].define(version: 2025_12_08_180509) do
  create_table "applications", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "status", default: "pending", null: false
    t.integer "available_hours", null: false
    t.text "schedule_notes"
    t.decimal "gpa", precision: 3, scale: 2
    t.text "previous_experience"
    t.text "qualifications"
    t.string "phone_number"
    t.string "term"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "major"
    t.string "year"
    t.string "student_id"
    t.index ["status"], name: "index_applications_on_status"
    t.index ["term"], name: "index_applications_on_term"
    t.index ["user_id", "term"], name: "index_applications_on_user_id_and_term", unique: true
    t.index ["user_id"], name: "index_applications_on_user_id"
  end

  create_table "assignments", force: :cascade do |t|
    t.integer "section_id", null: false
    t.integer "user_id", null: false
    t.string "status", default: "assigned", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["section_id", "user_id"], name: "index_assignments_on_section_id_and_user_id", unique: true
    t.index ["section_id"], name: "index_assignments_on_section_id"
    t.index ["user_id"], name: "index_assignments_on_user_id"
  end

  create_table "course_preferences", force: :cascade do |t|
    t.integer "application_id", null: false
    t.integer "course_id", null: false
    t.integer "preference_rank", null: false
    t.string "interest_level", default: "medium", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["application_id", "course_id"], name: "index_prefs_on_app_and_course", unique: true
    t.index ["application_id"], name: "index_course_preferences_on_application_id"
    t.index ["course_id"], name: "index_course_preferences_on_course_id"
    t.index ["preference_rank"], name: "index_course_preferences_on_preference_rank"
  end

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

  create_table "recommendations", force: :cascade do |t|
    t.integer "recommendation_type", null: false
    t.integer "instructor_id", null: false
    t.integer "student_id", null: false
    t.integer "course_id"
    t.text "message"
    t.string "semester"
    t.integer "status", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "section"
    t.index ["course_id"], name: "index_recommendations_on_course_id"
    t.index ["instructor_id"], name: "index_recommendations_on_instructor_id"
    t.index ["recommendation_type"], name: "index_recommendations_on_recommendation_type"
    t.index ["section"], name: "index_recommendations_on_section"
    t.index ["status"], name: "index_recommendations_on_status"
    t.index ["student_id"], name: "index_recommendations_on_student_id"
  end

  create_table "sections", force: :cascade do |t|
    t.integer "course_id", null: false
    t.integer "semester_id", null: false
    t.string "section_number"
    t.string "schedule"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "graders_required", default: 1, null: false
    t.integer "graders_assigned", default: 0, null: false
    t.index ["course_id"], name: "index_sections_on_course_id"
    t.index ["semester_id"], name: "index_sections_on_semester_id"
  end

  create_table "semesters", force: :cascade do |t|
    t.string "name"
    t.date "start_date"
    t.date "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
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

  add_foreign_key "applications", "users"
  add_foreign_key "assignments", "sections"
  add_foreign_key "assignments", "users"
  add_foreign_key "course_preferences", "applications"
  add_foreign_key "course_preferences", "courses"
  add_foreign_key "recommendations", "courses"
  add_foreign_key "recommendations", "users", column: "instructor_id"
  add_foreign_key "recommendations", "users", column: "student_id"
  add_foreign_key "sections", "courses"
  add_foreign_key "sections", "semesters"
end
