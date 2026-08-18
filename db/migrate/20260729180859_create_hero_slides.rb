class CreateHeroSlides < ActiveRecord::Migration[8.1]
  def change
    create_table :hero_slides do |t|
      t.string :eyebrow
      t.string :headline, null: false
      t.text :subhead
      t.string :cta_text, null: false
      t.string :cta_url, null: false
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :hero_slides, [:active, :position]
  end
end
