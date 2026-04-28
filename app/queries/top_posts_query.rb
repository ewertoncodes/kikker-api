# app/queries/top_posts_query.rb
class TopPostsQuery
  DEFAULT_LIMIT = 10
  
  def initialize(relation = Post.all)
    @relation = relation
  end
  
  def call(limit = nil)
    limit = sanitize_limit(limit)
    
    @relation
      .joins("LEFT JOIN ratings ON ratings.post_id = posts.id")
      .select('posts.id, posts.title, posts.body, COALESCE(AVG(ratings.value), 0) as avg_rating')
      .group('posts.id')
      .order(Arel.sql('avg_rating DESC, posts.id ASC'))
      .limit(limit)
  end
  
  private
  
  def sanitize_limit(limit)
    return DEFAULT_LIMIT unless limit.present?
    
    parsed = limit.to_i
    parsed.positive? ? parsed : DEFAULT_LIMIT
  end
end
