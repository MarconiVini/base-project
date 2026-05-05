module Admin
  class UsersController < BaseController
    before_action :set_user, only: [ :show, :edit, :update ]
    before_action :prevent_self_edit, only: [ :edit, :update ]

    def index
      @users = User.includes(:profile)
                   .by_email(params[:email])
                   .by_name(params[:name])
                   .by_role(params[:role])
                   .order(created_at: :desc)
                   .limit(100)
    end

    def show
    end

    def new
      @user = User.new
      @user.build_profile
    end

    def create
      @user = User.new(user_params)
      if @user.save
        redirect_to admin_user_path(@user), notice: "Cliente cadastrado com sucesso."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @user.update(user_params)
        redirect_to admin_user_path(@user), notice: "Cliente atualizado com sucesso."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def prevent_self_edit
      if @user == current_user
        redirect_to admin_users_path, alert: "Voce nao pode editar seu proprio perfil por esta via. Use as configuracoes de conta."
      end
    end

    def user_params
      permitted = [ :email, profile_attributes: [ :id, :name, :role ] ]
      permitted += [ :password, :password_confirmation ] if action_name == "create"
      params.require(:user).permit(permitted)
    end
  end
end
