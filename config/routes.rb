Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :announcements, only: %i[ index show ]
  resources :league_topics, only: %i[ index show ]
  resources :players, only: %i[ index new show ]
  resources :teams, only: %i[ index show ]
  resources :wiki_pages, only: %i[ index show ], path: "wiki", constraints: { id: /[^\/]+/ }

  scope "seasons/2007" do
    resources :games, only: %i[ index show ]
  end

  get "forum", to: "league_topics#index"
  get "login", to: "sessions#new"
  get "pictures", to: "pictures#index"
  get "standings", to: "standings#index"

  root "welcome#index"
end
