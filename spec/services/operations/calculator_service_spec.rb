# frozen_string_literal: true

RSpec.describe Operations::CalculatorService do
  let(:template) { create(:template, :silver) }
  let(:user) { create(:user, template: template, bonus: 10_000) }

  def serialized_result(user, positions)
    Operations::CalculationSerializer.call(described_class.call(user, positions))
  end

  context 'with empty positions' do
    it 'returns 0% discount and cashback' do
      result = serialized_result(user, [])

      expect(result[:discount][:summ]).to eq(0)
      expect(result[:discount][:value]).to eq('0%')

      expect(result[:cashback][:will_add]).to eq(0)
      expect(result[:cashback][:value]).to eq('0%')

      expect(result[:summ]).to eq(0)
      expect(result[:positions]).to eq([])
    end
  end

  context 'with multiple positions' do
    let(:template) { create(:template) }
    let(:increased_cashback_product) { create(:product, :increased_cashback) }
    let(:discount_product) { create(:product, :discount) }
    let(:noloyalty_product) { create(:product, :noloyalty) }

    it 'returns correct calculations' do
      positions = [
        { id: 0, price: 100, quantity: 3 },
        { id: increased_cashback_product.id, price: 50, quantity: 2 },
        { id: discount_product.id, price: 40, quantity: 1 },
        { id: noloyalty_product.id, price: 150, quantity: 2 }
      ]

      result = serialized_result(user, positions)
      expect(result[:summ]).to eq(734)

      expect(result[:positions].size).to eq(4)
      expect(result[:positions]).to include(
        a_hash_including(
          id: 0,
          price: 100,
          quantity: 3,
          type: nil,
          value: nil,
          type_desc: nil,
          discount_percent: 0,
          discount_summ: 0
        ),
        a_hash_including(
          id: increased_cashback_product.id,
          price: 50,
          quantity: 2,
          type: Product::INCREASED_CASHBACK,
          value: increased_cashback_product.value,
          type_desc: increased_cashback_product.value_description,
          discount_percent: 0,
          discount_summ: 0
        ),
        a_hash_including(
          id: discount_product.id,
          price: 40,
          quantity: 1,
          type: Product::DISCOUNT,
          value: discount_product.value,
          type_desc: discount_product.value_description,
          discount_percent: discount_product.value,
          discount_summ: 6
        ),
        a_hash_including(
          id: noloyalty_product.id,
          price: 150,
          quantity: 2,
          type: Product::NOLOYALTY,
          value: nil,
          type_desc: noloyalty_product.value_description,
          discount_percent: 0,
          discount_summ: 0
        )
      )

      expect(result[:discount]).to eq(
        summ: 6,
        value: '0.81%'
      )

      expect(result[:cashback]).to eq(
        existed_summ: user.bonus.to_i,
        allowed_summ: 434,
        value: '4.32%',
        will_add: 31
      )
    end
  end

  context 'with individual product modifiers' do
    it 'calculates discount product correctly' do
      product = create(:product, :discount, value: '20')
      result = serialized_result(user, [{ id: product.id, price: 100, quantity: 1 }])
      pos = result[:positions].first

      expect(pos[:type]).to eq(Product::DISCOUNT)
      expect(pos[:value]).to eq(product.value.to_f)
      expect(pos[:discount_percent]).to eq(25)
      expect(pos[:discount_summ]).to eq(25)
      expect(pos[:type_desc]).to eq(product.value_description)
    end

    it 'calculates increased cashback product correctly' do
      product = create(:product, :increased_cashback, value: '15')
      result = serialized_result(user, [{ id: product.id, price: 100, quantity: 1 }])
      pos = result[:positions].first

      expect(pos[:type]).to eq(Product::INCREASED_CASHBACK)
      expect(pos[:value]).to eq(product.value.to_f)
      expect(pos[:discount_percent]).to eq(5)
      expect(pos[:discount_summ]).to eq(5)
      expect(pos[:type_desc]).to eq(product.value_description)
    end

    it 'calculates noloyalty product correctly' do
      product = create(:product, :noloyalty)
      result = serialized_result(user, [{ id: product.id, price: 150, quantity: 1 }])
      pos = result[:positions].first

      expect(pos[:type]).to eq(Product::NOLOYALTY)
      expect(pos[:value]).to be_nil
      expect(pos[:discount_percent]).to eq(0)
      expect(pos[:discount_summ]).to eq(0)
      expect(pos[:type_desc]).to eq(product.value_description)
    end
  end

  context 'with each template type' do
    it 'applies BRONZE template cashback only' do
      bronze = create(:template)
      user = create(:user, template: bronze, bonus: 0)
      result = serialized_result(user, [{ id: 0, price: 100, quantity: 1 }])
      pos = result[:positions].first

      expect(pos[:discount_percent]).to eq(0)
      expect(pos[:discount_summ]).to eq(0)
      expect(result[:cashback][:value]).to eq('5.0%')
      expect(result[:cashback][:will_add]).to eq(5)
    end

    it 'applies SILVER template discount and cashback' do
      silver = create(:template, :silver)
      user = create(:user, template: silver, bonus: 0)
      result = serialized_result(user, [{ id: 0, price: 100, quantity: 1 }])
      pos = result[:positions].first

      expect(pos[:discount_percent]).to eq(5)
      expect(pos[:discount_summ]).to eq(5)
      expect(result[:cashback][:value]).to eq('5.0%')
      expect(result[:cashback][:will_add]).to eq(4)
    end

    it 'applies GOLD template discount only' do
      gold = create(:template, :gold)
      user = create(:user, template: gold, bonus: 0)
      result = serialized_result(user, [{ id: 0, price: 100, quantity: 1 }])
      pos = result[:positions].first

      expect(pos[:discount_percent]).to eq(15)
      expect(pos[:discount_summ]).to eq(15)
      expect(result[:cashback][:value]).to eq('0.0%')
      expect(result[:cashback][:will_add]).to eq(0)
    end
  end
end
