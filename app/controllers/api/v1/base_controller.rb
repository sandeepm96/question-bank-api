module Api
  module V1
    class BaseController < ActionController::API
      include ActionController::Cookies
      include ActionController::MimeResponds
      include ActionController::ImplicitRender

      include Devise::Controllers::Helpers

      respond_to :json
    end
  end
end

