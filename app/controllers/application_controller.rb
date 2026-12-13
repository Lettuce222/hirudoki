class ApplicationController < ActionController::Base
  default_form_builder Railsui::FormBuilder

  allow_browser versions: :modern

  stale_when_importmap_changes

  before_action :no_store
  before_action :authenticate_user!

  private

  def paginate(records, filters: {})
    @pagination = Pagination.new(records, page: pagination_params[:page], filters:)
    @pagination.records
  end

  def pagination_params
    params.permit(:page)
  end
end
