# spec/queries/ips_by_authors_query_spec.rb
require 'rails_helper'

RSpec.describe IpsByAuthorsQuery do
  describe '#call' do
    context 'when multiple authors use the same IP' do
      it 'returns IP with all authors sorted alphabetically' do
        user1 = create(:user, login: "john")
        user2 = create(:user, login: "jane")
        
        create(:post, user: user1, ip: "192.168.1.1")
        create(:post, user: user2, ip: "192.168.1.1")

        result = IpsByAuthorsQuery.new.call

        expect(result).to contain_exactly(
          { ip: "192.168.1.1", authors: ["jane", "john"] }
        )
      end
    end

    context 'when a single author uses an IP' do
      it 'returns IP with single author' do
        user = create(:user, login: "single")
        create(:post, user: user, ip: "10.0.0.1")

        result = IpsByAuthorsQuery.new.call

        expect(result).to contain_exactly(
          { ip: "10.0.0.1", authors: ["single"] }
        )
      end
    end
  end
end
