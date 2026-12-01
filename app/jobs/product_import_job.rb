class ProductImportJob < ApplicationJob
  def perform(import) = import.read_now
end
