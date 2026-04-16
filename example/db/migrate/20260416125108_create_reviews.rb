class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.references :post, null: false, foreign_key: true
      t.references :reviewer, null: false, foreign_key: true
      t.integer :rating
      t.text :content
      t.boolean :approved
      t.datetime :approved_at

      t.timestamps
    end
  end
end
