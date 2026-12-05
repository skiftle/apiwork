# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Writing types', type: :integration do
  let(:introspection) { Apiwork::API.introspect('/api/v1') }
  let(:types) { introspection.types }

  describe 'create payload' do
    let(:payload) { types[:invoice_create_payload] }

    it 'has type object' do
      expect(payload.type).to eq(:object)
    end

    it 'includes writable attributes' do
      expect(payload.shape.keys).to include(:number, :sent, :status, :due_on, :notes, :customer_id, :metadata)
    end

    it 'has required attributes' do
      expect(payload.shape[:number].optional?).to be(false)
      expect(payload.shape[:customer_id].optional?).to be(false)
    end

    it 'has optional attributes' do
      expect(payload.shape[:notes].optional?).to be(true)
      expect(payload.shape[:due_on].optional?).to be(true)
    end

    it 'has enum reference for enum attributes' do
      expect(payload.shape[:status].enum?).to be(true)
      expect(payload.shape[:status].enum).to eq(:invoice_status)
    end

    it 'excludes non-writable attributes' do
      expect(payload.shape.keys).not_to include(:created_at, :updated_at, :id)
    end
  end

  describe 'update payload' do
    let(:payload) { types[:invoice_update_payload] }

    it 'has type object' do
      expect(payload.type).to eq(:object)
    end

    it 'has all writable attributes as optional' do
      payload.shape.each do |name, param|
        next if name == :items

        expect(param.optional?).to be(true), "expected #{name} to be optional"
      end
    end
  end

  describe 'create payload with writable association' do
    let(:payload) { types[:invoice_create_payload] }

    it 'has items as optional array of nested payload references' do
      param = payload.shape[:items]

      expect(param.type).to eq(:array)
      expect(param.optional?).to be(true)
      expect(param.of.type).to eq(:reference)
      expect(param.of.reference).to eq(:item_nested_payload)
    end
  end

  describe 'update payload with nullable writable association' do
    let(:payload) { types[:person_customer_update_payload] }

    it 'has address as optional nested payload reference' do
      param = payload.shape[:address]

      expect(param.type).to eq(:reference)
      expect(param.reference).to eq(:address_nested_payload)
      expect(param.optional?).to be(true)
      expect(param.nullable?).to be(false)
    end
  end

  describe 'read-only representation' do
    it 'excludes payload types' do
      expect(types[:receipt_create_payload]).to be_nil
      expect(types[:receipt_update_payload]).to be_nil
    end
  end

  describe 'STI payloads' do
    it 'has customer create payload as union with type discriminator' do
      union = types[:customer_create_payload]

      expect(union.type).to eq(:union)
      expect(union.discriminator).to eq(:type)
    end

    it 'has company and person create payload variants' do
      variant_refs = types[:customer_create_payload].variants.map(&:reference)

      expect(variant_refs).to contain_exactly(
        :company_customer_create_payload,
        :person_customer_create_payload,
      )
    end

    it 'has customer update payload as union with type discriminator' do
      union = types[:customer_update_payload]

      expect(union.type).to eq(:union)
      expect(union.discriminator).to eq(:type)
    end
  end
end
