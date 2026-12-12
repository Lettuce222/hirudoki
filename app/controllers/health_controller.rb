class HealthController < Rails::HealthController
  def show
    if DatabaseHealthCheck.healthy?
      super
    else
      render plain: "Service unavailable", status: :service_unavailable
    end
  end
end
