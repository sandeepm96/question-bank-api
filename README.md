# Webapp (Rails + Mongoid + Devise)

## Requirements
- Ruby (see `.ruby-version`)
- Docker (for MongoDB)

## Setup
Install gems:

```bash
bundle install
```

Start MongoDB:

```bash
docker-compose up -d
```

Run the app:

```bash
bundle exec rails server
```

Then visit `http://localhost:3000` and use **Sign up** / **Log in**.

---

# API: Models, Controllers, Jbuilders & Endpoints

## Models

### User
- **Store:** Mongoid (MongoDB)
- **Fields:** `email`, `encrypted_password`, `jti`, `name`, `designation`, `team`, `remember_created_at`, `reset_password_token`, `reset_password_sent_at`, `created_at`, `updated_at`
- **Validation:** `email` presence
- **Auth:** Devise (database_authenticatable, registerable, validatable, jwt_authenticatable, etc.)

### Question
- **Store:** Mongoid
- **Fields:** `title`, `desc`, `created_at`, `updated_at`
- **Associations:** `belongs_to :author` (User)
- **Validations:** `title` presence

### Answer
- **Store:** Mongoid
- **Fields:** `text`, `created_at`, `updated_at`
- **Associations:** `belongs_to :question`, `belongs_to :author` (User)
- **Validations:** `text` presence

---

## Controllers

### RegistrationsController (User signup)
- **create:** Registers a new user (Devise). On success returns JWT and user payload; on failure returns validation errors.

### SessionsController (User login/logout)
- **create:** Authenticates user, returns JWT and user payload.
- **destroy:** Logs out (revokes token); no response body.

### UsersController
- **show:** Returns current user profile (not in routes; would need `GET /api/v1/users/:id`).
- **update:** Updates user profile (not in routes; would need `PATCH/PUT /api/v1/users/:id`). Permits `name`, `designation`, `team`.
- **Note:** `config/routes.rb` has no `resources :users`, so these actions are not currently exposed.

### QuestionsController
- **index:** Lists questions (newest first, limit 20). Auth required.
- **show:** One question by id. Auth required.
- **create:** Creates question; author = current_user. Validates title (present, ≤200 chars), desc (≤500 chars). Auth required.
- **update:** Updates question by id. Same validations. Auth required.
- **destroy:** Deletes question by id. Auth required.
- **Params:** `question_params` = `title`, `desc` (flat, no nesting).

### AnswersController
- **index:** Lists answers for a question. Requires `question_id` (query or body). Auth required.
- **show:** One answer by id. Auth required.
- **create:** Creates answer; author = current_user; requires `question_id`. Validates text (present, ≤500 chars). Auth required.
- **update:** Updates answer by id. Auth required.
- **destroy:** Deletes answer by id. Auth required.
- **Params:** `answer_params` = `text`, `question_id` (flat).

---

## Jbuilders

### Questions
- **`_question.json.jbuilder`** (partial): Outputs `id`, `title`, `desc`, `author_id`, `created_at`, `updated_at`, and nested `author` with `id`, `email`, `name`.
- **`show.json.jbuilder`:** Root key `question` → partial with `@question`.
- **`index.json.jbuilder`:** Root key `questions` → array, each element from partial with each question.

### Answers
- **`_answer.json.jbuilder`** (partial): Outputs `id`, `text`, `question_id`, `author_id`, `created_at`, `updated_at`, and nested `author` with `id`, `email`, `name`.
- **`show.json.jbuilder`:** Root key `answer` → partial with `@answer`.
- **`index.json.jbuilder`:** Root key `answers` → array, each element from partial with each answer.

### User
- No jbuilder views. User JSON is rendered inline in RegistrationsController and SessionsController (`id`, `email`, plus `token` for auth responses).

---

## Endpoints

Base path: **`/api/v1`**. All question/answer endpoints expect **JSON** and (except auth) require **JWT** in `Authorization: Bearer <token>` (or app's configured header).

---

### Auth (no JWT required for signup/login)

| Method | Path | Params / Body | Response |
|--------|------|----------------|----------|
| **POST** | `/api/v1/signup` | Body: `email`, `password` (and optionally `password_confirmation`, `name`, etc. per Devise config) | **201**: `{ user: { id, email }, token }` — **422**: `{ errors: [...] }` |
| **POST** | `/api/v1/login` | Body: `email`, `password` | **200**: `{ user: { id, email }, token }` |
| **DELETE** | `/api/v1/logout` | (no body; auth via JWT) | **204** No Content |

---

### Questions

| Method | Path | Params / Body | Response |
|--------|------|----------------|----------|
| **GET** | `/api/v1/questions` | (optional query params; none required) | **200**: `{ questions: [ { id, title, desc, author_id, created_at, updated_at, author: { id, email, name } }, ... ] }` |
| **GET** | `/api/v1/questions/:id` | `:id` in path | **200**: `{ question: { ... } }` — **422**: `{ errors: [...] }` if not found |
| **POST** | `/api/v1/questions` | Body: `title` (required, ≤200), `desc` (optional, ≤500) | **201**: `{ question: { ... } }` — **422**: `{ errors: [...] }` |
| **PATCH/PUT** | `/api/v1/questions/:id` | Body: `title`, `desc` (same rules as create) | **200**: `{ question: { ... } }` — **422**: `{ errors: [...] }` |
| **DELETE** | `/api/v1/questions/:id` | `:id` in path | **204** No Content |

---

### Answers

| Method | Path | Params / Body | Response |
|--------|------|----------------|----------|
| **GET** | `/api/v1/answers` | **Required:** `question_id` (query or body) | **200**: `{ answers: [ { id, text, question_id, author_id, created_at, updated_at, author: { id, email, name } }, ... ] }` — **422**: `{ errors: [{ message: "question_id is required" }] }` or invalid question |
| **GET** | `/api/v1/answers/:id` | `:id` in path | **200**: `{ answer: { ... } }` — **422**: `{ errors: [...] }` if not found |
| **POST** | `/api/v1/answers` | **Required:** `text` (≤500), `question_id` (query or body) | **201**: `{ answer: { ... } }` — **422**: `{ errors: [...] }` (validation or invalid question_id) |
| **PATCH/PUT** | `/api/v1/answers/:id` | Body: `text` (optional, ≤500) | **200**: `{ answer: { ... } }` — **422**: `{ errors: [...] }` |
| **DELETE** | `/api/v1/answers/:id` | `:id` in path | **204** No Content |

---

### Users (not routed)

`UsersController` has **show** and **update** but there is no `resources :users` in `config/routes.rb`, so these are not currently reachable. If you add them (e.g. `resources :users, only: %i[show update]`), they would look like:

| Method | Path | Params / Body | Response |
|--------|------|----------------|----------|
| **GET** | `/api/v1/users/:id` | `:id` in path | **200**: user payload (would need a user show jbuilder or inline JSON) |
| **PATCH/PUT** | `/api/v1/users/:id` | Body: `user: { name, designation, team }` | **200**: updated user — **422**: `{ errors: [...] }` |

---

## Response types summary

- **JSON** for all API responses except **204 No Content** (logout, delete question, delete answer).
- Error responses use **422** for validation/not-found style errors, with body `{ errors: [...] }` (array of strings or `{ message: "..." }`).
