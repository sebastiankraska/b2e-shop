class ProductsController < ApplicationController
  allow_unauthenticated_access only: %i[ index show ]
  before_action :require_admin, except: %i[ index show ]
  before_action :set_product, only: %i[ show edit update destroy ]
  before_action :keep_catalog_in_demo, only: %i[ create update destroy ]

  def index
    @products = Product.with_attached_images.search(params[:query]).in_category(params[:category]).order(:name)
  end

  def show
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to @product
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to @product
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path
    else
      redirect_to @product, alert: @product.errors.full_messages.to_sentence
    end
  end

  private
    def set_product
      @product = Product.find(params[:id])
    end

    # In the demo anyone can be the admin, so nobody may upload or change products there.
    def keep_catalog_in_demo
      redirect_to products_path, alert: "In der Demo lassen sich Produkte nicht speichern." if Rails.configuration.x.demo_logins
    end

    def product_params
      params.expect(product: [ :name, :category, :description, :price, :list_price, :inventory_count, images: [] ])
    end
end
