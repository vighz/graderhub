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

    # Only pending staff sign ups can be rejected; this never deletes active accounts
    def reject
      @user = User.find(params[:id])
      if @user.approved? || @user == current_user
        flash[:alert] = "Only pending account requests can be rejected."
      else
        email = @user.email
        @user.destroy
        flash[:notice] = "Request for #{email} has been rejected."
      end
      redirect_to admin_users_index_path
    end
  end
end