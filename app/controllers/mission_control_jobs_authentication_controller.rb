class MissionControlJobsAuthenticationController < ApplicationController
  before_action :authenticate_user!
end
