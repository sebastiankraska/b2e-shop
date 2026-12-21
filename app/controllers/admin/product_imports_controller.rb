# The suppliers' imports, running ones first, as the AI's list_imports sees them.
class Admin::ProductImportsController < ApplicationController
  before_action :require_admin

  def index
    @imports = ProductImport.includes(file_attachment: :blob, product_changes: :product).by_status.limit(20)
  end
end
