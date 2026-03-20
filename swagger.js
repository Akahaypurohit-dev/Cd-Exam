
window.onload = function() {
  // Build a system
  var url = window.location.search.match(/url=([^&]+)/);
  if (url && url.length > 1) {
    url = decodeURIComponent(url[1]);
  } else {
    url = window.location.origin;
  }
  var options = {
  "swaggerDoc": {
    "openapi": "3.0.0",
    "info": {
      "title": "Exam App API",
      "version": "1.0.0",
      "description": "Multi-tenant exam management backend — Express.js + TypeScript"
    },
    "components": {
      "securitySchemes": {
        "bearerAuth": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "JWT",
          "description": "Firebase ID token — obtain via Firebase Auth SDK on the client."
        }
      },
      "schemas": {
        "SyncResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "userId": {
              "type": "string",
              "example": "65f1a... "
            },
            "userExamId": {
              "type": "string",
              "example": "65f1b... "
            },
            "isNewUser": {
              "type": "boolean"
            }
          },
          "required": [
            "success",
            "userId",
            "userExamId",
            "isNewUser"
          ]
        },
        "ExamResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "nullable": true
            }
          },
          "required": [
            "success"
          ],
          "description": "Standard exam API response envelope"
        },
        "ExamSubjectResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "nullable": true
            }
          },
          "required": [
            "success"
          ],
          "description": "Standard single-subject response envelope.",
          "example": {
            "success": true,
            "data": {
              "id": "64ab5678ef1234901234dcba",
              "examId": "64ab1234ef5678901234abcd",
              "name": "Project Management",
              "slug": "project-management",
              "isActive": true,
              "metadata": {
                "weight": "40%"
              },
              "createdAt": "2025-01-01T00:00:00.000Z"
            }
          }
        },
        "ExamSubjectListResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "array",
              "items": {
                "nullable": true
              }
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "List of exam subjects scoped to the parent exam.",
          "example": {
            "success": true,
            "data": [
              {
                "id": "64ab5678ef1234901234dcba",
                "name": "Project Management",
                "slug": "project-management"
              },
              {
                "id": "64ab5679ef1234901234dcbb",
                "name": "Agile Development",
                "slug": "agile-development"
              }
            ]
          }
        },
        "BookmarkResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "bookmark": {
              "nullable": true
            },
            "message": {
              "type": "string"
            }
          },
          "required": [
            "success"
          ],
          "description": "Standard bookmark API response"
        },
        "CreateExamBody": {
          "type": "object",
          "properties": {
            "name": {
              "type": "string",
              "minLength": 1,
              "description": "Full display name of the exam. The URL slug is derived from this.",
              "example": "CAPM"
            },
            "org": {
              "type": "string",
              "description": "Certifying organisation or body.",
              "example": "PMI"
            },
            "isActive": {
              "type": "boolean",
              "default": true,
              "description": "Whether the exam is live/visible. Defaults to true.",
              "example": true
            },
            "metadata": {
              "type": "object",
              "additionalProperties": {
                "nullable": true
              },
              "default": {},
              "description": "Free-form key-value metadata (URLs, passing score, etc.).",
              "example": {
                "url": "https://www.pmi.org/certifications/capm",
                "passingScore": 70,
                "examDuration": "3 hours"
              }
            },
            "subjects": {
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/InlineSubject"
              },
              "default": [],
              "description": "Optional array of subjects to bulk-create alongside the exam in one atomic transaction. Slugs are auto-generated. If any subject conflicts, the whole request is rolled back.",
              "example": [
                {
                  "name": "Project Management",
                  "metadata": {
                    "weight": "40%"
                  }
                },
                {
                  "name": "Agile Development",
                  "metadata": {
                    "weight": "30%"
                  }
                }
              ]
            }
          },
          "required": [
            "name"
          ]
        },
        "InlineSubject": {
          "type": "object",
          "properties": {
            "name": {
              "type": "string",
              "minLength": 1,
              "description": "Human-readable subject name. Slug is auto-generated from this.",
              "example": "Project Management"
            },
            "weightage": {
              "type": "integer",
              "minimum": 0,
              "maximum": 100,
              "default": 0,
              "description": "Weightage of the subject.",
              "example": 40
            },
            "isActive": {
              "type": "boolean",
              "default": true,
              "description": "Whether this subject is active. Defaults to true.",
              "example": true
            },
            "metadata": {
              "type": "object",
              "additionalProperties": {
                "nullable": true
              },
              "default": {},
              "description": "Free-form key-value metadata bag for extended subject info.",
              "example": {
                "weight": "40%",
                "syllabusUrl": "https://pmi.org/capm/syllabus"
              }
            }
          },
          "required": [
            "name"
          ]
        },
        "UpdateExamBody": {
          "type": "object",
          "properties": {
            "name": {
              "type": "string",
              "minLength": 1,
              "description": "New exam name. Will regenerate the exam slug.",
              "example": "CAPM 2025"
            },
            "org": {
              "type": "string",
              "description": "Certifying organisation or body.",
              "example": "PMI"
            },
            "isActive": {
              "type": "boolean",
              "description": "Toggle exam visibility.",
              "example": false
            },
            "metadata": {
              "type": "object",
              "additionalProperties": {
                "nullable": true
              },
              "default": {},
              "description": "Merged metadata update.",
              "example": {
                "passingScore": 75
              }
            }
          }
        },
        "CreateExamSubjectBody": {
          "type": "object",
          "properties": {
            "name": {
              "type": "string",
              "minLength": 1,
              "description": "Subject name. Slug is auto-generated from this value.",
              "example": "Agile Development"
            },
            "weightage": {
              "type": "integer",
              "minimum": 0,
              "maximum": 100,
              "default": 0,
              "description": "Weightage of the subject.",
              "example": 40
            },
            "isActive": {
              "type": "boolean",
              "default": true,
              "description": "Activate or deactivate the subject on creation.",
              "example": true
            },
            "metadata": {
              "type": "object",
              "additionalProperties": {
                "nullable": true
              },
              "default": {},
              "description": "Free-form key-value metadata bag for extended subject info.",
              "example": {
                "weight": "40%",
                "syllabusUrl": "https://pmi.org/capm/syllabus"
              }
            }
          },
          "required": [
            "name"
          ]
        },
        "UpdateExamSubjectBody": {
          "type": "object",
          "properties": {
            "name": {
              "type": "string",
              "minLength": 1,
              "description": "New subject name. Updates the slug automatically.",
              "example": "Agile & Scrum"
            },
            "weightage": {
              "type": "integer",
              "minimum": 0,
              "maximum": 100,
              "default": 0,
              "description": "Weightage of the subject.",
              "example": 40
            },
            "examId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "Provide a different exam ObjectId to move this subject to another exam.",
              "example": "64ab9999ef5678901234ffff"
            },
            "isActive": {
              "type": "boolean",
              "description": "Toggle subject active status.",
              "example": false
            },
            "metadata": {
              "type": "object",
              "additionalProperties": {
                "nullable": true
              },
              "default": {},
              "description": "Free-form key-value metadata bag for extended subject info.",
              "example": {
                "weight": "40%",
                "syllabusUrl": "https://pmi.org/capm/syllabus"
              }
            }
          }
        },
        "AddBookmarkBody": {
          "type": "object",
          "properties": {
            "questionId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "Question ObjectId"
            }
          },
          "required": [
            "questionId"
          ]
        },
        "RemoveBookmarkBody": {
          "type": "object",
          "properties": {
            "questionId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "Question ObjectId"
            }
          },
          "required": [
            "questionId"
          ]
        },
        "SaveProfileBody": {
          "type": "object",
          "properties": {
            "proficiencyLevel": {
              "type": "string",
              "enum": [
                "Beginner",
                "Intermediate",
                "Advanced"
              ],
              "description": "Self-assessed skill level.",
              "example": "Intermediate"
            },
            "targetScoreGoal": {
              "type": "string",
              "enum": [
                "Passing",
                "HighPass",
                "Mastery"
              ],
              "description": "Score goal for this exam.",
              "example": "HighPass"
            },
            "preferredStudyTime": {
              "type": "string",
              "enum": [
                "Morning",
                "Afternoon",
                "Evening"
              ],
              "description": "When the user prefers to study.",
              "example": "Morning"
            },
            "focusAreas": {
              "type": "array",
              "items": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24
              },
              "description": "Array of ExamSubject ObjectIds the user wants to prioritise.",
              "example": [
                "64ab1234ef5678901234abcd"
              ]
            },
            "examDate": {
              "type": "string",
              "format": "date-time",
              "description": "Planned exam date (ISO 8601).",
              "example": "2025-06-15T00:00:00.000Z"
            },
            "dailyQuestionGoal": {
              "type": "integer",
              "minimum": 1,
              "maximum": 200,
              "description": "Number of questions the user aims to answer per day.",
              "example": 20
            }
          }
        }
      },
      "parameters": {}
    },
    "paths": {
      "/api/v1/auth/sync": {
        "post": {
          "tags": [
            "Authentication"
          ],
          "summary": "Sync Firebase user with backend",
          "description": "Resolves Firebase identity to backend account and exam-scoping. Handles account merging.",
          "security": [
            {
              "bearerAuth": []
            }
          ],
          "parameters": [
            {
              "in": "header",
              "name": "x-exam-app",
              "required": true,
              "schema": {
                "type": "string"
              },
              "description": "Exam slug (tenant identifier)"
            },
            {
              "in": "header",
              "name": "x-previous-user-id",
              "required": false,
              "schema": {
                "type": "string"
              },
              "description": "User ID of an old anonymous account to merge from"
            }
          ],
          "responses": {
            "200": {
              "description": "Identity synchronized successfully",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/SyncResponse"
                  }
                }
              }
            },
            "401": {
              "description": "Unauthorized or token verification failed"
            }
          }
        }
      },
      "/api/v1/exams": {
        "post": {
          "tags": [
            "Exams"
          ],
          "summary": "Create a new exam",
          "description": "Creates a new exam. `slug` is auto-generated from `name` — do **not** send it. Pass an optional `subjects[]` array to bulk-create subjects in the same atomic transaction. If any subject slug conflicts, the whole operation is rolled back.",
          "requestBody": {
            "description": "Exam creation payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/CreateExamBody"
                }
              }
            }
          },
          "responses": {
            "201": {
              "description": "Exam (and optional subjects) created successfully.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamResponse"
                  }
                }
              }
            },
            "400": {
              "description": "Duplicate subject name in the subjects[] payload."
            },
            "409": {
              "description": "An exam with the generated slug already exists."
            }
          }
        },
        "get": {
          "tags": [
            "Exams"
          ],
          "summary": "List all exams",
          "description": "Returns all active exams sorted by creation date descending.",
          "responses": {
            "200": {
              "description": "Paginated exam list.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "type": "array",
                        "items": {
                          "nullable": true
                        }
                      }
                    },
                    "required": [
                      "success",
                      "data"
                    ],
                    "example": {
                      "success": true,
                      "data": []
                    }
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/exams/{id}": {
        "get": {
          "tags": [
            "Exams"
          ],
          "summary": "Get exam by ID",
          "description": "Returns a single exam by MongoDB ObjectId. The response includes all active subjects scoped to this exam.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Exam found — includes subjects[].",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Exam not found."
            }
          }
        },
        "put": {
          "tags": [
            "Exams"
          ],
          "summary": "Update an exam",
          "description": "Updates exam fields. Changing `name` will regenerate the slug automatically. Subjects are managed separately via `/exams/:id/subjects`.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "requestBody": {
            "description": "Fields to update (all optional).",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/UpdateExamBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Updated exam with its subjects.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Exam not found."
            },
            "409": {
              "description": "Slug conflict after name change."
            }
          }
        },
        "delete": {
          "tags": [
            "Exams"
          ],
          "summary": "Soft-delete an exam",
          "description": "Soft-deletes the exam and **all** its associated subjects (sets `isActive: false`, `deletedAt: now`). Restored via reactivation — data is retained for 30 days (TTL index).",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "{ success: true }"
            },
            "404": {
              "description": "Exam not found."
            }
          }
        }
      },
      "/api/v1/exams/by-slug/{slug}": {
        "get": {
          "tags": [
            "Exams"
          ],
          "summary": "Get exam by slug",
          "description": "Returns a single exam by its URL slug. Includes all active subjects.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 1,
                "example": "capm-2025",
                "description": "URL slug of the exam"
              },
              "required": true,
              "description": "URL slug of the exam",
              "name": "slug",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Exam found — includes subjects[].",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Exam not found."
            }
          }
        }
      },
      "/api/v1/exams/{id}/subjects": {
        "get": {
          "tags": [
            "Exam Subjects"
          ],
          "summary": "List all subjects for an exam",
          "description": "Returns all **active** subjects that belong to the given exam. Each subject is uniquely identified by the compound `{ examId, slug }` — the same subject name can exist across different exams with different syllabi.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Array of subject documents.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamSubjectListResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Parent exam not found."
            }
          }
        },
        "post": {
          "tags": [
            "Exam Subjects"
          ],
          "summary": "Add a subject to an exam",
          "description": "Creates a **single** subject scoped to the given exam. For bulk creation, use the `subjects[]` field when creating the exam itself. `slug` is auto-generated from `name` — do not send it. Returns 409 if a subject with the same slug already exists in this exam.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "requestBody": {
            "description": "Subject creation payload.",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/CreateExamSubjectBody"
                }
              }
            }
          },
          "responses": {
            "201": {
              "description": "Subject created.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamSubjectResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Parent exam not found."
            },
            "409": {
              "description": "Subject with the same slug already exists in this exam."
            }
          }
        }
      },
      "/api/v1/exams/{id}/subjects/{subjectId}": {
        "get": {
          "tags": [
            "Exam Subjects"
          ],
          "summary": "Get a single subject",
          "description": "Returns a specific subject by its ObjectId, validated to belong to the given exam. Returns 404 if the subject exists but belongs to a different exam.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            },
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab5678ef1234901234dcba",
                "description": "ExamSubject ObjectId"
              },
              "required": true,
              "description": "ExamSubject ObjectId",
              "name": "subjectId",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Subject document.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamSubjectResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Subject not found or does not belong to this exam."
            }
          }
        },
        "patch": {
          "tags": [
            "Exam Subjects"
          ],
          "summary": "Update a subject",
          "description": "Partially updates a subject. All fields are optional:\n- `name` → slug is regenerated automatically\n- `examId` → moves the subject to a different exam (validated to exist)\n- `metadata` → updated in place\n- `isActive` → toggles visibility without deleting",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            },
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab5678ef1234901234dcba",
                "description": "ExamSubject ObjectId"
              },
              "required": true,
              "description": "ExamSubject ObjectId",
              "name": "subjectId",
              "in": "path"
            }
          ],
          "requestBody": {
            "description": "Partial subject update.",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/UpdateExamSubjectBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Updated subject document.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/ExamSubjectResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Subject or target exam not found."
            }
          }
        },
        "delete": {
          "tags": [
            "Exam Subjects"
          ],
          "summary": "Soft-delete a subject",
          "description": "Soft-deletes the subject (`isActive: false`, `deletedAt: now`). Data is retained for 30 days by the TTL index before permanent removal.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab1234ef5678901234abcd",
                "description": "Exam ObjectId"
              },
              "required": true,
              "description": "Exam ObjectId",
              "name": "id",
              "in": "path"
            },
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "example": "64ab5678ef1234901234dcba",
                "description": "ExamSubject ObjectId"
              },
              "required": true,
              "description": "ExamSubject ObjectId",
              "name": "subjectId",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "{ success: true }"
            },
            "404": {
              "description": "Subject not found."
            }
          }
        }
      },
      "/api/v1/bookmarks": {
        "post": {
          "tags": [
            "Bookmarks"
          ],
          "summary": "Add a bookmark",
          "description": "Add a bookmark for the current user exam context.",
          "requestBody": {
            "description": "Bookmark creation payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/AddBookmarkBody"
                }
              }
            }
          },
          "responses": {
            "201": {
              "description": "Bookmark created successfully.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/BookmarkResponse"
                  }
                }
              }
            },
            "400": {
              "description": "Bad Request"
            },
            "404": {
              "description": "Question not found"
            }
          }
        },
        "delete": {
          "tags": [
            "Bookmarks"
          ],
          "summary": "Remove a bookmark",
          "description": "Removes a bookmark for the current user exam context.",
          "requestBody": {
            "description": "Bookmark removal payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/RemoveBookmarkBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Successful operation",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      }
                    },
                    "required": [
                      "success"
                    ]
                  }
                }
              }
            },
            "400": {
              "description": "Bad Request"
            }
          }
        },
        "get": {
          "tags": [
            "Bookmarks"
          ],
          "summary": "List bookmarks",
          "description": "List user bookmarks paginated.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "pattern": "^\\d+$",
                "description": "Page number"
              },
              "required": false,
              "description": "Page number",
              "name": "page",
              "in": "query"
            },
            {
              "schema": {
                "type": "string",
                "pattern": "^\\d+$",
                "description": "Items per page"
              },
              "required": false,
              "description": "Items per page",
              "name": "limit",
              "in": "query"
            }
          ],
          "responses": {
            "200": {
              "description": "Paginated user bookmarks.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "items": {
                        "type": "array",
                        "items": {
                          "nullable": true
                        }
                      },
                      "page": {
                        "type": "number"
                      },
                      "limit": {
                        "type": "number"
                      },
                      "total": {
                        "type": "number"
                      }
                    },
                    "required": [
                      "success",
                      "items",
                      "page",
                      "limit",
                      "total"
                    ]
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/bookmarks/check": {
        "get": {
          "tags": [
            "Bookmarks"
          ],
          "summary": "Check if a question is bookmarked",
          "description": "Returns boolean reflecting whether the current user exam has bookmarked a specific question.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "description": "Question ObjectId"
              },
              "required": true,
              "description": "Question ObjectId",
              "name": "questionId",
              "in": "query"
            }
          ],
          "responses": {
            "200": {
              "description": "Check boolean result.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "bookmarked": {
                        "type": "boolean"
                      }
                    },
                    "required": [
                      "success",
                      "bookmarked"
                    ]
                  }
                }
              }
            },
            "400": {
              "description": "Bad Request"
            }
          }
        }
      },
      "/api/v1/user-exams/me": {
        "get": {
          "tags": [
            "UserExam"
          ],
          "summary": "Get my exam (user context)",
          "description": "Returns the authenticated user's `UserExam` record with the parent exam details populated. Requires `x-exam-id` header (exam slug) for tenant resolution.",
          "responses": {
            "200": {
              "description": "UserExam with populated exam details.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "nullable": true
                      }
                    },
                    "required": [
                      "success"
                    ]
                  }
                }
              }
            },
            "401": {
              "description": "Missing or invalid auth / exam context."
            },
            "404": {
              "description": "User has not joined this exam."
            }
          }
        }
      },
      "/api/v1/user-exams/me/subjects": {
        "get": {
          "tags": [
            "UserExam"
          ],
          "summary": "List subjects for my exam",
          "description": "Returns `{ name, slug, weightage }` for every subject in the current exam app.",
          "responses": {
            "200": {
              "description": "Array of exam subjects.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "type": "array",
                        "items": {
                          "nullable": true
                        }
                      }
                    },
                    "required": [
                      "success",
                      "data"
                    ]
                  }
                }
              }
            },
            "404": {
              "description": "Exam not found."
            }
          }
        }
      },
      "/api/v1/user-exams/me/subjects/{slug}": {
        "get": {
          "tags": [
            "UserExam"
          ],
          "summary": "Get a single subject by slug",
          "description": "Returns `{ name, slug, weightage }` for one subject in the current exam.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 1,
                "example": "project-management",
                "description": "URL slug of the exam subject"
              },
              "required": true,
              "description": "URL slug of the exam subject",
              "name": "slug",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Subject found.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "nullable": true
                      }
                    },
                    "required": [
                      "success"
                    ]
                  }
                }
              }
            },
            "404": {
              "description": "Subject not found."
            }
          }
        }
      },
      "/api/v1/user-exams/me/profile": {
        "get": {
          "tags": [
            "UserExam"
          ],
          "summary": "Get my exam profile",
          "description": "Returns the user's `UserExamProfile` for the current exam. Returns a stub `{ userExamId, onboardingCompleted: false }` if no profile exists yet.",
          "responses": {
            "200": {
              "description": "UserExamProfile document (or empty stub).",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "nullable": true
                      }
                    },
                    "required": [
                      "success"
                    ]
                  }
                }
              }
            },
            "404": {
              "description": "User not enrolled in this exam."
            }
          }
        },
        "put": {
          "tags": [
            "UserExam"
          ],
          "summary": "Save / update onboarding profile",
          "description": "Creates or partially updates the user's onboarding profile. Sets `onboardingCompleted: true` automatically. All fields are optional for partial updates.",
          "requestBody": {
            "description": "Profile fields to save.",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/SaveProfileBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Updated UserExamProfile.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "nullable": true
                      }
                    },
                    "required": [
                      "success"
                    ]
                  }
                }
              }
            },
            "404": {
              "description": "User not enrolled in this exam."
            }
          }
        }
      },
      "/api/v1/user-exams/me/profile/reset": {
        "post": {
          "tags": [
            "UserExam"
          ],
          "summary": "Reset onboarding profile",
          "description": "Clears all learner preference and goal fields. The `UserExamProfile` record is retained but `onboardingCompleted` is reset to false.",
          "responses": {
            "200": {
              "description": "Reset UserExamProfile.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "nullable": true
                      }
                    },
                    "required": [
                      "success"
                    ]
                  }
                }
              }
            },
            "404": {
              "description": "Profile not found."
            }
          }
        }
      }
    }
  },
  "customOptions": {}
};
  url = options.swaggerUrl || url
  var urls = options.swaggerUrls
  var customOptions = options.customOptions
  var spec1 = options.swaggerDoc
  var swaggerOptions = {
    spec: spec1,
    url: url,
    urls: urls,
    dom_id: '#swagger-ui',
    deepLinking: true,
    presets: [
      SwaggerUIBundle.presets.apis,
      SwaggerUIStandalonePreset
    ],
    plugins: [
      SwaggerUIBundle.plugins.DownloadUrl
    ],
    layout: "StandaloneLayout"
  }
  for (var attrname in customOptions) {
    swaggerOptions[attrname] = customOptions[attrname];
  }
  var ui = SwaggerUIBundle(swaggerOptions)

  if (customOptions.oauth) {
    ui.initOAuth(customOptions.oauth)
  }

  if (customOptions.preauthorizeApiKey) {
    const key = customOptions.preauthorizeApiKey.authDefinitionKey;
    const value = customOptions.preauthorizeApiKey.apiKeyValue;
    if (!!key && !!value) {
      const pid = setInterval(() => {
        const authorized = ui.preauthorizeApiKey(key, value);
        if(!!authorized) clearInterval(pid);
      }, 500)

    }
  }

  if (customOptions.authAction) {
    ui.authActions.authorize(customOptions.authAction)
  }

  window.ui = ui
}
