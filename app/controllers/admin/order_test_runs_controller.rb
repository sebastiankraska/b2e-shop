# The order test, as the AI's run_order_test sees it: start one, and see the last ones.
class Admin::OrderTestRunsController < ApplicationController
  before_action :require_admin

  def index
    @runs = OrderTestRun.latest_first.limit(20)
  end

  def create
    run = OrderTestRun.perform!
    redirect_to admin_order_test_runs_path, (run.state == "passed" ? :notice : :alert) => run.summary
  end
end
