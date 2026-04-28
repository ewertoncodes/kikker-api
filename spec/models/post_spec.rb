require 'rails_helper'

RSpec.describe Post, type: :model do
  describe 'validations' do
    it { should belong_to(:user) }
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:body) }
    it { should validate_presence_of(:ip) }

    context 'IP validation' do
      let(:user) { User.create!(login: "test_user") }

      it 'accepts valid IPv4 address' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "192.168.1.1", 
          user: user
        )
        expect(post).to be_valid
      end
      
      it 'accepts valid IPv6 address' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "2001:0db8:85a3:0000:0000:8a2e:0370:7334", 
          user: user
        )
        expect(post).to be_valid
      end
      
      it 'accepts shortened IPv6 address' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "::1", 
          user: user
        )
        expect(post).to be_valid
      end
      
      fit 'rejects invalid IP format' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "123.456.789.000",
          user: user
        )
        
        expect(post).to be_invalid
        expect(post.errors[:ip]).to include("is not a valid IP address")
      end
      
      it 'rejects empty IP' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "", 
          user: user
        )
        expect(post).to be_invalid
      end
      
      it 'rejects nil IP' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: nil, 
          user: user
        )
        expect(post).to be_invalid
      end
      
      it 'accepts IP with subnet mask' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "192.168.1.1/24", 
          user: user
        )
        expect(post).to be_valid
      end
      
      it 'accepts IPv6 with subnet mask' do
        post = Post.new(
          title: "Test", 
          body: "Body", 
          ip: "2001:db8::/32", 
          user: user
        )
        expect(post).to be_valid
      end
    end
  end
end
