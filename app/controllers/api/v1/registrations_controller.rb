module Api
  module V1
    class RegistrationsController < Devise::RegistrationsController
      protect_from_forgery with: :null_session
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        if resource.persisted?
          token = request.env["warden-jwt_auth.token"]

          render json: {
            user: {
              id: resource.id.to_s,
              email: resource.email
            },
            token: token
          }, status: :created
        else
          render json: { errors: resource.errors.full_messages }, status: :unprocessable_entity
        end
      end
    end
  end
end

