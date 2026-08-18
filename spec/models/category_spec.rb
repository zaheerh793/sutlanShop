require "rails_helper"

RSpec.describe Category, type: :model do
  it "generates a friendly slug from the name" do
    category = create(:category, name: "Duvet Covers")
    expect(category.slug).to eq("duvet-covers")
  end

  it "supports a parent/subcategory relationship" do
    parent = create(:category)
    child = create(:category, parent: parent)
    expect(parent.subcategories).to include(child)
  end

  it "requires a name" do
    expect(build(:category, name: nil)).not_to be_valid
  end

  describe ".top_level" do
    it "only returns categories without a parent" do
      parent = create(:category)
      create(:category, parent: parent)
      expect(Category.top_level).to eq([parent])
    end
  end
end
