require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Store
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets middleware tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = "Berlin"
    config.i18n.default_locale = :de
    config.i18n.available_locales = [ :de ]

    # Serve images through the app with one stable, cacheable address instead of a redirect.
    config.active_storage.resolve_model_to_route = :rails_storage_proxy

    # One-tap logins with the demo accounts. Off unless an environment turns them on.
    config.x.demo_logins = false
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
