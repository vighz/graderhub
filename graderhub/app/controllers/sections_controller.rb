class SectionsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin, except: [:index, :show]
  before_action :set_course
  before_action :set_section, only: [:show, :edit, :update, :destroy]

  # GET /courses/:course_id/sections
  def index
    @sections = @course.sections
  end

  # GET /courses/:course_id/sections/:id
  def show
  end

  # GET /courses/:course_id/sections/new
  def new
    @section = @course.sections.build
  end

  # POST /courses/:course_id/sections
  def create
    @section = @course.sections.build(section_params)
    if @section.save
      redirect_to course_sections_path(@course), notice: "Section created!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /courses/:course_id/sections/:id/edit
  def edit
  end

  # PATCH/PUT /courses/:course_id/sections/:id
  def update
    if @section.update(section_params)
      redirect_to course_sections_path(@course), notice: "Section updated!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /courses/:course_id/sections/:id
  def destroy
    @section.destroy
    redirect_to course_sections_path(@course), notice: "Section deleted!"
  end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end

  def set_section
    @section = @course.sections.find(params[:id])
  end

  def section_params
    params.require(:section).permit(
      :semester_id,
      :section_number,
      :schedule
    )
  end
end
