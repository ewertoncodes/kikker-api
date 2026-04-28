class AddUniqueIndexAndCheckConstraintToRatings < ActiveRecord::Migration[8.1]
  def change
    # Add unique index on post_id and user_id to prevent duplicate ratings
    add_index :ratings, [:post_id, :user_id], unique: true, name: 'index_ratings_on_post_and_user'
    
    # Add check constraint to ensure value is between 1 and 5
    execute <<-SQL.squish
      ALTER TABLE ratings ADD CONSTRAINT check_rating_value_range 
      CHECK (value >= 1 AND value <= 5)
    SQL
  end
end
