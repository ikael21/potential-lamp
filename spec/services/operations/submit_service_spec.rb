# frozen_string_literal: true

RSpec.describe Operations::SubmitService do
  let(:template) { create(:template, :silver) }
  let(:user) { create(:user, template: template, bonus: 10_000) }
  let(:operation) do
    create(:operation, user: user, check_summ: Money.new(100_000).cents, allowed_write_off: Money.new(50_000).cents,
                       cashback: 50, cashback_percent: 5, discount: Money.new(6000).cents, discount_percent: 6)
  end

  subject(:call_service) do
    described_class.call(user, operation, payload[:write_off])
  end

  context 'when operation is successful' do
    let(:payload) do
      {
        user: { id: user.id },
        operation_id: operation.id,
        write_off: 200
      }
    end

    it 'returns status 200 and correct operation data' do
      result = Operations::SubmitSerializer.call(call_service)

      expect(result[:status]).to eq(200)
      expect(result[:operation][:user_id]).to eq(operation.user_id)
      expect(result[:operation][:write_off]).to eq(200.0)
      expect(result[:operation][:cashback]).to eq(50)
      expect(result[:operation][:discount]).to eq(60.0)
      expect(result[:operation][:discount_percent]).to eq('6.0')
      expect(result[:operation][:cashback_percent]).to eq(5)
      expect(result[:operation][:check_summ]).to eq(800.0)
      expect(user.reload.bonus).to eq(9850.0)
    end
  end

  context 'when operation is already done' do
    let!(:operation) { create(:operation, :done, user: user) }
    let(:payload) do
      {
        user: { id: user.id },
        operation_id: operation.id,
        write_off: 100
      }
    end

    it 'returns error about operation already done' do
      result = call_service
      expect(result.message).to eq('Операция уже проведена!')
    end
  end

  context 'when user has insufficient bonus' do
    let(:user) { create(:user, template: template, bonus: 1) }
    let(:operation) { create(:operation, user: user, allowed_write_off: 1000) }
    let(:payload) do
      {
        user: { id: user.id },
        operation_id: operation.id,
        write_off: 100
      }
    end

    it 'returns error about insufficient bonus' do
      result = call_service
      expect(result.message).to eq('Недостаточно баллов для списания!')
    end
  end

  context 'when write_off exceeds allowed_write_off' do
    let(:operation) { create(:operation, user: user, allowed_write_off: 50) }
    let(:payload) do
      {
        user: { id: user.id },
        operation_id: operation.id,
        write_off: 100
      }
    end

    it 'returns error about insufficient bonus (write_off > allowed)' do
      result = call_service
      expect(result.message).to eq('Недостаточно баллов для списания!')
    end
  end

  context 'when cashback and discount are applied' do
    let(:payload) do
      {
        user: { id: user.id },
        operation_id: operation.id,
        write_off: 100
      }
    end

    it 'correctly updates user bonus and operation' do
      expect { call_service }.to change { user.reload.bonus }.by(-50)
      expect(operation.reload.done).to be true
      expect(operation.reload.write_off).to eq(10_000.0)
    end
  end
end
