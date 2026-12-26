# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Introspection scoped param references', type: :integration do
  let(:payment_contract_class) do
    create_test_contract do
      identifier :payment

      enum :method, values: %w[credit_card bank_transfer]
    end
  end

  describe 'Action params' do
    before { ApiTestHelper.api_class.ensure_all_contracts_built! }

    let(:invoice_contract_class) do
      imported_contract_class = payment_contract_class

      create_test_contract do
        identifier :invoice

        import imported_contract_class, as: :billing

        enum :status, values: %w[draft sent paid]

        union :customer, discriminator: :type do
          variant tag: :person do
            object do
              string :status, enum: :status
            end
          end
        end

        action :create do
          request do
            body do
              reference :customer
              string :layer, enum: :error_layer
              string :method, enum: :billing_method

              array :statuses do
                string enum: :status
              end

              union :payer, discriminator: :type do
                variant tag: :person do
                  string enum: :status
                end
              end
            end
          end
        end
      end
    end

    let(:body) { invoice_contract_class.introspect.actions[:create].request.body }

    it 'returns imported enum reference with the name of its contract' do
      expect(body[:method].enum).to eq(:payment_method)
    end

    it 'returns global enum reference without the contract prefix' do
      expect(body[:layer].enum).to eq(:error_layer)
    end

    it 'returns scoped enum reference on an array element' do
      expect(body[:statuses].of.enum).to eq(:invoice_status)
    end

    it 'returns scoped enum reference on a union variant' do
      variant = body[:payer].variants.first

      expect(variant.enum).to eq(:invoice_status)
    end

    it 'returns scoped type reference to a union' do
      expect(body[:customer].reference).to eq(:invoice_customer)
    end

    it 'returns inherited type reference to a union with the name of its contract' do
      receipt_contract_class = Class.new(invoice_contract_class)
      receipt_contract_class.instance_variable_set(:@api_class, ApiTestHelper.api_class)

      receipt_contract_class.class_eval do
        identifier :receipt

        action :create do
          request do
            body do
              reference :customer
            end
          end
        end
      end

      param = receipt_contract_class.introspect.actions[:create].request.body[:customer]

      expect(param.reference).to eq(:invoice_customer)
    end

    it 'returns the union of a param that replaces a type reference' do
      invoice_contract_class.class_eval do
        action :create do
          request do
            body do
              union :customer, discriminator: :type do
                variant tag: :company do
                  object do
                    string :status, enum: :status
                  end
                end
              end
            end
          end
        end
      end

      param = invoice_contract_class.introspect.actions[:create].request.body[:customer]

      expect(param.type).to eq(:union)
    end

    it 'returns inherited enum reference with the name of its contract' do
      receipt_contract_class = Class.new(payment_contract_class)
      receipt_contract_class.instance_variable_set(:@api_class, ApiTestHelper.api_class)

      receipt_contract_class.class_eval do
        identifier :receipt

        action :create do
          request do
            body do
              string :method, enum: :method
            end
          end
        end
      end

      param = receipt_contract_class.introspect.actions[:create].request.body[:method]

      expect(param.enum).to eq(:payment_method)
    end

    it 'returns inherited enum reference when the child declares the enum without values' do
      receipt_contract_class = Class.new(payment_contract_class)
      receipt_contract_class.instance_variable_set(:@api_class, ApiTestHelper.api_class)

      receipt_contract_class.class_eval do
        identifier :receipt

        enum :method, description: 'Payment method'

        action :create do
          request do
            body do
              string :method, enum: :method
            end
          end
        end
      end

      param = receipt_contract_class.introspect.actions[:create].request.body[:method]

      expect(param.enum).to eq(:payment_method)
    end

    it 'raises for an unknown enum reference' do
      receipt_contract_class = create_test_contract do
        identifier :receipt

        fragment :payment do
          string :method, enum: :unknown
        end

        action :create do
          request do
            body do
              merge :receipt_payment
            end
          end
        end
      end

      expect { receipt_contract_class.introspect }.to raise_error(Apiwork::ConfigurationError, /Enum :unknown not found/)
    end
  end
end
