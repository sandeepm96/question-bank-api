module Api
    module V1
      class AnswersController < BaseController
        before_action :authenticate_user!, only: %i[index show create update destroy]
        before_action :set_answer, only: %i[show update destroy]
        before_action :set_question, only: %i[index create]
        before_action :validate_answer_params, only: %i[create update]
  
        def index
          @answers = Answer.where(question_id: params[:question_id]).order_by(created_at: :desc).limit(20)
        end
  
        def show
        end
  
        def create
          @answer = Answer.new(answer_params.merge(author: current_user))
  
          if @answer.save
            render :show, status: :created
          else
            render json: { errors: @answer.errors.full_messages }, status: :unprocessable_entity
          end
        end
  
        def update
          if @answer.update(answer_params)
            render :show
          else
            render json: { errors: @answer.errors.full_messages }, status: :unprocessable_entity
          end
        end
  
        def destroy
          @answer.destroy
          head :no_content
        end
  
        private
  
        def set_answer
          @answer = Answer.find(params[:id])
          if @answer.nil?
            render json: { errors: [{message: 'Invalid answer'}] }, status: :unprocessable_entity
        end 
        end
  
        def answer_params
          params.permit(:text, :question_id)
        end

        def set_question
            return render json: { errors: [{ message: 'question_id is required' }] }, status: :unprocessable_entity if params[:question_id].blank?
            @question = Question.find(params[:question_id])
            if @question.nil?
                render json: { errors: [{ message: 'Invalid question' }] }, status: :unprocessable_entity
            end
        end

        def validate_answer_params
            if params[:text].blank? || params[:text].to_s.size > 500
              render json: { errors: [{ message: 'Answer text invalid or too long' }] }, status: :unprocessable_entity
            end
        end
      end
    end
  end
  
  