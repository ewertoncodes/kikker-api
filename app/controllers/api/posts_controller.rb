module Api
  class PostsController < ApplicationController
    def create
      user = User.find_or_create_by(login: params[:post][:login])
      post = user.posts.create(post_params)

      if post.persisted?
        render json: { post: post, user: user }, status: :created
      else
        render json: { errors: post.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def top
      posts = TopPostsQuery.new.call(params[:n])
      render json: posts.as_json(only: [:id, :title, :body])
    end

    def ips_by_authors
      render json: IpsByAuthorsQuery.new.call
    end

    private
    
    def post_params
      params.require(:post).permit(:title, :body, :ip)
    end
  end
end
