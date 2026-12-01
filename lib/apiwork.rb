# frozen_string_literal: true

require 'zeitwerk'
require_relative 'apiwork/version'

module Apiwork
  # @api public
  # Sentinel for an unset value. Distinguishes from explicit `nil`.
  UNSET = Object.new.freeze

  class << self
    def call(env)
      routes.call(env)
    end

    def prepare!
      API.clear!
      Adapter.clear!
      ErrorCode.clear!
      Export.clear!
      Adapter.register_defaults!
      ErrorCode.register_defaults!
      Export.register_defaults!
      load_api_definitions!
      @representations_eager_loaded = false
    end

    def eager_load_representations!
      return if @representations_eager_loaded

      Rails.autoloaders.main.eager_load_dir(Rails.root.join('app/representations'))
      @representations_eager_loaded = true
    end

    private

    def routes
      return draw_routes if Rails.env.development?

      @routes ||= draw_routes
    end

    def draw_routes
      API::Router.draw
    end

    def load_api_definitions!
      Dir[Rails.root.join('config/apis/**/*.rb')].sort.each(&method(:load))
    end
  end
end

loader = Zeitwerk::Loader.for_gem

loader.inflector.inflect(
  'api' => 'API',
  'api_builder' => 'APIBuilder',
  'api_serializer' => 'APISerializer',
  'json_pointer' => 'JSONPointer',
  'json' => 'JSON',
  'open_api' => 'OpenAPI',
  'type_script_mapper' => 'TypeScriptMapper',
  'uuid' => 'UUID',
)

loader.ignore("#{__dir__}/rubocop")
loader.ignore("#{__dir__}/generators")

loader.setup

require_relative 'apiwork/engine' if defined?(Rails::Engine)
