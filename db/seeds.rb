# db/seeds.rb
require 'json'
require 'set'

BASE_URL    = 'http://localhost:3000/api'
TOTAL_POSTS = 200_000
TOTAL_USERS = 100
PARALLEL    = 500

# Exatamente 50 IPs únicos
IPS = (1..50).map { "192.168.#{rand(1..254)}.#{rand(1..254)}" }.uniq.first(50)

$start = Time.now

def elapsed
  secs = (Time.now - $start).round
  "#{secs / 60}m #{secs % 60}s"
end

def bar(current, total, width = 30)
  filled = (width.to_f * current / total).round
  pct    = (100.0 * current / total).round(1)
  "\r[#{'=' * filled}#{' ' * (width - filled)}] #{pct}% (#{current}/#{total}) | #{elapsed}"
end

global_start = Time.now

# ---------------------------------------------------------------------------
# 1. USUÁRIOS — login único garantido pelo índice
# ---------------------------------------------------------------------------
puts "Criando usuários..."
$start = Time.now

logins = TOTAL_USERS.times.map { |i| "user_#{i}" }

logins.each_with_index do |login, i|
  payload = "{\"user\":{\"login\":\"#{login}\"}}"
  `curl -s -X POST #{BASE_URL}/users -H 'Content-Type: application/json' -d '#{payload}' > /dev/null 2>&1`
  print bar(i + 1, TOTAL_USERS, 20)
end

puts "\nUsuários: OK | #{elapsed}"

# ---------------------------------------------------------------------------
# 2. POSTS — Process.spawn em batches paralelos
# ---------------------------------------------------------------------------
puts "\nCriando #{TOTAL_POSTS} posts..."
$start = Time.now
counter = 0

TOTAL_POSTS.times.each_slice(PARALLEL) do |batch|
  pids = batch.map do |i|
    login   = logins.sample
    ip      = IPS.sample
    payload = "{\"post\":{\"login\":\"#{login}\",\"title\":\"Post #{i}\",\"body\":\"Body #{i}\",\"ip\":\"#{ip}\"}}"
    Process.spawn("curl -s -X POST #{BASE_URL}/posts -H 'Content-Type: application/json' -d '#{payload}' > /dev/null 2>&1")
  end

  pids.each { |pid| Process.wait(pid) }

  counter += batch.size
  print bar(counter, TOTAL_POSTS)
end

puts "\nPosts: OK | #{elapsed}"

# ---------------------------------------------------------------------------
# 3. RATINGS — ~75% dos posts, unicidade (user_id, post_id) garantida
# ---------------------------------------------------------------------------
puts "\nCriando ratings (75%)..."
$start = Time.now
counter    = 0
used_pairs = Set.new

post_ids = Post.pluck(:id)
user_ids = User.pluck(:id)
to_rate  = post_ids.sample((TOTAL_POSTS * 0.75).to_i)
total    = to_rate.size

to_rate.each_slice(PARALLEL) do |batch|
  pids = batch.filter_map do |post_id|
    available = user_ids.reject { |uid| used_pairs.include?([uid, post_id]) }
    next if available.empty?

    user_id = available.sample
    used_pairs.add([user_id, post_id])

    payload = "{\"rating\":{\"user_id\":#{user_id},\"value\":#{rand(1..5)}}}"
    Process.spawn("curl -s -X POST #{BASE_URL}/posts/#{post_id}/ratings -H 'Content-Type: application/json' -d '#{payload}' > /dev/null 2>&1")
  end

  pids.each { |pid| Process.wait(pid) }

  counter += batch.size
  print bar(counter, total)
end

puts "\nRatings: OK | #{elapsed}"

# ---------------------------------------------------------------------------
# Resumo final
# ---------------------------------------------------------------------------
total_secs = (Time.now - global_start).round
puts "\nConcluído em #{total_secs / 60}m #{total_secs % 60}s"
puts "Users: #{User.count} | Posts: #{Post.count} | Ratings: #{Rating.count}"
