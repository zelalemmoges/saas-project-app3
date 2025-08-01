Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'users/registrations',
    sessions: 'users/sessions',
    passwords: 'users/passwords'
  }
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Homepage
  root "home#index"
  
  # Organization selection for employees
  get '/organization-selection', to: 'organization_selection#index', as: :organization_selection
  post '/organization-selection', to: 'organization_selection#create'
  
  # Organization management
  resources :organizations, only: [:new, :create, :show, :edit, :update] do
    member do
      patch :upgrade_plan
      patch :downgrade_plan
    end
    
    # User invitations
    resources :invitations, only: [:new, :create] do
      collection do
        post :direct_add
      end
    end
  end
  
  # Invitation acceptance (public routes)
  get '/invitations/:token/accept', to: 'invitations#accept', as: :accept_invitation
  post '/invitations/:token/accept', to: 'invitations#accept_invitation'
  
  # Projects (accessible to all authenticated users)
  resources :projects do
    # Project assignments
    resources :project_assignments, only: [:create, :destroy], path: 'assignments'
    
    # Artifacts within projects
    resources :artifacts, except: [:index]
  end
  
  # Artifact downloads (direct access)
  resources :artifacts, only: [] do
    member do
      get :download
    end
  end
  
  # Admin dashboard
  get '/admin', to: 'admin/dashboard#index'
  namespace :admin do
    resources :users, only: [:index, :show, :destroy]
    resources :projects, only: [:index, :show]
  end
  
  # Employee dashboard
  get '/dashboard', to: 'dashboard#index'
  
  # Plan comparison
  get '/plans', to: 'home#plans'
  
  # Plan upgrades
  get '/plan-upgrade', to: 'plan_upgrades#new', as: :new_plan_upgrade
  post '/plan-upgrade', to: 'plan_upgrades#create'
  
  # Debug routes (remove in production)
  get '/debug/users', to: 'home#debug_users' if Rails.env.development?
  get '/debug/organization', to: 'home#debug_organization' if Rails.env.development?
end
