module Admin
  class UsersController < ::ApplicationController
    before_action :authenticate_user!
    before_action :require_admin

    def index
      @pending_users = User.where(approved: false)
                          .where.not(role: :student)
                          .order(created_at: :desc)
      @all_users = User.order(created_at: :desc)
    end

    def approve
      @user = User.find(params[:id])
      if @user.update(approved: true)
        flash[:notice] = "#{@user.email} has been approved."
      else
        flash[:alert] = "Unable to approve user."
      end
      redirect_to admin_users_index_path
    end

    def reject
      @user = User.find(params[:id])
      email = @user.email
      @user.destroy
      flash[:notice] = "Request for #{email} has been rejected."
      redirect_to admin_users_index_path
    end
  end
end