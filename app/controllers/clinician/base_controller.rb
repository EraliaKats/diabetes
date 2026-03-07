module Clinician
  class BaseController < ApplicationController
    before_action :set_clinician
    before_action :ensure_clinician!

    private

    def set_clinician
      selected_id = params[:clinician_id].presence || session[:clinician_id]

      @clinician =
        if selected_id.present?
          User.role_clinician.find(selected_id)
        else
          User.role_clinician.order(:id).first
        end

      session[:clinician_id] = @clinician&.id
      @clinicians = User.role_clinician.order(:name)
    end

    def ensure_clinician!
      head :forbidden unless @clinician
    end
  end
end
