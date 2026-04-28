# spec/queries/top_posts_query_spec.rb
require 'rails_helper'

RSpec.describe TopPostsQuery do
  describe '#call' do
    it 'returns top N posts ordered by average rating' do
      best_post = create(:post, title: 'Best Post')
      good_post = create(:post, title: 'Good Post')
      bad_post = create(:post, title: 'Bad Post')
      
      create(:rating, post: best_post, value: 5)
      create(:rating, post: best_post, value: 5)
      create(:rating, post: good_post, value: 3)
      create(:rating, post: good_post, value: 4)
      create(:rating, post: bad_post, value: 1)

      result = TopPostsQuery.new.call(2)

      expect(result.map(&:title)).to eq(['Best Post', 'Good Post'])
    end

    it 'returns all posts when limit is larger than total' do
      create_list(:post, 5)

      result = TopPostsQuery.new.call(10)

      expect(result.length).to eq(5)
    end

    it 'uses default limit of 10' do
      create_list(:post, 15)

      result = TopPostsQuery.new.call

      expect(result.length).to eq(10)
    end

    it 'handles nil limit' do
      create_list(:post, 3)

      result = TopPostsQuery.new.call(nil)

      expect(result.length).to eq(3)
    end

    it 'uses default limit for invalid values' do
      create_list(:post, 5)

      expect(TopPostsQuery.new.call(0).length).to eq(5)
      expect(TopPostsQuery.new.call(-5).length).to eq(5)
      expect(TopPostsQuery.new.call('abc').length).to eq(5)
    end

    it 'returns posts with correct attributes' do
      post = create(:post, title: 'Featured Post', body: 'Great content')
      create(:rating, post: post, value: 4)
      create(:rating, post: post, value: 5)

      result = TopPostsQuery.new.call(1).first

      expect(result.id).to eq(post.id)
      expect(result.title).to eq('Featured Post')
      expect(result.body).to eq('Great content')
      expect(result.avg_rating.to_f).to eq(4.5)
    end

    it 'includes posts without ratings' do
      rated_post = create(:post, title: 'Rated')
      unrated_post = create(:post, title: 'Unrated')
      create(:rating, post: rated_post, value: 5)

      result = TopPostsQuery.new.call(5)

      expect(result.map(&:title)).to include('Rated', 'Unrated')
    end

    it 'calculates average rating correctly for unrated posts' do
      post = create(:post)

      result = TopPostsQuery.new.call(1).first

      expect(result.avg_rating.to_f).to eq(0.0)
    end

    it 'returns empty array when no posts exist' do
      result = TopPostsQuery.new.call

      expect(result).to be_empty
    end

    it 'works with scoped relations' do
      old_post = create(:post, created_at: 2.days.ago)
      new_post = create(:post, created_at: 1.hour.ago)

      result = TopPostsQuery.new(Post.where(created_at: 1.day.ago..Time.current)).call

      expect(result.map(&:id)).to eq([new_post.id])
    end
  end
end
