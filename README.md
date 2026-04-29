# 🐸 Kikker API

A RESTful API built with **Ruby on Rails** for managing users, posts, and ratings. Supports creating users, publishing posts, assigning ratings, and querying statistics such as top-rated posts and IP mapping by authors.

---

## 🛠 Tech Stack

| Technology | Version |
|---|---|
| Ruby | 3.2.2 |
| Rails | 8.1.3 |
| PostgreSQL | 15 |
| Docker & Docker Compose | — |

---

## 📋 Prerequisites

- [Docker](https://www.docker.com/)
- [Docker Compose](https://docs.docker.com/compose/)

---

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/ewertoncodes/kikker-api
cd kikker-api
```

### 2. Start the containers

```bash
docker-compose up -d
```

This will:
- Start the PostgreSQL database container
- Build and start the Rails application image
- Run migrations automatically
- Expose the server on port `3000`

### 3. Verify containers are running

```bash
docker-compose ps
```

### 4. Access the API

```
http://localhost:3000
```

---

## 🔧 Useful Commands

```bash
# Stop all containers
docker-compose down

# Follow application logs
docker-compose logs -f web

# Open Rails console
docker-compose exec web rails console

# Run migrations manually
docker-compose exec web rails db:migrate
```

---

## 📡 API Endpoints

### Health Check

```
GET /up
```

```bash
curl http://localhost:3000/up
```

---

### Users

#### `POST /api/users` — Create a user

```bash
curl -X POST http://localhost:3000/api/users \
  -H "Content-Type: application/json" \
  -d '{"user": {"login": "john123"}}'
```

**Response `201`:**
```json
{
  "id": 1,
  "login": "john123"
}
```

---

### Posts

#### `POST /api/posts` — Create a post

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

**Response `201`:**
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

---

#### `GET /api/posts` — List all posts

```bash
curl http://localhost:3000/api/posts
```

---

#### `GET /api/posts/top?n=:n` — Top N posts by average rating

```bash
curl http://localhost:3000/api/posts/top?n=5
```

**Response `200`:**
```json
[
  {
    "id": 1,
    "title": "Top Rated Post",
    "body": "Post content"
  }
]
```

---

#### `GET /api/posts/ips_by_authors` — IPs grouped by author

Returns all IP addresses used by each author (user login).

```bash
curl http://localhost:3000/api/posts/ips_by_authors
```

**Response `200`:**
```json
{
  "192.168.1.1": ["john123", "mary456"],
  "10.0.0.5": ["peter789"]
}
```

---

### Ratings

#### `POST /api/posts/:post_id/ratings` — Rate a post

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

**Response `201`:**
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
- `value`: integer between `1` and `5`
- A user can only rate a post **once** (unique by `user_id` + `post_id`)

---

## 🗺 Routes Summary

```
GET    /up                              # Health check

POST   /api/users                       # Create user

POST   /api/posts                       # Create post
GET    /api/posts/top                   # Top N posts (query: ?n=)
GET    /api/posts/ips_by_authors        # IPs by authors

POST   /api/posts/:post_id/ratings      # Rate a post
```

---

## 🗄 Database Schema

### `users`
| Column | Type | Notes |
|---|---|---|
| id | integer | Primary key |
| login | string | Unique, required |
| created_at | timestamp | — |
| updated_at | timestamp | — |

### `posts`
| Column | Type | Notes |
|---|---|---|
| id | integer | Primary key |
| title | string | Required |
| body | text | Required |
| ip | string | Required, valid IP address |
| user_id | integer | Foreign key → users |
| created_at | timestamp | — |
| updated_at | timestamp | — |

### `ratings`
| Column | Type | Notes |
|---|---|---|
| id | integer | Primary key |
| value | integer | 1–5, required |
| post_id | integer | Foreign key → posts |
| user_id | integer | Foreign key → users |
| created_at | timestamp | — |
| updated_at | timestamp | — |

---

## 🌱 Seeds

The seed script (`db/seeds.rb`) populates the database with realistic test data via the API endpoints.

| Constant | Default | Description |
|---|---|---|
| `TOTAL_USERS` | 100 | Number of users to create |
| `TOTAL_POSTS` | 200,000 | Number of posts to create |
| `PARALLEL` | 100 | Parallel requests for posts/ratings |
| `IPS` | 50 random IPs | IP pool assigned to posts |

### Running Seeds

Make sure the application is running first:

```bash
docker-compose up -d
docker-compose exec web rails db:seed
```

> **Note:** The seed script uses `curl` to call the API endpoints, so the server must be up before seeding.

The script will:
1. Create users via `POST /api/users`
2. Create posts via `POST /api/posts` (random users and IPs)
3. Create ratings for ~75% of posts via `POST /api/posts/:id/ratings`

A progress bar is displayed during execution, with elapsed time shown at the end.

---

## 🧪 Tests

```bash
docker-compose exec web bundle exec rspec
```

---

## 📄 License

[MIT](LICENSE)
