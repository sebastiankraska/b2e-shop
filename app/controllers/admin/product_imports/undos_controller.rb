# Undoing what an import changed, as the AI's undo_import does.
class Admin::ProductImports::UndosController < ApplicationController
  before_action :require_admin

  def create
    import = ProductImport.find(params[:product_import_id])
    import.undo! unless import.running?

    redirect_to admin_product_imports_path, notice: import.changes_summary
  end
end
