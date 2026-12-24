class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_user, only: [ :edit, :update, :destroy ]

  def index
    @users = User.order(:username)
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(create_user_params)
    @user.admin = false
    @user.admin = true if create_admin? && current_user.admin?
    if @user.save
      redirect_to users_path, notice: "Usuario creado."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    password = update_user_params[:password]
    if password.blank?
      @user.errors.add(:password, "no puede estar en blanco")
      return render :edit, status: :unprocessable_content
    end

    @user.admin = create_admin? && current_user.admin? if params[:user]&.key?(:create_admin)

    if @user.update(update_user_params)
      redirect_to users_path, notice: "Usuario actualizado."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @user == current_user
      redirect_to users_path, alert: "No puedes eliminar tu propio usuario mientras tienes la sesión activa."
    else
      @user.destroy!
      redirect_to users_path, notice: "Usuario eliminado."
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def create_user_params
    params.require(:user).permit(:username, :password, :password_confirmation)
  end

  def create_admin?
    ActiveModel::Type::Boolean.new.cast(params[:user][:create_admin])
  end

  def update_user_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
