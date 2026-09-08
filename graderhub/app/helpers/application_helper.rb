module ApplicationHelper
  # Format GPA to 2 decimal places
  def format_gpa(gpa)
    return 'N/A' unless gpa.present?
    sprintf('%.2f', gpa)
  end
end
