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
    source.split(/[\s._-]+/).reject(&:blank?).first(2).map { |part| part[0] }.join.upcase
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
