require "rails_helper"

RSpec.describe FlashSale, type: :model do
  it "requires a name, start time, and end time" do
    expect(build(:flash_sale, name: nil)).not_to be_valid
    expect(build(:flash_sale, starts_at: nil)).not_to be_valid
    expect(build(:flash_sale, ends_at: nil)).not_to be_valid
  end

  it "requires ends_at to be after starts_at" do
    flash_sale = build(:flash_sale, starts_at: Time.current, ends_at: 1.hour.ago)
    expect(flash_sale).not_to be_valid
    expect(flash_sale.errors[:ends_at]).to be_present
  end

  describe "#live?" do
    it "is true while active and within the time window" do
      flash_sale = create(:flash_sale, active: true, starts_at: 1.hour.ago, ends_at: 1.hour.from_now)
      expect(flash_sale).to be_live
    end

    it "is false when inactive even within the time window" do
      flash_sale = create(:flash_sale, active: false, starts_at: 1.hour.ago, ends_at: 1.hour.from_now)
      expect(flash_sale).not_to be_live
    end

    it "is false before it starts or after it ends" do
      upcoming = create(:flash_sale, starts_at: 1.hour.from_now, ends_at: 1.day.from_now)
      expired = create(:flash_sale, starts_at: 2.days.ago, ends_at: 1.day.ago)

      expect(upcoming).not_to be_live
      expect(expired).not_to be_live
    end
  end

  describe ".current" do
    it "only includes active flash sales within their time window" do
      live = create(:flash_sale, active: true, starts_at: 1.hour.ago, ends_at: 1.hour.from_now)
      create(:flash_sale, active: false, starts_at: 1.hour.ago, ends_at: 1.hour.from_now)
      create(:flash_sale, active: true, starts_at: 1.hour.from_now, ends_at: 1.day.from_now)

      expect(FlashSale.current).to eq([live])
    end
  end
end
