# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Expose', type: :request do
  let!(:customer) { Customer.create!(email: 'billing@acme.com', name: 'Acme Corp') }
  let!(:invoice) { Invoice.create!(customer: customer, number: 'INV-001') }

  describe 'GET /api/v1/invoices/numbers' do
    it 'returns the numbers' do
      get '/api/v1/invoices/numbers'

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body).to eq({ 'numbers' => ['INV-001'] })
    end
  end
end
