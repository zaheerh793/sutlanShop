class CreateProductQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :product_questions do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user, null: true, foreign_key: true
      t.string :email
      t.text :question, null: false
      t.text :answer
      t.datetime :answered_at

      t.timestamps
    end
  end
end
