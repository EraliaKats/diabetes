Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  get "daily-check-in" => "daily_check_ins#new", as: :daily_check_in
  post "daily-check-in" => "daily_check_ins#create"

  get "scheduling-hub" => "scheduling_hub#show", as: :scheduling_hub
  get "book-early-appointment" => "bookings#early", as: :book_early_appointment

  namespace :clinician do
    get "/" => "dashboard#show", as: :dashboard
    post "run-triage" => "dashboard#run_triage", as: :run_triage

    resources :patients, only: [ :show ]

    resources :triage_alerts, only: [] do
      member do
        post :offer_earlier_slot
        post :cancel_next_appointment
        post :resolve
        post :dismiss
      end
    end
  end

  root "daily_check_ins#new"
end
