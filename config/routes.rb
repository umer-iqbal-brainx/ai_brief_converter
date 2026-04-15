Rails.application.routes.draw do
  resources :briefs do
    member do
      post :analyze
      post :clarify
      post :finalize
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker.js" => proc { |env| [200, { 'Content-Type' => 'application/javascript' }, [File.read(Rails.root.join("public", "service-worker.js"))]] }, as: :service_worker

  # Defines the root path route ("/")
  root "briefs#new"
end
