class ApplicationController < ActionController::Base
  include AhoyTrackable

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :restrict_clients!
  before_action :set_zrok_interstitial_cookie!

  private

  def set_zrok_interstitial_cookie!
    cookies[:zrok_interstitial] = { value: "1" }
  end

  def restrict_clients!
    unless permitted_clients.include?(request.remote_ip)
      Rails.logger.info "== Denied remote ip: #{request.remote_ip}"
      ahoy.track("denied_client", ip: request.remote_ip)
      render plain: "", status: :service_unavailable
    end
  end

  def permitted_clients
    @@permitted_clients ||= Rails.application.config_for(:clients)[:permitted_clients]
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "Solo los administradores pueden acceder a esta sección."
    end
  end

  def require_superadmin
    require_admin
  end
end
