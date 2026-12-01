# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'No content response', type: :request do
  let!(:customer) { Customer.create!(email: 'billing@acme.com', name: 'Acme Corp') }
  let!(:invoice1) { Invoice.create!(customer:, due_on: 3.days.from_now, number: 'INV-001', status: :draft) }
  let!(:invoice2) { Invoice.create!(customer:, due_on: 2.days.from_now, notes: 'Rush delivery', number: 'INV-002', status: :sent) }
  let!(:payment1) { Payment.create!(customer:, amount: 1500.00, invoice: invoice1, method: :credit_card, reference: 'ch_abc123', status: :completed) }
  let!(:payment2) { Payment.create!(customer:, amount: 500.00, invoice: invoice2, method: :bank_transfer, reference: 'bt_def456', status: :pending) }

  describe 'DELETE /api/v1/payments/:id' do
    it 'deletes the payment' do
      delete "/api/v1/payments/#{payment2.id}"

      expect(response).to have_http_status(:no_content)
      expect(Payment.exists?(payment2.id)).to be(false)
    end

    it 'returns completed for refused delete' do
      delete "/api/v1/payments/#{payment1.id}"

      expect(response).to have_http_status(:unprocessable_content)
      body = response.parsed_body
      expect(body['layer']).to eq('domain')
      issue = body['issues'].first
      expect(issue['code']).to eq('completed')
      expect(issue['detail']).to eq('Completed')
      expect(issue['path']).to eq(%w[payment])
      expect(issue['pointer']).to eq('/payment')
    end
  end
end
