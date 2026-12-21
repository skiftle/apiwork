# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Introspection scoped references', type: :integration do
  let(:payment_contract_class) do
    create_test_contract do
      identifier :payment

      object :address do
        string :city
      end

      object :receipt do
        string :layer, enum: :error_layer

        object :adjustment do
          string :method, enum: :method
        end

        array :items do
          object do
            reference :address, to: :address
            string :method, enum: :method
          end
        end

        array :methods do
          string enum: :method
        end

        union :payer, discriminator: :type do
          variant tag: :person do
            object do
              string :method, enum: :method
            end
          end
        end
      end

      enum :method, values: %w[credit_card bank_transfer]

      union :customer, discriminator: :type do
        variant tag: :person do
          object do
            string :method, enum: :method
          end
        end
      end
    end
  end

  describe 'Contract types' do
    let(:introspection) { payment_contract_class.introspect }

    it 'returns scoped enum reference in a nested object' do
      param = introspection.types[:payment_receipt].shape[:adjustment].shape[:method]

      expect(param.enum).to eq(:payment_method)
    end

    it 'returns scoped enum reference in an array of objects' do
      param = introspection.types[:payment_receipt].shape[:items].of.shape[:method]

      expect(param.enum).to eq(:payment_method)
    end

    it 'returns scoped enum reference in the shape of an array of objects' do
      param = introspection.types[:payment_receipt].shape[:items].shape[:method]

      expect(param.enum).to eq(:payment_method)
    end

    it 'returns scoped type reference in an array of objects' do
      param = introspection.types[:payment_receipt].shape[:items].of.shape[:address]

      expect(param.reference).to eq(:payment_address)
    end

    it 'returns scoped enum reference on an array element' do
      param = introspection.types[:payment_receipt].shape[:methods].of

      expect(param.enum).to eq(:payment_method)
    end

    it 'returns scoped enum reference in a union variant' do
      variant = introspection.types[:payment_customer].variants.first

      expect(variant.shape[:method].enum).to eq(:payment_method)
    end

    it 'returns scoped enum reference in a nested union variant' do
      variant = introspection.types[:payment_receipt].shape[:payer].variants.first

      expect(variant.shape[:method].enum).to eq(:payment_method)
    end

    it 'returns global enum reference without the contract prefix' do
      param = introspection.types[:payment_receipt].shape[:layer]

      expect(param.enum).to eq(:error_layer)
    end

    it 'returns representation description in a nested object' do
      I18n.backend.store_translations(
        :en,
        apiwork: { apis: { 'api/test': { representations: { invoice: { attributes: { number: { description: 'Invoice number' } } } } } } },
      )

      invoice_contract_class = create_test_contract do
        representation Api::V1::InvoiceRepresentation
        identifier :invoice

        object :receipt do
          object :adjustment do
            string :number
          end
        end
      end

      param = invoice_contract_class.introspect.types[:invoice_receipt].shape[:adjustment].shape[:number]

      expect(param.description).to eq('Invoice number')
    end

    it 'raises for an unknown enum reference' do
      receipt_contract_class = create_test_contract do
        identifier :receipt

        object :adjustment do
          string :method, enum: :unknown
        end
      end

      expect { receipt_contract_class.introspect }.to raise_error(Apiwork::ConfigurationError, /Enum :unknown not found/)
    end
  end
end
