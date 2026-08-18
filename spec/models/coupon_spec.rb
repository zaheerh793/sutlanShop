require "rails_helper"

RSpec.describe Coupon, type: :model do
  it "upcases the code" do
    coupon = create(:coupon, code: "save10")
    expect(coupon.code).to eq("SAVE10")
  end

  it "rejects a percentage over 100" do
    expect(build(:coupon, discount_type: :percentage, value: 150)).not_to be_valid
  end

  describe "#usable?" do
    it "is false when inactive" do
      coupon = create(:coupon, active: false)
      expect(coupon.usable?(subtotal: 100)).to be false
    end

    it "is false when expired" do
      coupon = create(:coupon, expires_at: 1.day.ago)
      expect(coupon.usable?(subtotal: 100)).to be false
    end

    it "is false below the minimum subtotal" do
      coupon = create(:coupon, minimum_subtotal: 100)
      expect(coupon.usable?(subtotal: 50)).to be false
    end

    it "is false once the usage limit is reached" do
      coupon = create(:coupon, usage_limit: 1, times_used: 1)
      expect(coupon.usable?(subtotal: 100)).to be false
    end

    it "is true when active, unexpired, and under any limits" do
      coupon = create(:coupon, usage_limit: 5, times_used: 1, minimum_subtotal: 50)
      expect(coupon.usable?(subtotal: 100)).to be true
    end
  end

  describe "#discount_for" do
    it "computes a percentage discount" do
      coupon = create(:coupon, discount_type: :percentage, value: 10)
      expect(coupon.discount_for(200)).to eq(20.0)
    end

    it "computes a fixed amount discount" do
      coupon = create(:coupon, discount_type: :fixed_amount, value: 30)
      expect(coupon.discount_for(200)).to eq(30.0)
    end

    it "never discounts more than the subtotal" do
      coupon = create(:coupon, discount_type: :fixed_amount, value: 300)
      expect(coupon.discount_for(200)).to eq(200)
    end
  end
end
