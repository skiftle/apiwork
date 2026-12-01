# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Apiwork::Representation::Inheritance do
  describe '#initialize' do
    it 'creates with required attributes' do
      representation_class = Class.new(Apiwork::Representation::Base) { abstract! }
      inheritance = described_class.new(representation_class)

      expect(inheritance.base_class).to eq(representation_class)
      expect(inheritance.subclasses).to eq([])
    end
  end

  describe '#column' do
    it 'returns the column' do
      base = Class.new(Apiwork::Representation::Base) do
        abstract!
        model Customer
      end

      inheritance = described_class.new(base)

      expect(inheritance.column).to eq(:type)
    end
  end

  describe '#mapping' do
    it 'returns the mapping' do
      base = Class.new(Apiwork::Representation::Base) do
        abstract!
        model Customer
      end

      subclass = Class.new(base) do
        model PersonCustomer
        type_name :person
      end

      inheritance = described_class.new(base)
      inheritance.register(subclass)

      expect(inheritance.mapping).to eq({ 'person' => 'PersonCustomer' })
    end
  end

  describe '#resolve' do
    context 'when subclass matches' do
      it 'returns the subclass representation' do
        base = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Customer
        end

        subclass = Class.new(base) do
          model PersonCustomer
        end

        inheritance = described_class.new(base)
        inheritance.register(subclass)
        record = PersonCustomer.new

        expect(inheritance.resolve(record)).to eq(subclass)
      end
    end

    context 'when no subclass matches' do
      it 'returns nil' do
        base = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Customer
        end

        inheritance = described_class.new(base)
        record = PersonCustomer.new

        expect(inheritance.resolve(record)).to be_nil
      end
    end
  end

  describe '#subclasses' do
    it 'returns the subclasses' do
      base = Class.new(Apiwork::Representation::Base) do
        abstract!
        model Customer
      end

      subclass1 = stub_const('PersonCustomerRepresentation', Class.new(base) { model PersonCustomer })
      subclass2 = stub_const('CompanyCustomerRepresentation', Class.new(base) { model CompanyCustomer })
      inheritance = described_class.new(base)
      base.inheritance = inheritance

      expect(inheritance.subclasses).to eq([subclass2, subclass1])
    end
  end

  describe '#transform?' do
    context 'when subclass has different STI name' do
      it 'returns true when transform' do
        base = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Customer
        end

        subclass = Class.new(base) do
          model PersonCustomer
          type_name :person
        end

        inheritance = described_class.new(base)
        inheritance.register(subclass)

        expect(inheritance.transform?).to be(true)
      end
    end

    context 'when subclass has same STI name' do
      it 'returns false when not transform' do
        base = Class.new(Apiwork::Representation::Base) do
          abstract!
          model Customer
        end

        subclass = Class.new(base) do
          model PersonCustomer
        end

        inheritance = described_class.new(base)
        inheritance.register(subclass)

        expect(inheritance.transform?).to be(false)
      end
    end
  end
end
