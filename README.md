# GraderHub - OSU Grader Portal

GraderHub is a comprehensive grader assignment and management system built with Ruby on Rails around the grader hiring process in The Ohio State University's Computer Science and Engineering department. It streamlines the process of matching approximately 60 student graders with appropriate courses each semester through an intelligent application and recommendation system.

![GraderHub Home Page](graderhub/pageEX/home_page_banner.png)
*Screenshot: GraderHub landing page with OSU branding*

---

## Table of Contents

- [Overview](#overview)
- [Quick Start](#quick-start)
- [Features](#features)
- [Technology Stack](#technology-stack)
- [System Requirements](#system-requirements)
- [Installation](#installation)
- [Running the Application](#running-the-application)
- [User Guide](#user-guide)
  - [Student Workflow](#student-workflow)
  - [Instructor Workflow](#instructor-workflow)
  - [Admin Workflow](#admin-workflow)
- [Database Management](#database-management)
- [External Integrations](#external-integrations)
- [Testing](#testing)
- [Project Structure](#project-structure)
- [Troubleshooting](#troubleshooting)
- [Support & Resources](#support--resources)
- [API Integration](#api-integration)
- [Future Enhancements](#future-enhancements)
- [License](#license)

---

## Quick Start

**Get GraderHub running in 3 steps:**

```bash
# 1. Navigate to the Rails app folder
cd graderhub

# 2. Install dependencies and setup database
bundle install
rails db:setup

# 3. Start the server
rails server
```

**Access the app:** http://localhost:3000

**Default Admin Login:**
- Email: `admin.1@osu.edu`
- Password: `AdminPassword123!`

**Default Student/Instructor Login:**
- Students: `student.1@osu.edu` through `student.5@osu.edu`
- Instructors: `instructor.1@osu.edu`, `instructor.2@osu.edu`
- Password: `Password123!` (for all)

---

## Overview

Each semester, the OSU CSE department hires around 60 student graders to assist with courses. GraderHub modernizes and automates this process by:

- **Centralizing Applications**: Students submit grading applications with course preferences, qualifications, and availability
- **Facilitating Recommendations**: Instructors can recommend specific students for their courses
- **Streamlining Administration**: Admins manage applications, assign graders to sections, and track staffing needs
- **Integrating External Data**: Real-time course data from OSU's API and student verification through OSU Directory

**Key Benefits:**
- Reduces administrative overhead in matching graders to courses
- Provides transparency in the application and selection process
- Maintains historical records of grader assignments
- Ensures proper course staffing through intelligent tracking

---

## Features

### Student Features

#### **Grading Applications**
![Student Application Form1](graderhub/pageEX/student_application_form1.png)
![Student Application Form2](graderhub/pageEX/student_application_form2.png)

- Submit applications for grading positions each semester
- Select up to 5 course preferences with ranking and interest levels
- Provide detailed qualifications and previous TA/grading experience
- Specify availability hours per week
- Include contact information and academic details (major, year, GPA)
- Track application status (pending, approved, rejected)
- Edit applications before instructor/admin review

**Student Information Integration:**
- Student ID validation
- Academic year (Freshman, Sophomore, Junior, Senior, Graduate)
- Major field of study
- OSU Directory verification for admins

#### **Application Management**
![Student Dashboard](graderhub/pageEX/student_dashboard.png)
- View all submitted applications in one place
- Filter applications by term and status
- See application history across semesters
- Receive notifications on application status changes

### Instructor Features

#### **Student Recommendations**
![Instructor Recommendation Form](graderhub/pageEX/instructor_recommendation.png)
- Recommend students for grading positions
- Two recommendation types:
  - **General Recommendation**: Recommend for any available position
  - **Specific Course Request**: Request student for a particular course and section
- Include detailed justification messages
- Attach recommendation to specific courses
- Track recommendation status

#### **Application Review**
![Instructor Application Review](graderhub/pageEX/instructor_review.png)
- View student applications filtered by course preferences
- See student qualifications and experience
- Access OSU Directory verification links
- Review student demographic information
- Consider recommendations alongside applications

### Admin Features

#### **Admin Dashboard**
![Admin Dashboard](graderhub/pageEX/admin_dashboard_overview.png)
- Comprehensive overview of system statistics:
  - Total applications (pending, approved, rejected)
  - Section staffing status
  - Recommendation counts
  - User statistics by role
- Quick access to all administrative functions
- Recent activity feed

####  **User Management**
![User Management](graderhub/pageEX/admin_user_management.png)
- Approve or reject user registrations
- Manage user roles (Student, Instructor, Admin)
- View user statistics:
  - Total students, instructors, admins
  - Pending approval count
- Edit user information and permissions
- Deactivate or reactivate accounts

**User Statistics Dashboard:**
- Count cards showing distribution by role
- Pending approvals section with quick actions
- User list with search and filter capabilities

#### **Section Staffing Management**
![Section Management](graderhub/pageEX/admin_section_staffing.png)
- Create and manage course sections
- Track grader requirements per section
- Assign graders to specific sections
- View section details:
  - Course information
  - Semester and schedule
  - Instructor assignments
  - Current grader count vs. required
- Bulk section creation and editing
- Integration with OSU course catalog

**Section Creation Modal:**
- Course selection dropdown (deduplicated)
- Section number entry
- Semester selection
- Schedule/meeting time input
- Graders required count

#### **Application Review System**
![Admin Application Review](graderhub/pageEX/admin_application_review.png)
- Review all student applications
- Filter by status, term, and course preferences
- Approve or reject applications with comments
- View complete application details:
  - Student demographics (major, year)
  - Course preferences with rankings
  - Qualifications and experience
  - Availability hours
  - GPA and contact information
- OSU Directory verification integration
- Batch processing capabilities

#### **OSU API Integration**
![Course Reload Interface](graderhub/pageEX/student_course_reload.png)
- Reload course catalog from OSU Class Search API (admin only)
- Select specific campus and term
- Real-time data synchronization
- Support for multiple campuses:
  - Columbus (main campus)
  - Regional campuses (Lima, Mansfield, Marion, Newark)
- Automatic section creation from API data

### Universal Features

#### **Authentication & Authorization**
![Login Page](graderhub/pageEX/login_placeholder.png)
- Secure authentication with Devise
- Role-based access control (Student, Instructor, Admin)
- Password reset functionality
- "Remember me" option
- Account approval workflow

#### **User Interface**
- Responsive Bootstrap 5 design
- OSU-branded theme with official colors
- Stadium banner on landing page
- Mobile-friendly navigation
- Consistent styling across all pages
- Intuitive form layouts with validation
- Real-time feedback and notifications

#### **Navigation**
- Role-specific navigation menus
- Quick access to relevant features
- Breadcrumb navigation
- Active page highlighting

---

## Technology Stack

- **Framework:** Ruby on Rails 7.2.2.2
- **Language:** Ruby 3.2.9
- **Database:** SQLite3 (Development), PostgreSQL (Production-ready)
- **Authentication:** Devise
- **Frontend:** 
  - Bootstrap 5
  - Hotwire/Turbo for dynamic updates
  - Stimulus.js for JavaScript interactions
- **API Integration:** HTTParty for OSU Class Search API
- **Pagination:** Kaminari
- **Testing:** Minitest

---

## System Requirements

- **Ruby:** 3.2.9 or higher
- **Rails:** 7.2.2.2
- **Bundler:** 2.x
- **Node.js:** 18.x or higher (for JavaScript assets)
- **SQLite3:** 3.x (Development)
- **Git:** For version control

### Windows-Specific Requirements
- Ruby installed with DevKit for native extensions
- SQLite3 configured with `force_ruby_platform: true`

---

## Installation

All commands below assume you are working from the Rails app folder:

```bash
cd graderhub
```

### 1. Install Ruby Gems

```bash
bundle install
```

### 2. Database Setup (Fresh Setup)

```bash
rails db:drop db:create db:migrate db:seed
```

This will create:
- A default admin user
- Sample course data
- Database schema with all necessary tables

---

## Running the Application

### Start the Rails Server

```bash
rails server
```

Or simply:

```bash
rails s
```

### Access the Application

Open your browser and navigate to:

```
http://localhost:3000/
```

### Default Admin Credentials

```
Email:    admin.1@osu.edu
Password: AdminPassword123!
```

⚠️ **Security Note:** Change the default admin password after first login in production environments.

---

## User Guide

### Student Workflow

#### Sign Up and Login

![Student Dashboard](graderhub/pageEX/student_signup.png)

1. Navigate to home page and click **"Sign Up"**
2. Fill in registration form with name, OSU email, password, and select "Student" role

#### Submit Grading Application

![Student Application Form1](graderhub/pageEX/student_application_form1.png)
![Student Application Form2](graderhub/pageEX/student_application_form2.png)
1. Navigate to **"Applications"** → **"New Application"**
2. Complete the form with:
   - **Personal Info:** Term, major, year, student ID, phone, GPA
   - **Availability:** Hours per week and schedule constraints
   - **Experience:** Previous TA/grading experience and qualifications
   - **Course Preferences:** Add up to 5 courses with rankings and interest levels
3. Submit application and track status (Pending, Approved, Rejected)

### Instructor Workflow

#### Submit Recommendations

![Instructor Recommendation Form](graderhub/pageEX/instructor_recommendation.png)

1. Navigate to **"Recommendations"** → **"New Recommendation"**
2. Select student and recommendation type (General or Specific Course)
3. Provide detailed justification message
4. Submit for admin consideration

#### Review Applications

![Instructor Application Review](graderhub/pageEX/instructor_review.png)

1. View student applications filtered by course preferences
2. Review student qualifications, experience, and availability
3. Use OSU Directory link to verify student information
4. Recommend strong candidates for your courses

### Admin Workflow

#### User Management

![Admin Dashboard](graderhub/pageEX/admin_dashboard_overview.png)

1. Navigate to **"Admin"** → **"User Management"**
2. Review pending user registrations
3. Approve or reject users after verifying OSU email addresses
4. Manage user roles and permissions

#### Section Staffing

![Section Management](graderhub/pageEX/admin_section_staffing.png)

1. Create course sections with details (course, section number, semester, schedule, graders needed)
2. View section list showing staffing status
3. Assign graders to understaffed sections
4. Track grader workload and section coverage

#### Application Review

![Admin Application Review](graderhub/pageEX/admin_application_review.png)

1. View and filter applications by status, term, and course
2. Review student demographics, qualifications, and preferences
3. Use OSU Directory verification for student information
4. Approve or reject applications.

#### Course Catalog Management

![Course Reload](graderhub/pageEX/admin_course_reload.png)

1. Reload courses from OSU Class Search API
2. Select campus and term
3. Sync course catalog with latest data



---

## External Integrations

### OSU Class Search API

GraderHub integrates with OSU's Class Search API to maintain up-to-date course information.

**API Details:**
- **Endpoint:** `https://content.osu.edu/v2/classes/search`
- **Service:** `app/services/osu_api_service.rb`
- **Features:** Admin-triggered reload, campus/term selection, automatic deduplication

**Supported Campuses:** Columbus, Lima, Mansfield, Marion, Newark

**Term Codes:**
| Code | Semester | Year |
|------|----------|------|
| 1258 | Autumn   | 2025 |
| 1254 | Summer   | 2025 |
| 1252 | Spring   | 2025 |

The last digit is the season (2 = Spring, 4 = Summer, 8 = Autumn) and the middle two digits are the year.

### OSU Directory Verification

Admins and instructors can verify student information through OSU's Find People directory:
- Direct link to OSU Directory with pre-filled email search
- Verify student name, email, and academic affiliation
- Integrated into application review workflow

---

## Database Management

### Database Schema

**Core Models:**
- **Users** - Student, Instructor, Admin accounts
- **Applications** - Student grading position applications
- **CoursePreferences** - Student course selections with rankings
- **Recommendations** - Instructor recommendations
- **Sections** - Course sections needing graders
- **Assignments** - Grader assignments to sections
- **Courses** - Course catalog from OSU API
- **Semesters** - Academic terms

**Relationships:**
```
User (Student)
  ├── has_many Applications
  ├── has_many Recommendations (as student)
  └── has_many Assignments

User (Instructor)
  ├── teaches_many Sections
  └── has_many Recommendations (as instructor)

Application
  ├── belongs_to User
  └── has_many CoursePreferences

Section
  ├── belongs_to Course
  ├── belongs_to Semester
  └── has_many Assignments
```

### Reset Database to Clean State

To completely reset your database:

```bash
rails db:drop db:create db:migrate db:seed
```

**This command will:**
1. Drop (delete) the existing database
2. Create a new empty database
3. Run all migrations to create tables
4. Seed with default data:
   - Default admin user (admin.1@osu.edu)
   - Sample students and instructors
   - Sample courses and sections
   - Sample applications and recommendations
   - Sample grader assignments

**Seed Data Includes:**
- 1 Admin user: `admin.1@osu.edu` / `AdminPassword123!`
- 2 Instructor users: `instructor.1@osu.edu`, `instructor.2@osu.edu` / `Password123!`
- 5 Student users: `student.1@osu.edu` through `student.5@osu.edu` / `Password123!`
- 3 CSE courses with sections
- 2 Semesters (Autumn 2025, Spring 2026)
- 3 Sample applications with course preferences
- 3 Instructor recommendations
- 3 Grader assignments

**Warning:** This deletes all existing data. Use with caution!

### Run Migrations Only

To update the database schema without losing data:

```bash
rails db:migrate
```

### Add Seed Data Only

To add sample/default data without resetting:

```bash
rails db:seed
```

### Check Migration Status

```bash
rails db:migrate:status
```

### Rollback Last Migration

```bash
rails db:rollback
```

---

## Testing

### Run All Tests

```bash
rails test
```

### Run Specific Test Types

```bash
# Model tests only
rails test test/models/

# Controller tests only
rails test test/controllers/

# System tests (end-to-end)
rails test:system
```

### Run Specific Test File

```bash
rails test test/models/user_test.rb
rails test test/controllers/courses_controller_test.rb
```

### Test Coverage

Tests are organized in the `test/` directory:
- `test/models/` - Model unit tests
- `test/controllers/` - Controller tests
- `test/integration/` - Integration tests
- `test/system/` - Browser-based end-to-end tests

---

## Project Structure

```
graderhub/
├── app/
│   ├── controllers/                 # Request handlers
│   │   ├── admin/                   # Admin namespace
│   │   │   ├── dashboard_controller.rb   # Admin dashboard
│   │   │   └── users_controller.rb       # User management
│   │   ├── application_controller.rb     # Base controller
│   │   ├── applications_controller.rb    # Student applications
│   │   ├── auth_controller.rb            # Custom auth
│   │   ├── courses_controller.rb         # Course catalog
│   │   ├── home_controller.rb            # Landing page
│   │   ├── passwords_controller.rb       # Password reset
│   │   ├── recommendations_controller.rb # Instructor recommendations
│   │   ├── registrations_controller.rb   # User registration
│   │   ├── sections_controller.rb        # Section management
│   │   └── sessions_controller.rb        # Authentication
│   │
│   ├── models/                      # Data models
│   │   ├── application.rb           # Grading applications
│   │   ├── assignment.rb            # Grader assignments
│   │   ├── course.rb                # Course catalog
│   │   ├── course_preference.rb     # Application preferences
│   │   ├── recommendation.rb        # Instructor recommendations
│   │   ├── section.rb               # Course sections
│   │   ├── semester.rb              # Academic terms
│   │   └── user.rb                  # User accounts (Student/Instructor/Admin)
│   │
│   ├── views/                       # HTML templates
│   │   ├── admin/                   # Admin interfaces
│   │   │   ├── dashboard/           # Admin dashboard views
│   │   │   └── users/               # User management views
│   │   ├── applications/            # Application CRUD views
│   │   ├── auth/                    # Authentication pages
│   │   ├── courses/                 # Course catalog views
│   │   ├── home/                    # Landing page
│   │   ├── recommendations/         # Recommendation views
│   │   ├── sections/                # Section views
│   │   └── layouts/                 # Page layouts & partials
│   │
│   ├── services/                    # Business logic layer
│   │   └── osu_api_service.rb       # OSU API integration
│   │
│   ├── helpers/                     # View helpers
│   │   ├── application_helper.rb
│   │   ├── auth_helper.rb
│   │   └── admin/
│   │
│   ├── javascript/                  # Frontend JavaScript
│   │   ├── application.js           # JS entry point
│   │   └── controllers/             # Stimulus.js controllers
│   │
│   └── assets/                      # Static assets
│       ├── stylesheets/
│       │   └── application.css      # Main stylesheet
│       └── images/                  # Image assets
│           ├── ohio-state.jpg       # OSU logo banner
│           └── theshoe.jpg          # Stadium image
│
├── config/                          # Application configuration
│   ├── routes.rb                    # URL routing
│   ├── database.yml                 # Database config
│   ├── application.rb               # App settings
│   ├── environments/                # Environment configs
│   │   ├── development.rb
│   │   ├── production.rb
│   │   └── test.rb
│   └── initializers/                # Initializers
│       ├── devise.rb                # Auth config
│       └── inflections.rb
│
├── db/                              # Database
│   ├── migrate/                     # Migrations
│   │   ├── 20251021000001_create_courses.rb
│   │   ├── 20251021235259_devise_create_users.rb
│   │   ├── 20251021235502_add_role_and_approval_to_users.rb
│   │   ├── 20251208180509_add_student_info_to_applications.rb
│   │   └── ... (other migrations)
│   ├── schema.rb                    # Current database schema
│   └── seeds.rb                     # Seed data for development
│
├── test/                            # Test suite
│   ├── controllers/                 # Controller tests
│   ├── models/                      # Model tests
│   ├── integration/                 # Integration tests
│   ├── system/                      # End-to-end tests
│   └── fixtures/                    # Test data
│
├── pageEX/                          # Screenshots for README
│   ├── home_page_banner.png
│   ├── admin_dashboard_overview.png
│   ├── student_application_form1.png
│   └── ... (other screenshots)
│
├── public/                          # Public static files
│   ├── 404.html
│   ├── 422.html
│   ├── 500.html
│   └── robots.txt
│
├── storage/                         # Active Storage files
├── tmp/                             # Temporary files
├── vendor/                          # Third-party code
├── Gemfile                          # Ruby gem dependencies
├── Gemfile.lock                     # Locked gem versions
├── Rakefile                         # Rake tasks
├── config.ru                        # Rack configuration
└── README.md                        # This file
```

### Key Directories Explained:

- **app/controllers/admin/** - Admin-specific controllers for dashboard and user management
- **app/models/** - ActiveRecord models representing database tables and business logic
- **app/services/** - Service objects for external API calls and complex business logic
- **db/migrate/** - Database migration files with timestamps
- **pageEX/** - Screenshot images referenced in documentation

---

## Troubleshooting

### Common Issues and Solutions

#### Database Issues

**Problem: SQLite3 database is locked**
```
Errno::EACCES: Permission denied @ apply2files
```

**Solution:**
1. Stop the Rails server (Ctrl+C)
2. Close any database browser tools
3. Kill any Ruby processes:
   ```powershell
   Get-Process -Name ruby -ErrorAction SilentlyContinue | Stop-Process -Force
   ```
4. Restart the Rails server

**Problem: Migration fails with "PendingMigrationError"**

**Solution:**
```bash
rails db:migrate
```
If migrations are out of sync:
```bash
rails db:migrate:reset
rails db:seed
```

**Problem: Foreign key constraint errors**

**Solution:**
Reset database completely:
```bash
rails db:drop db:create db:migrate db:seed
```
⚠️ **Warning:** This deletes all data!

---

#### Bundler & Gem Issues

**Problem: Bundle install fails on Windows**
```
An error occurred while installing sqlite3
```

**Solution:**
1. Ensure you have Ruby DevKit installed
2. Add to Gemfile:
   ```ruby
   gem 'sqlite3', '~> 1.4', force_ruby_platform: true
   ```
3. Run:
   ```bash
   bundle install
   ```

**Problem: Devise gem conflicts**

**Solution:**
```bash
bundle update devise
rails generate devise:install
```

**Problem: JavaScript/Asset compilation errors**

**Solution:**
```bash
# Clear asset cache
rails tmp:clear
rails assets:clobber
rails assets:precompile
```

---

#### Authentication & Session Issues

**Problem: Can't log in after approval**

**Solution:**
1. Verify user approval status in database:
   ```bash
   rails console
   User.find_by(email: 'your.email@osu.edu').approved?
   ```
2. If false, approve manually:
   ```ruby
   user = User.find_by(email: 'your.email@osu.edu')
   user.update(approved: true)
   ```

**Problem: "Invalid email or password" error**

**Solution:**
- Verify email format (must be @osu.edu)
- Check password requirements (min 6 characters)
- Try password reset functionality
- Ensure account is approved by admin

**Problem: Session expires immediately**

**Solution:**
Check `config/initializers/devise.rb`:
```ruby
config.timeout_in = 30.minutes
config.remember_for = 2.weeks
```

---

#### API Integration Issues

**Problem: OSU API course reload fails**
```
Connection timeout or 500 error
```

**Solution:**
1. Check internet connection
2. Verify API endpoint is accessible:
   ```
   https://content.osu.edu/v2/classes/search?q=cse&term=1258&campus=col
   ```
3. Try with different term/campus combination
4. Check for API rate limiting (wait 1-2 minutes)

**Problem: No courses loaded after API reload**

**Solution:**
1. Check term code is valid (e.g., 1258 for Autumn 2025)
2. Verify campus code (col, lim, man, mar, nwk)
3. Check Rails logs:
   ```bash
   tail -f log/development.log
   ```

---

#### Application & Form Issues

**Problem: Course preferences not saving**

**Solution:**
1. Check JavaScript console for errors (F12)
2. Verify all required fields are filled
3. Ensure at least 1 course preference added
4. Try refreshing page and resubmitting

**Problem: "Course not found" when creating preferences**

**Solution:**
1. Reload courses from OSU API first
2. Verify courses exist in database:
   ```bash
   rails console
   Course.count
   ```

**Problem: Section creation fails with duplicate errors**

**Solution:**
Duplicate section numbers for same course/semester:
```bash
rails console
Section.where(course_id: X, semester_id: Y, section_number: '001').destroy_all
```

---

#### Server & Performance Issues

**Problem: Server won't start**
```
Address already in use - bind(2)
```

**Solution:**
Port 3000 is already in use:
```powershell
# Find process using port 3000
Get-Process -Id (Get-NetTCPConnection -LocalPort 3000).OwningProcess

# Kill the process
Stop-Process -Id [PID] -Force
```

**Problem: Server extremely slow**

**Solution:**
1. Check database size and consider cleanup
2. Clear logs:
   ```bash
   rails log:clear
   ```
3. Restart server with clean cache:
   ```bash
   rails tmp:clear
   rails server
   ```

**Problem: High memory usage**

**Solution:**
1. Reduce log verbosity in `config/environments/development.rb`
2. Limit query result sizes (use pagination)
3. Close unused tabs/processes
4. Restart Rails server periodically

---

#### UI/UX Issues

**Problem: Bootstrap styles not loading**

**Solution:**
1. Check `app/assets/stylesheets/application.css` is linked
2. Restart server after asset changes
3. Clear browser cache (Ctrl+Shift+Del)

**Problem: Modal dialogs not appearing**

**Solution:**
1. Check browser console for JavaScript errors
2. Verify Bootstrap JS is loaded:
   ```html
   View page source → search for "bootstrap"
   ```
3. Clear browser cache and reload

**Problem: Images not displaying**

**Solution:**
1. Verify image exists in `app/assets/images/`
2. Use correct asset path helper:
   ```erb
   <%= asset_path('ohio-state.jpg') %>
   ```
3. Restart server after adding new images

---

#### Windows-Specific Issues

**Problem: Git line ending warnings**

**Solution:**
Configure Git for Windows:
```bash
git config --global core.autocrlf true
```

**Problem: Long path errors on Windows**

**Solution:**
Enable long paths:
```powershell
# Run as Administrator
New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "LongPathsEnabled" -Value 1 -PropertyType DWORD -Force
```

**Problem: PowerShell execution policy errors**

**Solution:**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

#### Testing Issues

**Problem: Tests fail with database errors**

**Solution:**
```bash
RAILS_ENV=test rails db:reset
rails test
```

**Problem: Fixtures not loading**

**Solution:**
1. Check fixture files in `test/fixtures/`
2. Ensure valid YAML syntax
3. Run with verbose output:
   ```bash
   rails test --verbose
   ```

---

### Getting Additional Help

**Check Logs:**
```bash
# Development logs
tail -f log/development.log

# Test logs
tail -f log/test.log
```

**Rails Console for Debugging:**
```bash
rails console
# Interactive Ruby session with full app context
```

**Database Console:**
```bash
rails dbconsole
# Direct SQLite3 access
```

**Useful Commands:**
```bash
# Show all routes
rails routes

# Check Rails version
rails --version

# Check Ruby version
ruby --version

# List all gems
bundle list

# Check for pending migrations
rails db:migrate:status
```

---

## Support & Resources

### Documentation
- [Ruby on Rails Guides](https://guides.rubyonrails.org/)
- [Devise Documentation](https://github.com/heartcombo/devise)
- [Bootstrap 5 Docs](https://getbootstrap.com/docs/5.0/)
- [SQLite Documentation](https://www.sqlite.org/docs.html)
- [Kaminari Pagination](https://github.com/kaminari/kaminari)

### Getting Help
- Create an issue on GitHub repository
- Refer to Rails documentation for technical questions
- Check Stack Overflow for common Rails issues
- Review Rails logs for error details

---

## API Integration

### OSU Class Search API

**Base URL:** `https://content.osu.edu/v2/classes/search`

**Parameters:**
- `q` - Search query (leave empty for all)
- `subject` - Department code (e.g., "cse", "math")
- `campus` - Campus code
- `term` - Term code (e.g., "1258" for Autumn 2025)

**Service Implementation:** `app/services/osu_api_service.rb`

**Example Request:**
```ruby
OsuApiService.fetch_cse_courses(campus: 'col', term: '1258')
```

---

## Future Enhancements

### Potential Features for Future Development:

1. **Email Notifications**
   - Application status change alerts
   - Assignment notifications
   - Deadline reminders

2. **Advanced Reporting**
   - Grader performance analytics
   - Course staffing history
   - Application trends over semesters

3. **Calendar Integration**
   - Grader schedule management
   - Conflict detection
   - Availability calendar

4. **Document Upload**
   - Resume/CV attachments
   - Transcript uploads
   - Reference letters

5. **Automated Matching**
   - AI-powered grader-course matching
   - Preference optimization algorithm
   - Workload balancing

6. **Mobile App**
   - Native iOS/Android applications
   - Push notifications
   - Offline application drafting

7. **Integration Enhancements**
   - Carmen Canvas LMS integration
   - BuckeyeLink employee system sync
   - Automatic grade submission

---

## License

Released under the [MIT License](LICENSE).

---

**Last Updated:** September 14, 2026  
**Rails Version:** 7.2.2.2  
**Ruby Version:** 3.2.9  
**Database:** SQLite3 (Development)
