# app/queries/ips_by_authors_query.rb
class IpsByAuthorsQuery
  def initialize(relation = Post.all)
    @relation = relation
  end

  def call
    @relation
      .joins(:user)
      .select("posts.ip, ARRAY_AGG(DISTINCT users.login ORDER BY users.login) as authors")
      .group("posts.ip")
      .map { |record| { ip: record.ip.to_s, authors: record.authors } }
  end
end
