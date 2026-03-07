module PatientSelection
  private

  def set_patient
    selected_id = params[:patient_id].presence || session[:patient_id]

    @patient =
      if selected_id.present?
        User.role_patient.find(selected_id)
      else
        User.role_patient.order(:id).first
      end

    session[:patient_id] = @patient&.id
  end

  def patients_for_picker
    User.role_patient.order(:name)
  end
end

