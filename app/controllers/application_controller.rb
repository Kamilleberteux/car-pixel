class ApplicationController < ActionController::Base
  include Authentication

  before_action :require_login
end
