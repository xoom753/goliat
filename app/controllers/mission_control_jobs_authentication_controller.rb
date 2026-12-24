class MissionControlJobsAuthenticationController < ApplicationController
  before_action :authenticate_user!
  before_action :require_superadmin
end
