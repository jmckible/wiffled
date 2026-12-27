class ApplicationController < ActionController::Base
  rescue_from ActiveRecord::RecordNotFound, with: :not_archived

  private
    def not_archived
      render "welcome/not_archived", status: :not_found
    end
end
