module SectionsHelper
  def section_label(section)
    "#{section.course.display_name} - Section #{section.section_number}"
  end
end
