Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # =========================================================================
  # ActiveDataSource Demo Routes
  # =========================================================================

  concern :datasource do
    collection do
      get  :schema
      get  :statistics
      get  :export
      post :bulk_update
      delete :bulk_delete
    end
  end

  resources :users,         concerns: :datasource
  resources :organizations, concerns: :datasource
  resources :projects,      concerns: :datasource
  resources :tasks,         concerns: :datasource

  root "users#index"
end

