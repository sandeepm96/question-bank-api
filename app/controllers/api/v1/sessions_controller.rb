module Api
  module V1
    class SessionsController < Devise::SessionsController
      protect_from_forgery with: :null_session
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        token = request.env["warden-jwt_auth.token"]

        render json: {
          user: {
            id: resource.id.to_s,
            email: resource.email
          },
          token: token
        }, status: :ok
      end

      def respond_to_on_destroy(*)
        head :no_content
      end
    end
  end
end

