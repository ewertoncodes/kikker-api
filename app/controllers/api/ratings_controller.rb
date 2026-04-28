module Api
  class RatingsController < ApplicationController
    def create
      post = Post.find(params[:post_id])
      rating = post.ratings.build(rating_params)

      if rating.save
        render json: { 
          rating: rating, 
          average_rating: post.reload.average_rating 
        }, status: :created
      else
        render json: { errors: rating.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def rating_params
      params.require(:rating).permit(:value, :user_id)
    end
  end
end
