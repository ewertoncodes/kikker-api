require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject { user = User.new(login: 'testuser') }

    it { should validate_presence_of(:login) }
    it { should validate_uniqueness_of(:login) }
  end
end
