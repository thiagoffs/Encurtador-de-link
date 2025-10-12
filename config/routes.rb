# config/routes.rb

Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  get "links/index"
  get "links/create"
  get "links/redirect"
  # Esta é a linha que define sua página inicial.
  # Ela diz: "Quando alguém acessar a raiz do site, mostre a action 'index' do controller 'links'".
  root "links#index"

  resources :links, only: [:index, :create]

  get "/:short_code", to: "links#redirect", as: "short"
end