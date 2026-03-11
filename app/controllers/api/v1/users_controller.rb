module Api
    module V1
      class AnswersController < BaseController
        before_action :authenticate_user!, only: %i[show update]
        before_action :set_user, only: %i[show update]
  
        def show
        end
  
        def update
          if @user.update(user_params)
            render :show
          else
            render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
          end
        end
  
        private
  
        def user_params
          params.require(:user).permit(:name, :designation, :team)
        end

        def set_user
            @user = User.find(params[:id])
        end

        def validate_user_params
            if params[:name].blank?
              render json: { errors: [{message: 'User name invalid'}] }, status: :unprocessable_entity
            end
        end
      end
    end
  end
  
  