class Post < ApplicationRecord
  belongs_to :user
  has_many :ratings, dependent: :destroy

  validates :title, presence: true
  validates :body, presence: true
  validates :ip, presence: true

  # Returns the average rating for this post
  def average_rating
    ratings.average(:value)&.round(2) || 0
  end
end
