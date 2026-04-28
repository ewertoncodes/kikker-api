require 'rails_helper'

RSpec.describe Rating, type: :model do
  describe 'validations' do
    let!(:post) { Post.create!(title: 'Test Post', body: 'Test Body', ip: '127.0.0.1', user: User.create!(login: 'author1')) }
    let!(:user) { User.create!(login: 'rater1') }
    subject { Rating.new(post: post, user: user, value: 3) }

    it { should validate_presence_of(:value) }
    it { should validate_numericality_of(:value).only_integer.is_greater_than_or_equal_to(1).is_less_than_or_equal_to(5) }
    it { should validate_uniqueness_of(:user_id).scoped_to(:post_id) }
  end

  describe 'associations' do
    it { should belong_to(:post) }
    it { should belong_to(:user) }
  end
end
