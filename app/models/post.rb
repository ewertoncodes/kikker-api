class Post < ApplicationRecord
  belongs_to :user
  has_many :ratings, dependent: :destroy

  validates :title, presence: true
  validates :body, presence: true
  validates :ip, presence: true

  validate :ip_must_be_valid

  # Returns the average rating for this post
  def average_rating
    ratings.average(:value)&.round(2) || 0
  end

  private

  def ip_must_be_valid
    IPAddr.new(ip.to_s)
  rescue IPAddr::InvalidAddressError, IPAddr::AddressFamilyError
    errors.add(:ip, "is not a valid IP address")
  end
end
