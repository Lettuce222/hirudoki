class BentosController < ApplicationController
  before_action :require_user

  def show
    @bento = Bento.where(on_sale: true).find(params.expect(:id))
    @reviews = @bento.reviews.desc_by_created_at.load
  end
end
