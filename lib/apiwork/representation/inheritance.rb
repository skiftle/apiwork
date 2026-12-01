# frozen_string_literal: true

module Apiwork
  module Representation
    # @api public
    # Tracks STI subclass representations for a base representation.
    #
    # Created automatically when a representation's model uses STI.
    # Provides resolution of records to their correct subclass representation.
    #
    # @example
    #   ClientRepresentation.inheritance.column # => :type
    #   ClientRepresentation.inheritance.subclasses # => [PersonClientRepresentation, ...]
    #   ClientRepresentation.inheritance.resolve(record) # => PersonClientRepresentation
    class Inheritance
      # @!attribute [r] base_class
      #   @api public
      #   The base class for this inheritance.
      #
      #   @return [Class<Representation::Base>]
      attr_reader :base_class

      def initialize(base_class)
        @base_class = base_class
        @subclasses = []
      end

      # @api public
      # The column for this inheritance.
      #
      # @return [Symbol]
      def column
        @base_class.model_class.inheritance_column.to_sym
      end

      # @api public
      # Resolves a record to its subclass representation.
      #
      # @param record [ActiveRecord::Base]
      #   The record to resolve.
      # @return [Class<Representation::Base>, nil]
      def resolve(record)
        type_value = record.public_send(column)
        subclasses.find { |klass| klass.model_class.sti_name == type_value }
      end

      # @api public
      # Whether this inheritance requires type transformation.
      #
      # @return [Boolean]
      def transform?
        subclasses.any? { |klass| klass.sti_name != klass.model_class.sti_name }
      end

      # @api public
      # Mapping of API names to database type values.
      #
      # @return [Hash{String => String}]
      def mapping
        subclasses.to_h { |klass| [klass.sti_name, klass.model_class.sti_name] }
      end

      # @api public
      # The subclasses for this inheritance.
      #
      # @return [Array<Class<Representation::Base>>]
      def subclasses
        Apiwork.eager_load_representations!
        detect_subclasses
        @subclasses
      end

      def register(representation_class)
        @subclasses << representation_class
        @subclasses.sort_by!(&:name)
      end

      def subclass?(representation_class)
        detect_subclasses
        @subclasses.include?(representation_class)
      end

      private

      def detect_subclasses
        @base_class.subclasses.each(&:model_class)
      end
    end
  end
end
