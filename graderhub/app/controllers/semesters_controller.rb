class SemestersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_semester, only: [:show, :edit, :update, :destroy]

  def index
    @semesters = Semester.all
  end

  def show
  end

  def new
    @semester = Semester.new
  end

  def create
    @semester = Semester.new(semester_params)
    if @semester.save
      redirect_to semesters_path, notice: "Semester created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @semester.update(semester_params)
      redirect_to semester_path(@semester), notice: "Semester updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @semester.destroy
    redirect_to semesters_path, notice: "Semester deleted."
  end

  private

  def set_semester
    @semester = Semester.find(params[:id])
  end

  def semester_params
    params.require(:semester).permit(:name, :start_date, :end_date)
  end
end
