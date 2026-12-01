# Stopping an import, as the AI's stop_import does.
class Admin::ProductImports::StopsController < ApplicationController
  before_action :require_admin

  def create
    import = ProductImport.find(params[:product_import_id])
    import.stop! if import.running?

    redirect_to admin_product_imports_path, notice: import.summary
  end
end
