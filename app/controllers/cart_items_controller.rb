class CartItemsController < ApplicationController
  before_action :set_cart_item, only: %i[ update destroy ]

  def create
    Current.user.add_to_cart Product.find(params[:product_id])
    redirect_to cart_path, notice: "Liegt im Warenkorb."
  end

  def update
    @cart_item.update!(params.expect(cart_item: [ :quantity ]))
    redirect_to cart_path
  end

  def destroy
    @cart_item.destroy
    redirect_to cart_path
  end

  private
    def set_cart_item
      @cart_item = Current.user.cart_items.find(params[:id])
    end
end
