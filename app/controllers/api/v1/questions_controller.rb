module Api
  module V1
    class QuestionsController < BaseController
      before_action :authenticate_user!, only: %i[index show create update destroy]
      before_action :set_question, only: %i[show update destroy]
      before_action :validate_question_params, only: %i[create update]

      def index
        @questions = Question.order_by(created_at: :desc).limit(20)
      end

      def show
      end

      def create
        puts params
        @question = Question.new(question_params.merge(author: current_user))

        if @question.save
          render :show, status: :created
        else
          render json: { errors: @question.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @question.update(question_params)
          render :show
        else
          render json: { errors: @question.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @question.destroy
        head :no_content
      end

      private

      def set_question
        @question = Question.find(params[:id])
        if @question.nil?
          render json: { errors: [{message: 'Invalid question'}] }, status: :unprocessable_entity
        end
      end

      def question_params
        params.permit(:title, :desc)
      end

      def validate_question_params
        if params[:title].blank? || params[:title].size > 200
          render json: { errors: [{message: 'Question title invalid or too long'}] }, status: :unprocessable_entity
        end

        if params[:desc].size > 500
          render json: { errors: [{message: 'Question description too long'}] }, status: :unprocessable_entity
        end
      end
    end
  end
end

