Rails.application.routes.draw do
  devise_for :users
  resources :users, only: [ :index, :new, :create, :edit, :update, :destroy ]
  resources :legacy_course_file_parsers
  resources :legacy_files_parsers
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "dashboards#hello"
  mount MissionControl::Jobs::Engine, at: "/jobs"
  resource :import_legacy_files, only: [ :show, :create ] do
    member do
      get :parse
      put :update_parser
      post :import_records
      post :ignore_file
      post :remove_file
      post :update_dates
    end
  end
  resources :origin_people, only: [ :index, :show ] do
    collection do
      get :by_percentage
    end
  end
  resources :bateria_indicadores, only: [ :new, :create ]
  resources :person_ejes_resumenes, only: [
      :index,
      :new,
      :create,
      :edit,
      :update
    ]
  resources :export_person_ejes_resumenes, only: [] do
    member do
      get :cultural
      get :deportivo
      get :laboral
      get :educativo
      get :certificados
      get :certificados_educativo
      get :social
    end
  end
  resources :export_all_activities_person_ejes_resumenes, only: [] do
    member do
      get :all_activities
      get :all_certificates
    end
  end
  resources :activity_groups, only: [ :index ]
  resources :import_people, only: [ :new, :create ]
  resources :import_people_activities, only: [ :new, :create ]
  resources :import_legacy_people_activities, only: [ :new, :create ]
  resources :people_activities, only: :index
  resources :people_students, only: [ :index, :create, :update, :destroy ] do
    member do
      put :update_detalle
    end
  end
  resources :courses, only: [ :edit, :update, :destroy ] do
    collection do
      post :update_person_activity_cargo
    end
  end
  resources :extranjeros_presentes
  resources :legacy_people, only: [ :index, :show ] do
    collection do
      get :view_several
    end
  end
  resources :import_errors, only: :index
  resources :legacy_activities, only: [ :index, :update ]
  resources :legacy_activity_details, only: :index
  resources :legacy_activity_groups, only: [ :index, :update ]
  resources :legacy_person_activities, only: :index
  resources :extra_activities, only: [ :index, :create, :edit, :update, :destroy ] do
    member do
      put :update_name
      put :archive
      put :unarchive
    end
  end
  resources :export_extra_activities, only: [] do
    member do
      get :export
      get :autorizacion
      post :autorizacion
      post :autorizacion_docx
    end
  end
  resource :courses_by_month, only: [ :show ] do
    collection do
      get :export
    end
  end
  resources :presentes_pabellones, only: [ :index, :new, :create ]
  resources :person_pabellon_updates, only: [ :index, :new, :create, :update ] do
    collection do
      post :process_updates
      post :process_undefined
    end
  end
  resource :dashboard, only: [] do
    collection do
      get :people
      get :people_presente
      get :hello
    end
  end
  resources :user_logs, only: [ :index ]
  resources :user_visit_logs, only: [ :index ]

  resources :databases, only: [ :index, :create ] do
    collection do
      post :clear_dumps
    end
  end

  namespace :api do
    get :people
    get :legacy_people
  end

  # Option 3: Silence .well-known noise specifically
  # If you just want to stop Chrome DevTools probes from cluttering production logs, add a quick route returning 204 or 404 without raising an exception:
  get "/.well-known/*path", to: proc { [ 404, {}, [ "" ] ] }
end
