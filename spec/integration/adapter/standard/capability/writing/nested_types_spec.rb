# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Writing nested types', type: :integration do
  let(:introspection) { Apiwork::API.introspect('/api/v1') }
  let(:types) { introspection.types }

  describe 'nested payload union' do
    let(:union) { types[:item_nested_payload] }

    it 'has type union' do
      expect(union.type).to eq(:union)
    end

    it 'has OP discriminator' do
      expect(union.discriminator).to eq(:OP)
    end

    it 'has three variants' do
      variant_refs = union.variants.map(&:reference)

      expect(variant_refs).to contain_exactly(
        :item_nested_create_payload,
        :item_nested_update_payload,
        :item_nested_delete_payload,
      )
    end
  end

  describe 'nested create payload' do
    let(:payload) { types[:item_nested_create_payload] }

    it 'has type object' do
      expect(payload.type).to eq(:object)
    end

    it 'has OP literal with create value' do
      param = payload.shape[:OP]

      expect(param.type).to eq(:literal)
      expect(param.value).to eq('create')
    end

    it 'does not include id' do
      expect(payload.shape.keys).not_to include(:id)
    end

    it 'includes writable fields' do
      expect(payload.shape.keys).to include(:description, :invoice_id, :quantity, :unit_price)
    end
  end

  describe 'nested update payload' do
    let(:payload) { types[:item_nested_update_payload] }

    it 'has OP literal with update value' do
      expect(payload.shape[:OP].type).to eq(:literal)
      expect(payload.shape[:OP].value).to eq('update')
    end

    it 'has optional id' do
      expect(payload.shape[:id].optional?).to be(true)
    end

    it 'includes writable fields' do
      expect(payload.shape.keys).to include(:description, :invoice_id, :quantity, :unit_price)
    end
  end

  describe 'nested delete payload' do
    let(:payload) { types[:item_nested_delete_payload] }

    it 'has only OP and id fields' do
      expect(payload.shape.keys).to contain_exactly(:OP, :id)
    end

    it 'has OP literal with delete value' do
      expect(payload.shape[:OP].type).to eq(:literal)
      expect(payload.shape[:OP].value).to eq('delete')
    end

    it 'has required id' do
      expect(payload.shape[:id].type).to eq(:integer)
      expect(payload.shape[:id].optional?).to be(false)
    end
  end

  describe 'deep nesting' do
    it 'has adjustments array in item nested create payload' do
      param = types[:item_nested_create_payload].shape[:adjustments]

      expect(param.type).to eq(:array)
      expect(param.of.reference).to eq(:adjustment_nested_payload)
    end

    it 'has adjustment nested payload union' do
      union = types[:adjustment_nested_payload]

      expect(union.type).to eq(:union)
      expect(union.discriminator).to eq(:OP)
    end

    it 'has adjustment nested create payload with writable fields' do
      payload = types[:adjustment_nested_create_payload]

      expect(payload.shape.keys).to include(:OP, :amount, :description)
      expect(payload.shape.keys).not_to include(:id)
    end

    it 'has adjustment nested delete payload with only OP and id' do
      payload = types[:adjustment_nested_delete_payload]

      expect(payload.shape.keys).to contain_exactly(:OP, :id)
    end
  end
end
