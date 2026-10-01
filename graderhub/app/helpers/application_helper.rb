module ApplicationHelper
  # Top navigation link with an icon and an active state
  def nav_item(label, path, icon:, active: false)
    tag.li(class: "nav-item") do
      link_to path, class: ["nav-link", ("active" if active)], aria: { current: (active ? "page" : nil) } do
        safe_join([tag.i(class: "bi bi-#{icon}", aria: { hidden: true }), label], " ")
      end
    end
  end

  # Two letter avatar text from a user's name, or from the email when no name is set
  def initials_for(user)
    source = user.name.presence || user.email.to_s.split("@").first.to_s
    parts = source.split(/[\s._-]+/).reject { |part| part.blank? || part.match?(/\A(dr|prof|mr|mrs|ms|mx)\z/i) }
    parts.first(2).map { |part| part[0] }.join.upcase
  end

  # Status pill with an icon so the state is not conveyed by color alone
  def status_badge(status, label: nil)
    tone, icon = {
      "pending" => %w[warning hourglass-split],
      "approved" => %w[success check-circle],
      "rejected" => %w[danger x-circle]
    }.fetch(status.to_s, %w[secondary circle])
    tag.span(class: "badge bg-#{tone} gh-status") do
      safe_join([tag.i(class: "bi bi-#{icon}", aria: { hidden: true }), label || status.to_s.titleize], " ")
    end
  end

  # Grouped entries for the Ctrl/Cmd+K command palette, filtered by role
  def palette_groups
    pages = [{ label: "Home", icon: "house", href: root_path }, { label: "Course catalog", icon: "journal-text", href: courses_path, keywords: "classes browse" }]
    actions = [{ label: "Toggle light or dark theme", icon: "circle-half", command: "theme", keywords: "dark mode light appearance" }]

    if user_signed_in?
      pages << { label: (current_user.student? ? "My applications" : "Applications"), icon: "file-earmark-text", href: applications_path }
      if current_user.student?
        actions.unshift({ label: "Start a new application", icon: "plus-lg", href: new_application_path, keywords: "apply grade" })
      end
      if current_user.instructor? || current_user.admin?
        pages << { label: "Pending applications", icon: "hourglass-split", href: applications_path(status: "pending"), keywords: "review queue" }
        pages << { label: "Recommendations", icon: "hand-thumbs-up", href: recommendations_path }
        actions.unshift({ label: "Recommend a student", icon: "person-check", href: new_recommendation_path, keywords: "endorse" })
      end
      if current_user.admin?
        pages << { label: "Admin dashboard", icon: "speedometer2", href: admin_dashboard_path, keywords: "overview staffing kpi" }
        pages << { label: "User approvals", icon: "people", href: admin_users_index_path, keywords: "accounts users approve" }
        actions << { label: "Add a course", icon: "journal-plus", href: new_course_path }
      end
      actions << { label: "Change password", icon: "key", href: edit_user_registration_path, keywords: "account security" }
    else
      actions.unshift({ label: "Log in", icon: "box-arrow-in-right", href: new_user_session_path, keywords: "sign in" },
                      { label: "Create an account", icon: "person-plus", href: new_user_registration_path, keywords: "sign up register" })
    end

    courses = Course.where(subject: "CSE").group(:course_number, :title).order(:course_number)
                    .pluck(Arel.sql("MIN(id)"), :course_number, :title)
                    .map { |id, number, title| { label: title, hint: number, icon: "journal", href: course_path(id), keywords: number } }

    { "Pages" => pages, "Actions" => actions, "Courses" => courses }.reject { |_, items| items.empty? }
  end

  def role_badge(user)
    tone = { "admin" => "primary", "instructor" => "info" }.fetch(user.role.to_s, "secondary")
    tag.span(user.role.to_s.titleize, class: "badge bg-#{tone}")
  end

  # Instructor and admin accounts waiting for approval (shown as a badge in the admin menu)
  def pending_approval_count
    @pending_approval_count ||= User.where(approved: false).where.not(role: :student).count
  end

  # Format GPA to 2 decimal places
  def format_gpa(gpa)
    return 'N/A' unless gpa.present?
    sprintf('%.2f', gpa)
  end
end
