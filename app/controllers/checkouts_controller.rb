class CheckoutsController < ApplicationController
  def create
    order = Current.user.check_out
    redirect_to order, notice: "Danke! Deine Bestellung ist eingegangen."
  rescue ActiveRecord::RecordInvalid => invalid
    redirect_to cart_path, alert: invalid.record.errors.full_messages.to_sentence
  end
end
