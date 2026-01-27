Rails.application.routes.draw do
  post "/register", to: "authentication#register"
  post "/login", to: "authentication#login"

  resources :expenses do
    collection do
      get "summary"
    end
  end

  get "/health", to: proc { [200, {}, ["OK"]] }
end
