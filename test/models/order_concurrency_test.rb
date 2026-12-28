require "test_helper"

# Real threads on real connections, so without the transaction each test usually runs in:
# the two requests must see each other's commit, as two Puma threads or workers do.
class OrderConcurrencyTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  test "many cancellations of one order at the same moment restock once" do
    order, product = orders(:first), products(:tshirt)
    stock = product.inventory_count
    start = Concurrent::CountDownLatch.new(1)

    results = 8.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          copy = Order.find(order.id)
          start.wait
          copy.move_to("cancelled")
        end
      end
    end.tap { start.count_down }.map(&:value)

    assert results.all?, "every request is told the order is cancelled"
    assert order.reload.cancelled?
    assert_equal stock + 2, product.reload.inventory_count
  end

  # The same cart sent twice: a double click on "Jetzt bestellen" without JavaScript, or two tabs.
  test "one cart checked out many times at the same moment becomes one order" do
    user, product = users(:one), products(:phone)
    stock = product.inventory_count
    start = Concurrent::CountDownLatch.new(1)

    results = 8.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          buyer = User.find(user.id)
          start.wait
          buyer.check_out
          :ordered
        rescue ActiveRecord::RecordInvalid
          :refused
        end
      end
    end.tap { start.count_down }.map(&:value)

    assert_equal 1, results.count(:ordered)
    assert_equal 7, results.count(:refused)
    assert_equal stock - 1, product.reload.inventory_count
  end

  # Two people want the last two phones. SQLite lets one write at a time; PostgreSQL needs the lock.
  test "the last devices are sold once" do
    product = products(:phone)
    buyers = [ users(:one), users(:two) ]
    buyers.each { |buyer| buyer.cart_items.find_or_initialize_by(product:).update!(quantity: 2) }
    start = Concurrent::CountDownLatch.new(1)

    results = buyers.map do |buyer|
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          start.wait
          User.find(buyer.id).check_out
          :ordered
        rescue ActiveRecord::RecordInvalid
          :refused
        end
      end
    end.tap { start.count_down }.map(&:value)

    assert_equal [ :ordered, :refused ], results.sort
    assert_equal 0, product.reload.inventory_count
  end
end
