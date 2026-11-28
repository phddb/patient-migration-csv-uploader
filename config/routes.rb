Rails.application.routes.draw do
  root "migration_results#new"

  resources :migration_results, only: %i[index new create show]
  resources :patients, only: %i[index show]

  # Background job monitoring UI
  mount MissionControl::Jobs::Engine, at: "/jobs"
end
