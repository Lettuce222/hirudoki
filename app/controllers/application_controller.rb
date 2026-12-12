class ApplicationController < ActionController::Base
  default_form_builder Railsui::FormBuilder

  allow_browser versions: :modern

  stale_when_importmap_changes

  private

  def paginate(records, filters: {})
    @pagination = Pagination.new(records, page: pagination_params[:page], filters:)
    @pagination.records
  end

  def pagination_params
    params.permit(:page)
  end

  def require_user
    redirect_to root_path unless user_signed_in?
  end
end
