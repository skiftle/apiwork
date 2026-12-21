# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Apiwork::Representation::Serializer do
  describe '#serialize' do
    it 'returns the serialized hash' do
      representation_class = Class.new(Apiwork::Representation::Base) do
        abstract!
        model Invoice
        attribute :number
      end

      invoice = Invoice.new(number: 'INV-001')
      representation = representation_class.new(invoice)
      serializer = described_class.new(representation, nil)
      result = serializer.serialize

      expect(result).to eq({ number: 'INV-001' })
    end

    context 'with always-included association' do
      it 'returns the serialized hash' do
        item_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Item
          attribute :description
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
          has_many :items, include: :always, representation: item_representation_class
        end

        invoice = Invoice.new(number: 'INV-001')
        representation = representation_class.new(invoice)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ items: [], number: 'INV-001' })
      end
    end

    context 'with optional association' do
      it 'returns the serialized hash' do
        item_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Item
          attribute :description
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
          has_many :items, representation: item_representation_class
        end

        invoice = Invoice.new(number: 'INV-001')
        representation = representation_class.new(invoice)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ number: 'INV-001' })
      end
    end

    context 'with write_only attribute' do
      it 'excludes the attribute' do
        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
          attribute :notes, write_only: true
        end

        invoice = Invoice.new(notes: 'Rush delivery', number: 'INV-001')
        representation = representation_class.new(invoice)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ number: 'INV-001' })
      end
    end

    context 'with explicit includes' do
      it 'returns the serialized hash' do
        item_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Item
          attribute :description
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
          has_many :items, representation: item_representation_class
        end

        invoice = Invoice.new(number: 'INV-001')
        representation = representation_class.new(invoice)
        serializer = described_class.new(representation, [:items])
        result = serializer.serialize

        expect(result).to eq({ items: [], number: 'INV-001' })
      end
    end

    context 'with polymorphic association' do
      it 'returns the serialized hash' do
        invoice_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Activity
          attribute :action
          belongs_to :target, include: :always, polymorphic: [invoice_representation_class]
        end

        invoice = Invoice.new(number: 'INV-001')
        activity = Activity.new(action: 'invoice.created', target: invoice)
        representation = representation_class.new(activity)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ action: 'invoice.created', target: { number: 'INV-001', target_type: 'Invoice' } })
      end
    end

    context 'with circular polymorphic association' do
      it 'excludes the association' do
        invoice_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Activity
          attribute :action
          belongs_to :target, include: :always, polymorphic: [invoice_representation_class]
        end

        invoice_representation_class.has_many :activities, include: :always, representation: representation_class
        invoice = Invoice.new(number: 'INV-001')
        activity = Activity.new(action: 'invoice.created', target: invoice)
        representation = representation_class.new(activity)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ action: 'invoice.created' })
      end
    end

    context 'with circular polymorphic association through another type' do
      it 'excludes the association' do
        invoice_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
        end

        customer_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Customer
          attribute :name
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Activity
          attribute :action
          belongs_to :target, include: :always, polymorphic: [invoice_representation_class, customer_representation_class]
        end

        customer_representation_class.has_many :activities, include: :always, representation: representation_class
        invoice = Invoice.new(number: 'INV-001')
        activity = Activity.new(action: 'invoice.created', target: invoice)
        representation = representation_class.new(activity)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ action: 'invoice.created' })
      end
    end

    context 'with circular association to a polymorphic association' do
      it 'excludes the association' do
        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
        end

        activity_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Activity
          attribute :action
        end

        activity_representation_class.belongs_to :target, include: :always, polymorphic: [representation_class]
        representation_class.has_many :activities, include: :always, representation: activity_representation_class
        invoice = Invoice.new(number: 'INV-001')
        representation = representation_class.new(invoice)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ number: 'INV-001' })
      end
    end

    context 'with unlisted polymorphic type' do
      it 'returns the serialized hash' do
        invoice_representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Invoice
          attribute :number
        end

        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Activity
          attribute :action
          belongs_to :target, include: :always, polymorphic: [invoice_representation_class]
        end

        customer = Customer.new(email: 'billing@acme.com', name: 'Acme Corp')
        activity = Activity.new(action: 'invoice.created', target: customer)
        representation = representation_class.new(activity)
        serializer = described_class.new(representation, nil)
        result = serializer.serialize

        expect(result).to eq({ action: 'invoice.created', target: nil })
      end
    end
  end
end
