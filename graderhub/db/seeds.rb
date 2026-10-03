# Clear existing data (optional - remove if you want to keep data)
puts "Cleaning up existing data..."

# Delete in correct order to avoid foreign key constraints
Assignment.destroy_all
Recommendation.destroy_all
CoursePreference.destroy_all
Application.destroy_all
Section.destroy_all
Semester.destroy_all
Course.destroy_all
User.destroy_all

# Create default admin account
puts "\n✓ Creating default admin account..."

admin = User.new(
  email: 'admin.1@osu.edu',
  password: 'AdminPassword123!',
  password_confirmation: 'AdminPassword123!',
  name: 'Admin User',
  role: :admin,
  approved: true
)

admin.save!(validate: false)

puts "✓ Default admin created successfully!"

# Create sample users
puts "\n✓ Creating sample users..."

instructor1 = User.create!(
  email: 'instructor.1@osu.edu',
  password: 'Password123!',
  name: 'Dr. Sarah Johnson',
  role: :instructor,
  approved: true
)

instructor2 = User.create!(
  email: 'instructor.2@osu.edu',
  password: 'Password123!',
  name: 'Prof. Michael Chen',
  role: :instructor,
  approved: true
)

students = []
student_names = ['Maya Patel', 'Ethan Brooks', 'Sofia Nguyen', 'Liam Carter', 'Ava Thompson']
5.times do |i|
  students << User.create!(
    email: "student.#{i+1}@osu.edu",
    password: 'Password123!',
    name: student_names[i],
    role: :student,
    approved: true
  )
end

puts "✓ Created #{students.count} students and 2 instructors"

# Create sample courses
puts "\n✓ Creating sample courses..."

course1 = Course.create!(
  course_number: 'CSE-3901',
  title: 'Web Application Development',
  subject: 'CSE',
  catalog_number: '3901',
  credits: 3,
  description: 'Introduction to web application development'
)

course2 = Course.create!(
  course_number: 'CSE-3902',
  title: 'Software Engineering',
  subject: 'CSE',
  catalog_number: '3902',
  credits: 3,
  description: 'Software engineering principles and practices'
)

course3 = Course.create!(
  course_number: 'CSE-2221',
  title: 'Software Components',
  subject: 'CSE',
  catalog_number: '2221',
  credits: 4,
  description: 'Software components and data structures'
)

puts "✓ Created 3 courses"

# Create semesters
puts "\n✓ Creating semesters..."

fall_2024 = Semester.create!(
  name: 'Fall 2024',
  start_date: Date.new(2024, 8, 26),
  end_date: Date.new(2024, 12, 13)
)

spring_2025 = Semester.create!(
  name: 'Spring 2025',
  start_date: Date.new(2025, 1, 13),
  end_date: Date.new(2025, 5, 2)
)

puts "✓ Created 2 semesters"

# Create sections
puts "\n✓ Creating sections..."

sections = [
  Section.create!(
    course: course1,
    semester: spring_2025,
    section_number: '001',
    schedule: 'MWF 10:20-11:15',
    graders_required: 2,
    graders_assigned: 1
  ),
  Section.create!(
    course: course1,
    semester: spring_2025,
    section_number: '002',
    schedule: 'MWF 11:30-12:25',
    graders_required: 2,
    graders_assigned: 0
  ),
  Section.create!(
    course: course2,
    semester: spring_2025,
    section_number: '001',
    schedule: 'TR 2:20-3:40',
    graders_required: 1,
    graders_assigned: 1
  ),
  Section.create!(
    course: course3,
    semester: spring_2025,
    section_number: '001',
    schedule: 'MWF 9:10-10:05',
    graders_required: 3,
    graders_assigned: 1
  ),
  Section.create!(
    course: course3,
    semester: spring_2025,
    section_number: '002',
    schedule: 'TR 12:40-2:00',
    graders_required: 2,
    graders_assigned: 0
  )
]

puts "✓ Created #{sections.count} sections"

# Create sample applications
puts "\n✓ Creating sample applications..."

app1 = Application.create!(
  user: students[0],
  term: '1252',
  status: 'pending',
  available_hours: 20,
  gpa: 3.85,
  previous_experience: 'Worked as TA for CSE 2221',
  qualifications: 'Strong programming skills in Java and Ruby',
  major: 'Computer Science',
  year: 'Junior',
  student_id: '987654321'
)

CoursePreference.create!(application: app1, course: course1, preference_rank: 1, interest_level: 'high')
CoursePreference.create!(application: app1, course: course2, preference_rank: 2, interest_level: 'medium')

app2 = Application.create!(
  user: students[1],
  term: '1252',
  status: 'approved',
  available_hours: 15,
  gpa: 3.92,
  previous_experience: 'Previous grader for CSE 2221',
  qualifications: 'Excellent communication skills',
  major: 'Data Analytics',
  year: 'Senior',
  student_id: '876543210'
)
app3 = Application.create!(
  user: students[2],
  term: '1252',
  status: 'pending',
  available_hours: 10,
  gpa: 3.45,
  previous_experience: 'None',
  qualifications: 'Eager to learn and help students',
  major: 'Software Engineering',
  year: 'Sophomore',
  student_id: '765432109'
)

CoursePreference.create!(application: app3, course: course1, preference_rank: 1, interest_level: 'medium')

puts "✓ Created 3 applications"

# Create sample recommendations
puts "\n✓ Creating sample recommendations..."

Recommendation.create!(
  instructor: instructor1,
  student: students[0],
  course: course1,
  recommendation_type: :specific_request,
  section: '001',
  message: 'Excellent student, highly recommended for grading position. Has demonstrated exceptional understanding of web development concepts.',
  semester: 'Spring 2025',
  status: :pending
)

Recommendation.create!(
  instructor: instructor2,
  student: students[1],
  course: course3,
  recommendation_type: :general_endorsement,
  message: 'Strong technical skills and good work ethic. Would be an asset to any teaching team.',
  semester: 'Spring 2025',
  status: :active
)

Recommendation.create!(
  instructor: instructor1,
  student: students[2],
  course: course2,
  recommendation_type: :specific_request,
  section: '001',
  message: 'This student has shown great improvement and dedication. Recommended for grader position.',
  semester: 'Spring 2025',
  status: :pending
)

puts "✓ Created 3 recommendations"

# Create sample assignments
puts "\n✓ Creating sample grader assignments..."

Assignment.create!(
  section: sections[0],
  user: students[1],
  status: 'assigned',
  notes: 'Assigned based on instructor recommendation'
)

Assignment.create!(
  section: sections[2],
  user: students[0],
  status: 'active'
)

Assignment.create!(
  section: sections[3],
  user: students[1],
  status: 'assigned'
)

puts "✓ Created 3 assignments"

puts "\n=================================="
puts "✓ Seed data created successfully!"
puts "=================================="
puts "Admin: admin.1@osu.edu / AdminPassword123!"
puts "Instructors: instructor.1@osu.edu, instructor.2@osu.edu / Password123!"
puts "Students: student.1@osu.edu through student.5@osu.edu / Password123!"
puts "=================================="