# frozen_string_literal: true

module Api
  module V1
    class AdjustmentRepresentation < ApplicationRepresentation
      attribute :amount, writable: true
      attribute :created_at
      attribute :description, writable: true
      attribute :id, optional: true, writable: :create
      attribute :updated_at
    end
  end
end
