Rails.application.routes.draw do
  root "migration_results#new"

  resources :migration_results, only: %i[index new create show]
  resources :patients, only: %i[index show]

  get "up" => "rails/health#show", as: :rails_health_check
end
