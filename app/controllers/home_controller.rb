class HomeController < ApplicationController
  allow_unauthenticated_access

  def show
    @products = Product.with_attached_images.where.not(list_price: nil).max_by(3, &:savings)
  end
end
