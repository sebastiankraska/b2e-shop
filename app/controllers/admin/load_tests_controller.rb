# Load tests, as the AI's run_load_test and load_test_result see them. Here only
# with presets; any other setting within the limits is for the agent.
class Admin::LoadTestsController < ApplicationController
  before_action :require_admin

  def index
    @load_tests = LoadTest.latest_first.limit(20)
  end

  def create
    load_test = LoadTest.new(LoadTest::PRESETS.fetch(params[:preset]))

    if load_test.save
      redirect_to admin_load_tests_path, notice: load_test.summary
    else
      redirect_to admin_load_tests_path, alert: load_test.errors.full_messages.to_sentence
    end
  end
end
