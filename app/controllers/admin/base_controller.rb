class Admin::BaseController < ApplicationController
  skip_before_action :authenticate_user!

  before_action :no_store
  before_action :authenticate_administrator!
end
