class PwaController < ApplicationController
  skip_before_action :authenticate_user!

  def service_worker
    render template: "pwa/service_worker", layout: false, content_type: "application/javascript"
  end

  def manifest
    render template: "pwa/manifest", layout: false, content_type: "application/json"
  end
end
