# API Endpoints

## /api/v1/subscriptions/verify
- **POST**: Verify Subscription

## /api/v1/subscriptions/status
- **GET**: Get Subscription Status

## /api/v1/auth/sync
- **POST**: Sync Firebase user with backend

## /api/v1/auth/link
- **POST**: Link social provider to anonymous account

## /api/v1/auth/merge
- **POST**: Merge anonymous account into social account

## /api/v1/bookmarks
- **POST**: Add a bookmark
- **DELETE**: Remove a bookmark
- **GET**: List bookmarks

## /api/v1/bookmarks/check
- **GET**: Check if a question is bookmarked

## /api/v1/user-exams/me
- **GET**: Get my exam (user context)

## /api/v1/user-exams/me/subjects
- **GET**: List subjects for my exam

## /api/v1/user-exams/me/subjects/{slug}
- **GET**: Get a single subject by slug

## /api/v1/user-exams/me/profile
- **GET**: Get my exam profile
- **PUT**: Save / update onboarding profile

## /api/v1/user-exams/me/profile/reset
- **POST**: Reset onboarding profile

## /api/v1/system-day/active
- **GET**: Get active system day

## /api/v1/system-day/today
- **POST**: Get or create today's system day

## /api/v1/flashcards/daily
- **GET**: Get daily flashcards

## /api/v1/flashcards/random
- **GET**: Get random flashcards

## /api/v1/statistics/dashboard
- **GET**: Get dashboard statistics

## /api/v1/statistics/streak
- **GET**: Get streak stats

## /api/v1/statistics/performance-trend
- **GET**: Get performance trend over time

## /api/v1/statistics/subject-analytics
- **GET**: Get per-subject accuracy and speed analytics

## /api/v1/statistics/difficulty-breakdown
- **GET**: Get accuracy breakdown by difficulty

## /api/v1/attempts
- **POST**: Start a quiz attempt

## /api/v1/attempts/{id}
- **GET**: Get attempt state (refresh recovery)
- **PATCH**: Autosave delta (question navigation)

## /api/v1/attempts/{id}/submit
- **POST**: Submit attempt for evaluation

## /api/v1/attempts/{id}/result
- **GET**: Fetch result after submission

## /api/v1/attempts/history
- **GET**: Get all attempts for current user

## /api/v1/attempts/history/completed
- **GET**: Get completed attempts for current user

## /api/v1/ai/chat
- **POST**: AI exam chat

## /api/v1/ai/chat/stream
- **POST**: AI exam chat — Server-Sent Events (streaming)

## /api/v1/ai/explain
- **POST**: Explain a question

## /api/v1/ai/explain/stream
- **POST**: Explain a question — Server-Sent Events (streaming)

## /api/v1/exams
- **POST**: Create a new exam
- **GET**: List all exams

## /api/v1/exams/{id}
- **GET**: Get exam by ID
- **PUT**: Update an exam
- **DELETE**: Soft-delete an exam

## /api/v1/exams/by-slug/{slug}
- **GET**: Get exam by slug

## /api/v1/exams/{id}/subjects
- **GET**: List all subjects for an exam
- **POST**: Add a subject to an exam

## /api/v1/exams/{id}/subjects/{subjectId}
- **GET**: Get a single subject
- **PATCH**: Update a subject
- **DELETE**: Soft-delete a subject

## /api/v1/questions
- **GET**: List all questions
- **POST**: Create a new question

## /api/v1/questions/{id}
- **GET**: Get a question by ID
- **PUT**: Update a question
- **DELETE**: Soft-delete a question

