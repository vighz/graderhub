class Semester < ApplicationRecord
  has_many :sections, dependent: :destroy  # A semester can have many sections
end
