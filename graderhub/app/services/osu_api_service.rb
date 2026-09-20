# Required gem for making HTTP requests to external APIs
require 'httparty'

# OsuApiService - Service class for interacting with OSU Course Catalog API
# This service handles fetching course data from OSU's public API and converting
# it into Course records in our database
class OsuApiService
  # Include HTTParty module for HTTP request functionality
  include HTTParty
  
  # Set the base URI for all API requests to OSU's course catalog endpoint
  base_uri 'https://contenttest.osu.edu/v2/classes'
  
  # Class method to reload all courses from OSU API
  # This is called by admin users to refresh the course catalog
  # Parameters:
  #   campus: OSU campus code ('col' for Columbus, 'lim' for Lima, etc.)
  #   term: Academic term code ('1244' for Summer 2024, '1252' for Spring 2025, etc.)
  # Returns: Number of courses created
  def self.reload_courses(campus: 'col', term: '1258')
    # Fetch first: if the API is down or returns nothing, the current catalog stays intact
    courses_data = fetch_cse_courses(campus: campus, term: term)
    if courses_data.empty?
      raise "The OSU API returned no CSE courses for campus '#{campus}' and term '#{term}'. The existing catalog was kept."
    end

    errors = []
    courses_created = 0

    # Swap the catalog inside one transaction so a failure part way through rolls everything back
    ActiveRecord::Base.transaction do
      # Clear dependent records before courses to satisfy foreign key constraints
      Assignment.destroy_all
      Section.destroy_all
      CoursePreference.destroy_all
      Recommendation.where.not(course_id: nil).update_all(course_id: nil)
      Course.destroy_all

      courses_data.each do |course_data|
        create_course_from_api_data(course_data)
      rescue StandardError => e
        errors << "Error processing course: #{e.message}"
      end

      courses_created = Course.count
      if courses_created.zero?
        raise "None of the courses returned by the OSU API could be saved. The existing catalog was kept."
      end
    end

    Rails.logger.info "Successfully created #{courses_created} courses from API"
    Rails.logger.warn "Errors: #{errors.join(', ')}" if errors.any?

    courses_created
  end

  private

  # Private method to fetch CSE courses from OSU API with pagination
  # The API returns results in pages, so we need to loop through all pages
  # Parameters: campus and term as defined in reload_courses
  # Returns: Array of course data from API
  def self.fetch_cse_courses(campus: 'col', term: '1258')
    all_courses = []
    page = 1
    max_pages = 10 # Safety limit to prevent infinite loops
    
    # Loop through all pages of results until no more courses found
    loop do
      # Build query parameters for API request
      options = {
        query: {
          q: 'CSE',                   # Search for CSE courses
          client: 'class-search-ui',  # Required client identifier
          campus: campus,             # OSU campus (col, lim, etc.)
          p: page,                    # Current page number
          term: term                  # Academic term
        },
        timeout: 30 # 30 second timeout
      }
      
      begin
        # Make HTTP GET request to OSU API
        response = get('/search', options)
        # Check if API request was successful (status 200)
        unless response.success?
          error_msg = "API request failed with status: #{response.code}"
          Rails.logger.error error_msg
          raise error_msg
        end
        # Parse JSON response into Ruby hash
        data = response.parsed_response
        
        # Extract courses array from nested response structure
        # Use dig() for safe navigation through nested hash
        courses = data.dig('data', 'courses') || []
        
        # Filter to ensure we only get CSE courses (double-check API results)
        cse_courses = courses.select { |course| course.dig('subject') == 'CSE' }
    
        # API already filters by subject=cse, so we get CSE courses directly
        all_courses.concat(courses)
        
        # Check if there are more pages
        break if courses.empty? || page >= max_pages  # Safety limit prevents infinite loops
        # Move to next page for continued pagination
        page += 1
    
        # Raise error if API request fails - this will be caught by controller
      rescue Net::OpenTimeout, Net::ReadTimeout => e
        Rails.logger.error "API timeout on page #{page}: #{e.message}"
        break # Return what we have so far
      rescue StandardError => e
        Rails.logger.error "Error fetching courses on page #{page}: #{e.message}"
        raise
      end
    end

    # Return all collected courses from all pages
    Rails.logger.info "Fetched #{all_courses.count} courses from API across #{page} page(s)"
    all_courses
  end

  # Private method to create Course records from API data
  # Each course may have multiple sections, so we create separate Course records
  # for each section (this matches the existing database design)
  # Parameter: api_data - Hash containing course information from OSU API
  def self.create_course_from_api_data(api_data)
    # Extract course information from the API response structure
    course = api_data['course'] || {}
    
    # Validate required fields
    unless course['subject'] && course['catalogNumber'] && course['title']
      Rails.logger.warn "Skipping course with missing required fields: #{course.inspect}"
      return
    end
    
    # Extract basic course information
    course_attrs = {
      course_number: "#{course['subject']} #{course['catalogNumber']}",
      title: course['title'],
      description: course['description'],
      credits: parse_credits(course['maxUnits']),
      subject: course['subject'],
      catalog_number: course['catalogNumber'],
      term: course['term']
    }

    # Process sections if available
    sections = api_data['sections'] || []
    
    if sections.empty?
      Rails.logger.warn "No sections found for course: #{course_attrs[:course_number]}"
      return
    end
    
    # Create a Course record for each section
    sections.each do |section|
      # Start with basic course attributes
      section_attrs = course_attrs.dup
      
      # Add section-specific attributes
      section_attrs.merge!({
        class_number: section['classNumber'],         # Unique class identifier
        section: section['section'],                  # Section number (001, 002, etc.)
        instruction_mode: section['instructionMode'], # In-person, online, hybrid
        campus: section['campus'],                    # Campus location
        enrollment_total: section.dig('enrollmentTotal'),     # Current enrollment
        enrollment_capacity: section.dig('enrollmentCapacity'), # Max enrollment
        waitlist_total: section.dig('waitlistTotal'),         # Current waitlist
        waitlist_capacity: section.dig('waitlistCapacity')    # Max waitlist
      })

      # Process meeting times and location if available
      meetings = section['meetings'] || []
      if meetings.any?
        # Use first meeting time (courses typically have one primary meeting time)
        meeting = meetings.first
        section_attrs.merge!({
          start_time: meeting['startTime'],           # e.g., "09:10"
          end_time: meeting['endTime'],               # e.g., "10:05"
          days: format_days(meeting),                 # e.g., "MWF"
          location: format_location(meeting),         # Formatted room location
          instructor: format_instructors(meeting['instructors']) # Instructor name(s)
        })
      end

      # Create Course record with all attributes
      # Using create! to raise error if validation fails
      Course.create!(section_attrs)
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "Failed to create course: #{e.message}"
    raise
  end

  # Private method to parse credit hours from API string format
  # API may return formats like "3.0", "1.0-5.0", "Variable"
  # Parameter: credit_hours - String from API
  # Returns: Integer credit value or nil
  def self.parse_credits(credit_hours)
    return nil if credit_hours.blank?
    
    # Handle range formats like "1.0-5.0" by taking the first value
    # Convert to float first, then to integer to handle decimal formats
    credit_hours.to_s.split('-').first.to_f.to_i
  end

  # Private method to format location from API meeting data
  # Combines building name and room number into readable format
  # Parameter: meeting - Hash containing meeting location data
  # Returns: Formatted location string or nil
  def self.format_location(meeting)
    return nil unless meeting
    
    building = meeting['buildingDescription']  # e.g., "Dreese Labs"
    room = meeting['roomNumber']               # e.g., "264"
    
    # Join building and room with space, filtering out nil values
    [building, room].compact.join(' ')         # e.g., "Dreese Labs 264"
  end

  # Private method to format instructor names from API data
  # API may return multiple instructors for a single section
  # Parameter: instructors - Array of instructor hashes from API
  # Returns: Comma-separated string of instructor names or nil
  def self.format_days(meeting)
    return nil unless meeting
    
    days = []
    days << 'M' if meeting['monday']
    days << 'T' if meeting['tuesday']
    days << 'W' if meeting['wednesday']
    days << 'R' if meeting['thursday']
    days << 'F' if meeting['friday']
    days << 'Sa' if meeting['saturday']
    days << 'Su' if meeting['sunday']
    
    days.join('')
  end

  def self.format_instructors(instructors)
    return nil unless instructors&.any?
    
    # Extract displayName from each instructor hash and join with commas
    instructors.map { |instructor| instructor['displayName'] }.compact.join(', ')
  end
end