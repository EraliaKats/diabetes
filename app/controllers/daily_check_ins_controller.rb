class DailyCheckInsController < ApplicationController
  before_action :set_patient

  def new
    @patients = User.role_patient.order(:name)
    @check_in = CheckIn.find_or_initialize_by(user: @patient, recorded_on: Date.current)
  end

  def create
    @patients = User.role_patient.order(:name)
    @check_in = CheckIn.find_or_initialize_by(user: @patient, recorded_on: Date.current)
    @check_in.assign_attributes(check_in_params)

    if @check_in.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.update(
            "daily_check_in",
            partial: "daily_check_ins/success",
            locals: { patient: @patient, check_in: @check_in }
          )
        end
        format.html do
          redirect_to daily_check_in_path(patient_id: @patient.id), notice: "Saved today's check-in."
        end
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.update(
            "daily_check_in",
            partial: "daily_check_ins/form",
            locals: { patient: @patient, check_in: @check_in }
          ), status: :unprocessable_entity
        end
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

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

  def check_in_params
    params.require(:check_in).permit(
      :glucose_mmol_l,
      :systolic_bp,
      :diastolic_bp,
      :weight_kg,
      :symptom_foot_numbness,
      :symptom_dizziness,
      :symptom_blurred_vision,
      :symptom_chest_pain,
      :symptom_shortness_of_breath,
      :notes
    )
  end
end
