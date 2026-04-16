class CreateReviewers < ActiveRecord::Migration[8.1]
  def change
    create_table :reviewers do |t|
      t.references :user, null: false, foreign_key: true
      t.string :specialization
      t.text :bio
      t.datetime :verified_at
      t.decimal :rating

      t.timestamps
    end
  end
end
