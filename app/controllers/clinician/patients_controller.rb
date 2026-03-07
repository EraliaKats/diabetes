module Clinician
  class PatientsController < BaseController
    def show
      @patient = User.role_patient.find(params[:id])
    end
  end
end

