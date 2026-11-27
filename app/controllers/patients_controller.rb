class PatientsController < ApplicationController
  def index
    @patients = Patient.includes(:patient_emails, :patient_phones).order(:last_name, :first_name)
  end

  def show
    @patient = Patient.includes(:patient_emails, :patient_phones, :patient_addresses).find(params[:id])
  end
end
