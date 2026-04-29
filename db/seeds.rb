# db/seeds.rb
require 'json'

BASE_URL = 'http://localhost:3000/api'
TOTAL_POSTS = 200_000
TOTAL_USERS = 100
PARALLEL = 100
IPS = (1..50).map { "192.168.#{rand(1..255)}.#{rand(1..255)}" }

global_start = Time.now

def elapsed
  mins = ((Time.now - $start) / 60).floor
  secs = ((Time.now - $start) % 60).floor
  "#{mins}m #{secs}s"
end

def bar(current, total, width = 30)
  pct = (current.to_f / total * 100).round(1)
  filled = (width * current / total).round
  empty = width - filled
  "\r[#{'=' * filled}#{' ' * empty}] #{pct}% (#{current}/#{total}) | #{elapsed}"
end

# 1. USUÁRIOS
puts "Criando usuários..."
$start = Time.now
logins = TOTAL_USERS.times.map { |i| "user_#{i}_#{Time.now.to_i}" }
logins.each_with_index do |login, i|
  `curl -s -X POST #{BASE_URL}/users -H 'Content-Type: application/json' -d '{"user":{"login":"#{login}"}}' > /dev/null 2>&1`
  print bar(i + 1, TOTAL_USERS, 20)
end
puts "\nUsuários: OK | #{elapsed}"

# 2. POSTS
puts "\nCriando #{TOTAL_POSTS} posts..."
$start = Time.now
mutex = Mutex.new
counter = 0

TOTAL_POSTS.times.each_slice(PARALLEL) do |batch|
  pids = batch.map do |i|
    login = logins.sample
    ip = IPS.sample
    payload = %Q({"post":{"login":"#{login}","title":"Post #{i}","body":"Body","ip":"#{ip}"}})
    Process.spawn("curl -s -X POST #{BASE_URL}/posts -H 'Content-Type: application/json' -d '#{payload}' > /dev/null 2>&1")
  end

  pids.each { |pid| Process.wait(pid) }

  mutex.synchronize do
    counter += batch.size
    print bar(counter, TOTAL_POSTS)
  end
end
puts "\nPosts: OK | #{elapsed}"

# 3. RATINGS
puts "\nCriando ratings (75%)..."
$start = Time.now
mutex = Mutex.new
counter = 0

post_ids = Post.pluck(:id)
user_ids = User.pluck(:id)
to_rate = post_ids.sample((TOTAL_POSTS * 0.75).to_i)
total = to_rate.size

to_rate.each_slice(PARALLEL) do |batch|
  pids = batch.map do |pid|
    payload = %Q({"rating":{"user_id":#{user_ids.sample},"value":#{rand(1..5)}}})
    Process.spawn("curl -s -X POST #{BASE_URL}/posts/#{pid}/ratings -H 'Content-Type: application/json' -d '#{payload}' > /dev/null 2>&1")
  end

  pids.each { |pid| Process.wait(pid) }

  mutex.synchronize do
    counter += batch.size
    print bar(counter, total)
  end
end
puts "\nRatings: OK | #{elapsed}"

puts "\nConcluído em #{elapsed(global_start)}"
puts "Users: #{User.count} | Posts: #{Post.count} | Ratings: #{Rating.count}"
