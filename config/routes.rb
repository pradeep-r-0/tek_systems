Rails.application.routes.draw do
  root "locations#search"
  post "locations/result", to: "locations#result"
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
