# Demo employees: every visitor who tries the shop gets an account of their own
# under a made-up name (config/demo_names.yml), so no two of them share a cart
# or see each other's orders.
module User::Demo
  extend ActiveSupport::Concern

  NAMES = YAML.load_file(Rails.root.join("config/demo_names.yml"))

  class_methods do
    # Nobody signs in with this address or password; the session cookie is enough.
    def create_demo_person!
      name = NAMES.sample
      create!(name:, email_address: "#{name.parameterize}-#{SecureRandom.hex(3)}@demo.nordfunk.example", password: SecureRandom.base58(24))
    end
  end
end
