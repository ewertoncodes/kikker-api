# Kikker API

A RESTful API built with Ruby on Rails to manage users, posts, and ratings. The project allows creating users, publishing posts, assigning ratings to posts, and querying statistics such as top-rated posts and IP mapping by authors.

## Technologies Used

- **Ruby** 3.2.2
- **Rails** 8.1.3
- **PostgreSQL** 15
- **Docker** & **Docker Compose**

## Prerequisites

- Docker
- Docker Compose

## How to Run with Docker

### 1. Clone the repository

```bash
git clone <repository-url>
cd <directory-name>
```

### 2. Start the containers with Docker Compose

```bash
docker-compose up -d
```

This command will:
- Create and start the PostgreSQL database container
- Build the Rails application image
- Run migrations automatically
- Start the server on port 3000

### 3. Check if containers are running

```bash
docker-compose ps
```

### 4. Access the application

The API will be available at: `http://localhost:3000`

### Useful Commands

```bash
# Stop the containers
docker-compose down

# View application logs
docker-compose logs -f web

# Execute commands in the container (e.g., rails console)
docker-compose exec web rails console

# Run migrations manually
docker-compose exec web rails db:migrate
```

## API Endpoints

### Health Check

```bash
curl http://localhost:3000/up
```

---

### Users

#### Create User

```bash
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"user": {"login": "john123"}}'
```

**Success response (201):**
```json
{
  "id": 1,
  "login": "john123"
}
```

---

### Posts

#### Create Post

```bash
curl -X POST http://localhost:3000/api/posts \
  -H "Content-Type: application/json" \
  -d '{
    "post": {
      "title": "My First Post",
      "body": "This is the post content",
      "ip": "192.168.1.1",
      "login": "john123"
    }
  }'
```

**Success response (201):**
```json
{
  "post": {
    "id": 1,
    "title": "My First Post",
    "body": "This is the post content",
    "ip": "192.168.1.1",
    "user_id": 1
  },
  "user": {
    "id": 1,
    "login": "john123"
  }
}
```

#### List Posts

```bash
curl http://localhost:3000/api/posts
```

#### Top N Posts (by average rating)

```bash
# List top 5 posts
curl http://localhost:3000/api/posts/top?n=5
```

**Success response (200):**
```json
[
  {
    "id": 1,
    "title": "Top Rated Post",
    "body": "Post content"
  }
]
```

#### List IPs by Authors

Returns the IPs used by each author (user login).

```bash
curl http://localhost:3000/api/posts/ips_by_authors
```

**Success response (200):**
```json
{
  "192.168.1.1": ["john123", "mary456"],
  "10.0.0.5": ["peter789"]
}
```

---

### Ratings

#### Create Rating for a Post

```bash
curl -X POST http://localhost:3000/api/posts/1/ratings \
  -H "Content-Type: application/json" \
  -d '{
    "rating": {
      "value": 5,
      "user_id": 1
    }
  }'
```

**Success response (201):**
```json
{
  "rating": {
    "id": 1,
    "value": 5,
    "post_id": 1,
    "user_id": 1
  },
  "average_rating": 4.5
}
```

**Validation rules:**
- `value`: Integer between 1 and 5
- A user can only rate a post once (uniqueness by user_id and post_id)

---

## Database Structure

### User
- `id`: integer (primary key)
- `login`: string (unique, required)
- `created_at`, `updated_at`: timestamps

### Post
- `id`: integer (primary key)
- `title`: string (required)
- `body`: text (required)
- `ip`: string (required, valid IP address)
- `user_id`: integer (foreign key)
- `created_at`, `updated_at`: timestamps

### Rating
- `id`: integer (primary key)
- `value`: integer (1-5, required)
- `post_id`: integer (foreign key)
- `user_id`: integer (foreign key)
- `created_at`, `updated_at`: timestamps

## Seeds

The project includes a seed script (`db/seeds.rb`) that populates the database with test data using the API endpoints. The script creates:

- **100 users**
- **200,000 posts** (distributed among users with random IPs)
- **Ratings for ~75% of posts** (random ratings between 1-5)

### How to Run Seeds

1. Make sure the application is running:
```bash
docker-compose up -d
```

2. Run the seed script:
```bash
docker-compose exec web rails db:seed
```

Or directly without Docker:
```bash
rails db:seed
```

### Seed Configuration

You can modify the following constants in `db/seeds.rb` to adjust the seed data:

| Constant | Default | Description |
|----------|---------|-------------|
| `TOTAL_USERS` | 100 | Number of users to create |
| `TOTAL_POSTS` | 200,000 | Number of posts to create |
| `PARALLEL` | 100 | Number of parallel requests for posts and ratings creation |
| `IPS` | 50 random IPs | Pool of IP addresses to assign to posts |

**Note:** The seed script uses `curl` to make HTTP requests to the API endpoints, so the server must be running before executing the seeds. The script also uses parallel processing to speed up the creation of large amounts of data.

### Seed Script Details

The seed script (`db/seeds.rb`):
1. Creates users via API calls to `/api/users`
2. Creates posts via API calls to `/api/posts` (posts are randomly assigned to users and IPs)
3. Creates ratings for approximately 75% of posts via API calls to `/api/posts/:id/ratings`

The script displays a progress bar during execution and shows the total time elapsed when complete.

## Tests

To run tests (RSpec):

```bash
docker-compose exec web bundle exec rspec
```

## License

MIT
