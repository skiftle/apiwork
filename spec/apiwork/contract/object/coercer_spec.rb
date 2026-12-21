# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Apiwork::Contract::Object::Coercer do
  describe '#coerce' do
    it 'returns the coerced hash' do
      contract_class = create_test_contract do
        action :create do
          request do
            query do
              integer :amount
            end
          end
        end
      end

      shape = contract_class.action_for(:create).request.query
      coercer = described_class.new(shape)
      result = coercer.coerce({ amount: '42' })

      expect(result).to eq({ amount: 42 })
    end

    context 'with boolean values' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              query do
                boolean :active
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.query
        coercer = described_class.new(shape)
        result = coercer.coerce({ active: 'true' })

        expect(result).to eq({ active: true })
      end
    end

    context 'when value is already the correct type' do
      it 'returns the value unchanged' do
        contract_class = create_test_contract do
          action :create do
            request do
              query do
                integer :amount
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.query
        coercer = described_class.new(shape)
        result = coercer.coerce({ amount: 42 })

        expect(result).to eq({ amount: 42 })
      end
    end

    context 'with nested object' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                param :address, type: :object do
                  integer :amount
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ address: { amount: '42' } })

        expect(result).to eq({ address: { amount: 42 } })
      end
    end

    context 'with array of primitives' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                array :items do
                  integer
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ items: %w[1 2 3] })

        expect(result).to eq({ items: [1, 2, 3] })
      end
    end

    context 'with record of primitives' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                record :scores do
                  integer
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ scores: { math: '95', science: '87' } })

        expect(result).to eq({ scores: { math: 95, science: 87 } })
      end
    end

    context 'with array of discriminated union' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                array :items do
                  of :union, discriminator: :kind do
                    variant tag: 'invoice' do
                      object do
                        string :number
                      end
                    end
                    variant tag: 'payment' do
                      object do
                        decimal :amount
                      end
                    end
                  end
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ items: [{ kind: 'invoice', number: 'INV-001' }, { amount: '1500.00', kind: 'payment' }] })

        expect(result[:items][0][:kind]).to eq('invoice')
        expect(result[:items][0][:number]).to eq('INV-001')
        expect(result[:items][1][:kind]).to eq('payment')
        expect(result[:items][1][:amount]).to eq(BigDecimal('1500.00'))
      end
    end

    context 'with array of simple union' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                array :values do
                  of :union do
                    variant do
                      string
                    end
                    variant do
                      integer
                    end
                  end
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ values: ['ruby', 42] })

        expect(result[:values]).to eq(['ruby', 42])
      end
    end

    context 'with discriminated union' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                union :payment, discriminator: :kind do
                  variant tag: 'payment' do
                    object do
                      datetime :paid_at
                    end
                  end
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ payment: { kind: 'payment', paid_at: '2024-01-15T10:30:00Z' } })

        expect(result).to eq({ payment: { kind: 'payment', paid_at: Time.utc(2024, 1, 15, 10, 30) } })
      end
    end

    context 'with array of discriminated union type' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          object :customer do
            date :born_on
          end

          object :invoice_payload do
            date :due_on
          end

          union :payload, discriminator: :kind do
            variant tag: 'invoice' do
              reference :invoice_payload
            end
            variant tag: 'payment' do
              object do
                datetime :paid_at
                object :invoice do
                  reference :customer
                end
              end
            end
          end

          action :create do
            request do
              body do
                array :items do
                  reference :payload
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)

        result = coercer.coerce(
          {
            items: [
              { due_on: '1990-01-15', kind: 'invoice' },
              { invoice: { customer: { born_on: '1985-06-15' } }, kind: 'payment', paid_at: '2024-01-15T10:30:00Z' },
            ],
          },
        )

        expect(result).to eq(
          {
            items: [
              { due_on: Date.new(1990, 1, 15), kind: 'invoice' },
              {
                invoice: { customer: { born_on: Date.new(1985, 6, 15) } },
                kind: 'payment',
                paid_at: Time.utc(2024, 1, 15, 10, 30),
              },
            ],
          },
        )
      end
    end

    context 'with array of non-discriminated union type' do
      it 'returns the value unchanged' do
        contract_class = create_test_contract do
          object :invoice_payload do
            string :number
            date :due_on
          end

          object :payment_payload do
            integer :number
          end

          union :payload do
            variant do
              reference :invoice_payload
            end
            variant do
              reference :payment_payload
            end
          end

          action :create do
            request do
              body do
                array :items do
                  reference :payload
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ items: [{ number: 42 }] })

        expect(result).to eq({ items: [{ number: 42 }] })
      end
    end

    context 'with array of object in object type' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          object :customer do
            date :born_on
          end

          object :invoice do
            array :items do
              object do
                reference :customer
              end
            end
          end

          action :create do
            request do
              body do
                reference :invoice
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ invoice: { items: [{ customer: { born_on: '1985-06-15' } }] } })

        expect(result).to eq({ invoice: { items: [{ customer: { born_on: Date.new(1985, 6, 15) } }] } })
      end
    end

    context 'with record of object in object type' do
      it 'returns the coerced hash' do
        contract_class = create_test_contract do
          object :customer do
            date :born_on
          end

          object :invoice do
            record :items do
              object do
                reference :customer
              end
            end
          end

          action :create do
            request do
              body do
                reference :invoice
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ invoice: { items: { first: { customer: { born_on: '1985-06-15' } } } } })

        expect(result).to eq({ invoice: { items: { first: { customer: { born_on: Date.new(1985, 6, 15) } } } } })
      end
    end

    context 'with discriminated union of object without params' do
      it 'returns the value unchanged' do
        contract_class = create_test_contract do
          action :create do
            request do
              body do
                union :payment, discriminator: :kind do
                  variant tag: 'payment' do
                    object
                  end
                end
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.body
        coercer = described_class.new(shape)
        result = coercer.coerce({ payment: { kind: 'payment', paid_at: '2024-01-15T10:30:00Z' } })

        expect(result).to eq({ payment: { kind: 'payment', paid_at: '2024-01-15T10:30:00Z' } })
      end
    end

    context 'when key is not present in hash' do
      it 'returns an empty hash' do
        contract_class = create_test_contract do
          action :create do
            request do
              query do
                integer :amount
              end
            end
          end
        end

        shape = contract_class.action_for(:create).request.query
        coercer = described_class.new(shape)
        result = coercer.coerce({})

        expect(result).to eq({})
      end
    end
  end
end
