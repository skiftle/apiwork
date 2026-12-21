# frozen_string_literal: true

module Apiwork
  module Contract
    class Object
      class Coercer
        PRIMITIVES = {
          boolean: lambda { |value|
            return value if [true, false].include?(value)
            return true if %w[true 1 yes].include?(value.to_s.downcase)
            return false if %w[false 0 no].include?(value.to_s.downcase)

            nil
          },
          date: lambda { |value|
            return value if value.is_a?(Date)

            Date.parse(value) if value.is_a?(String)
          },
          datetime: lambda { |value|
            return value if value.is_a?(Time) || value.is_a?(DateTime) || value.is_a?(ActiveSupport::TimeWithZone)

            Time.zone.parse(value) if value.is_a?(String)
          },
          decimal: lambda { |value|
            return value if value.is_a?(BigDecimal)

            BigDecimal(value.to_s) if value.is_a?(Numeric) || value.is_a?(String)
          },
          integer: lambda { |value|
            return value if value.is_a?(Integer)

            Integer(value) if value.is_a?(String) && value.match?(/\A-?\d+\z/)
          },
          number: lambda { |value|
            return value if value.is_a?(Float) || value.is_a?(Integer)
            return nil if value.is_a?(String) && value.blank?

            Float(value) if value.is_a?(String)
          },
          string: lambda { |value|
            return value if value.is_a?(String)

            value.to_s
          },
          time: lambda { |value|
            return value if value.is_a?(Time) || value.is_a?(DateTime) || value.is_a?(ActiveSupport::TimeWithZone)

            Time.zone.parse("2000-01-01T#{value}") if value.is_a?(String) && value.match?(/\A\d{2}:\d{2}(:\d{2})?\z/)
          },
          uuid: lambda { |value|
            return value if value.is_a?(String) && value.match?(/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)

            nil
          },
        }.freeze

        class << self
          def coerce(shape, hash)
            new(shape).coerce(hash)
          end
        end

        def initialize(shape)
          @shape = shape
          @type_cache = {}
        end

        def coerce(hash)
          return coerce_union(hash, @shape) if @shape.is_a?(Union)

          coerced = hash.dup

          @shape.params.each do |name, param_options|
            next unless coerced.key?(name)

            coerced[name] = coerce_value(coerced[name], param_options)
          end

          coerced
        end

        private

        def coerce_value(value, param_options)
          type = param_options[:type]
          return coerce_union(value, param_options[:union]) if type == :union
          return coerce_array(value, param_options) if type == :array && value.is_a?(Array)
          return coerce_record(value, param_options) if type == :record && value.is_a?(Hash)
          return Coercer.coerce(@shape.contract_class.normalize_shape(param_options[:shape]), value) if param_options[:shape] && value.is_a?(Hash)

          if value.is_a?(Hash) && type && !PRIMITIVES.key?(type)
            custom_shape = resolve_custom_shape(type)
            return Coercer.coerce(custom_shape, value) if custom_shape
          end

          coerced = coerce_primitive(value, type)
          coerced.nil? ? value : coerced
        end

        def coerce_array(array, param_options)
          custom_shape = nil
          of = param_options[:of]
          of_type = of&.type
          of_shape = of&.shape
          custom_shape = resolve_custom_shape(of_type) if of_type && !PRIMITIVES.key?(of_type)

          array.map do |item|
            if of_type == :union && item.is_a?(Hash)
              coerce_union(item, of_shape)
            elsif of_shape && item.is_a?(Hash)
              Coercer.coerce(@shape.contract_class.normalize_shape(of_shape), item)
            elsif of_type && PRIMITIVES.key?(of_type)
              coerced = coerce_primitive(item, of_type)
              coerced.nil? ? item : coerced
            elsif of_type == :array && item.is_a?(Array) && of&.inner
              coerce_array(item, { of: of.inner })
            elsif custom_shape && item.is_a?(Hash)
              Coercer.coerce(custom_shape, item)
            else
              item
            end
          end
        end

        def coerce_record(hash, param_options)
          of = param_options[:of]
          of_type = of&.type
          of_shape = of&.shape

          hash.transform_values do |item|
            if of_shape && item.is_a?(Hash)
              Coercer.coerce(@shape.contract_class.normalize_shape(of_shape), item)
            elsif of_type && PRIMITIVES.key?(of_type)
              coerced = coerce_primitive(item, of_type)
              coerced.nil? ? item : coerced
            else
              item
            end
          end
        end

        def coerce_union(value, union)
          if union.variants.any? { |variant| variant[:type] == :boolean }
            coerced = coerce_primitive(value, :boolean)
            return coerced unless coerced.nil?
          end

          discriminator = union.discriminator

          if discriminator && value.is_a?(Hash)
            discriminator_value = value[discriminator]
            matching_variant = union.variants.find do |variant|
              variant[:tag].to_s == discriminator_value.to_s
            end

            if matching_variant
              variant_shape = if matching_variant[:type] == :object && matching_variant[:shape]
                                @shape.contract_class.normalize_shape(matching_variant[:shape])
                              else
                                resolve_custom_shape(matching_variant[:type])
                              end
              return Coercer.coerce(variant_shape, value) if variant_shape
            end
          end

          union.variants.each do |variant|
            variant_type = variant[:type]
            variant_of = variant[:of]
            variant_of_type = variant_of&.type

            if variant_type == :array && value.is_a?(Array) && variant_of_type
              custom_shape = resolve_custom_shape(variant_of_type)
              if custom_shape
                return value.map do |item|
                  item.is_a?(Hash) ? Coercer.coerce(custom_shape, item) : item
                end
              end
            end

            next if discriminator

            if PRIMITIVES.key?(variant_type) && !value.is_a?(Hash) && !value.is_a?(Array)
              coerced = coerce_primitive(value, variant_type)
              return coerced unless coerced.nil?

              next
            end

            custom_shape = resolve_custom_shape(variant_type)
            next unless custom_shape

            return Coercer.coerce(custom_shape, value) if value.is_a?(Hash)
          end

          value
        end

        def coerce_primitive(value, type)
          return nil if value.nil?

          coercer = PRIMITIVES[type]
          return nil unless coercer

          begin
            coercer.call(value)
          rescue ArgumentError, TypeError
            nil
          end
        end

        def resolve_custom_shape(type_name)
          return @type_cache[type_name] if @type_cache.key?(type_name)

          type_definition = @shape.contract_class.resolve_custom_type(type_name)
          return @type_cache[type_name] = nil unless type_definition

          scope = type_definition.scope || @shape.contract_class

          @type_cache[type_name] = if type_definition.union? && type_definition.discriminator
                                     Union.new(scope, discriminator: type_definition.discriminator).tap do |union|
                                       union.variants.concat(type_definition.variants)
                                     end
                                   else
                                     Object.new(scope).tap do |type_shape|
                                       type_shape.copy_type_definition_params(type_definition, type_shape)
                                     end
                                   end
        end
      end
    end
  end
end
