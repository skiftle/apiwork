# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Apiwork::Representation::Association do
  describe '#initialize' do
    context 'with defaults' do
      it 'creates with required attributes' do
        representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
        association = described_class.new(:items, :has_many, representation_class)

        expect(association.name).to eq(:items)
        expect(association.type).to eq(:has_many)
        expect(association.deprecated?).to be(false)
        expect(association.description).to be_nil
        expect(association.example).to be_nil
        expect(association.filterable?).to be(false)
        expect(association.include).to eq(:optional)
        expect(association.nullable?).to be(false)
        expect(association.polymorphic).to be_nil
        expect(association.sortable?).to be(false)
        expect(association.writable?).to be(false)
      end
    end

    context 'with overrides' do
      it 'forwards all options' do
        target_representation = Class.new(Apiwork::Representation::Base) { abstract! }
        representation_class = Class.new(Apiwork::Representation::Base) { abstract! }

        association = described_class.new(
          :items,
          :has_many,
          representation_class,
          deprecated: true,
          description: 'The items',
          example: { id: 1 },
          filterable: true,
          include: :always,
          nullable: true,
          representation: target_representation,
          sortable: true,
          writable: true,
        )

        expect(association.name).to eq(:items)
        expect(association.type).to eq(:has_many)
        expect(association.deprecated?).to be(true)
        expect(association.description).to eq('The items')
        expect(association.example).to eq({ id: 1 })
        expect(association.filterable?).to be(true)
        expect(association.include).to eq(:always)
        expect(association.nullable?).to be(true)
        expect(association.representation_class).to eq(target_representation)
        expect(association.sortable?).to be(true)
        expect(association.writable?).to be(true)
      end
    end

    context 'with polymorphic on an association that is not polymorphic' do
      it 'raises ConfigurationError' do
        representation_class = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Item
        end

        target_representation_class = Class.new(Apiwork::Representation::Base) { abstract! }

        expect do
          described_class.new(:invoice, :belongs_to, representation_class, polymorphic: [target_representation_class])
        end.to raise_error(Apiwork::ConfigurationError, /is not polymorphic/)
      end
    end

    context 'without polymorphic on an association that is polymorphic' do
      it 'raises ConfigurationError' do
        representation_class = Class.new(Apiwork::Representation::Base) { model Activity }
        stub_const('ActivityRepresentation', representation_class)

        expect do
          described_class.new(:target, :belongs_to, representation_class)
        end.to raise_error(Apiwork::ConfigurationError, /is polymorphic/)
      end
    end

    context 'without a representation for the association' do
      it 'raises ConfigurationError' do
        representation_class = Class.new(Apiwork::Representation::Base) { model Item }
        stub_const('ItemRepresentation', representation_class)

        expect do
          described_class.new(:adjustments, :has_many, representation_class)
        end.to raise_error(Apiwork::ConfigurationError, /Could not find representation/)
      end
    end
  end

  describe '#collection?' do
    it 'returns true when collection' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.collection?).to be(true)
    end

    it 'returns false when not collection' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:customer, :belongs_to, representation_class)

      expect(association.collection?).to be(false)
    end
  end

  describe '#deprecated?' do
    it 'returns true when deprecated' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, deprecated: true)

      expect(association.deprecated?).to be(true)
    end

    it 'returns false when not deprecated' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.deprecated?).to be(false)
    end
  end

  describe '#filterable?' do
    it 'returns true when filterable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, filterable: true)

      expect(association.filterable?).to be(true)
    end

    it 'returns false when not filterable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.filterable?).to be(false)
    end
  end

  describe '#nullable?' do
    it 'returns true when nullable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, nullable: true)

      expect(association.nullable?).to be(true)
    end

    it 'returns false when not nullable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, nullable: false)

      expect(association.nullable?).to be(false)
    end
  end

  describe '#polymorphic?' do
    it 'returns true when polymorphic' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      polymorphic_representation = Class.new(Apiwork::Representation::Base) { abstract! }

      association = described_class.new(
        :billable,
        :belongs_to,
        representation_class,
        polymorphic: [polymorphic_representation],
      )

      expect(association.polymorphic?).to be(true)
    end

    it 'returns false when not polymorphic' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.polymorphic?).to be(false)
    end
  end

  describe '#representation_class' do
    it 'returns the representation class' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      target_representation = Class.new(Apiwork::Representation::Base) { abstract! }

      association = described_class.new(
        :items,
        :has_many,
        representation_class,
        representation: target_representation,
      )

      expect(association.representation_class).to eq(target_representation)
    end

    it 'returns nil when not set' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.representation_class).to be_nil
    end
  end

  describe '#singular?' do
    it 'returns true when singular' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:customer, :belongs_to, representation_class)

      expect(association.singular?).to be(true)
    end

    it 'returns false when not singular' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.singular?).to be(false)
    end
  end

  describe '#sortable?' do
    it 'returns true when sortable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, sortable: true)

      expect(association.sortable?).to be(true)
    end

    it 'returns false when not sortable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.sortable?).to be(false)
    end
  end

  describe '#writable?' do
    it 'returns true when writable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, writable: true)

      expect(association.writable?).to be(true)
    end

    it 'returns false when not writable' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class)

      expect(association.writable?).to be(false)
    end
  end

  describe '#writable_for?' do
    it 'returns true when writable for the action' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, writable: :create)

      expect(association.writable_for?(:create)).to be(true)
    end

    it 'returns false when not writable for the action' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      association = described_class.new(:items, :has_many, representation_class, writable: :create)

      expect(association.writable_for?(:update)).to be(false)
    end
  end
end
