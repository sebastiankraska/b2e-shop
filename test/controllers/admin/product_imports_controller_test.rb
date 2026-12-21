require "test_helper"

class Admin::ProductImportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    sign_in_as users(:admin)
    @import = ProductImport.start!(file_fixture("lieferant.csv"))
  end

  test "shows the imports as the AI sees them, and stops a running one" do
    get admin_product_imports_path
    assert_select ".test-run p", @import.summary

    post admin_product_import_stop_path(@import)
    assert_redirected_to admin_product_imports_path
    assert @import.reload.stopped?
  end

  test "shows what an import changed, and undoes it" do
    @import.stop!
    import = ProductImport.receive(file_fixture("teurer.csv")).tap(&:read_now)

    get admin_product_imports_path
    assert_select ".test-run", /Import #{import.id} hat 1 Wert geändert.*Fairphone 6\s*Mitarbeiterpreis\s*449,00 €\s*529,00 €\s*529,00 €\s*gilt/m

    post admin_product_import_undo_path(import)
    assert_equal "Import #{import.id} hat 1 Wert geändert. Davon gelten jetzt noch: keiner.", flash[:notice]
    assert_equal 449, products(:phone).reload.price
  end
end
