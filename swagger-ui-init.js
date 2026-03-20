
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
    "security": [
      {
        "bearerAuth": [],
        "xExamAppAuth": [],
        "xPreviousUserAuth": []
      }
    ],
    "components": {
      "securitySchemes": {
        "bearerAuth": {
          "type": "http",
          "scheme": "bearer",
          "bearerFormat": "JWT",
          "description": "Firebase ID token — obtain via Firebase Auth SDK on the client."
        },
        "xExamAppAuth": {
          "type": "apiKey",
          "in": "header",
          "name": "x-exam-app",
          "description": "Exam slug (tenant identifier)"
        },
        "xPreviousUserAuth": {
          "type": "apiKey",
          "in": "header",
          "name": "x-previous-user-id",
          "description": "Optional: User ID of an old anonymous account to merge from (used mainly for /auth/sync)"
        }
      },
      "schemas": {
        "SyncResponse": {
          "type": "object",
          "properties": {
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
            },
            "role": {
              "type": "string"
            }
          },
          "required": [
            "userId",
            "userExamId",
            "isNewUser",
            "role"
          ]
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
        "SystemDayResponse": {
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
          "description": "SystemDay API response envelope"
        },
        "DailyFlashcardResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "array",
              "items": {
                "$ref": "#/components/schemas/FlashcardItem"
              }
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Daily personalised flashcard set"
        },
        "FlashcardItem": {
          "type": "object",
          "properties": {
            "questionId": {
              "type": "string",
              "example": "64ab1234ef5678901234abcd"
            },
            "text": {
              "type": "string",
              "description": "Explanation of the question",
              "example": "PMBOK stands for Project Management Body of Knowledge."
            },
            "question": {
              "type": "string"
            },
            "options": {
              "type": "array",
              "items": {
                "type": "string"
              }
            },
            "answer": {
              "type": "string"
            },
            "tags": {
              "type": "array",
              "items": {
                "type": "string"
              }
            },
            "type": {
              "type": "string",
              "example": "MCQ"
            },
            "source": {
              "type": "string",
              "enum": [
                "bookmark",
                "random"
              ],
              "description": "Whether this card came from a user bookmark or was randomly selected"
            }
          },
          "required": [
            "questionId",
            "text",
            "question",
            "options",
            "answer",
            "tags",
            "type",
            "source"
          ]
        },
        "DashboardStatsResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "global": {
                  "type": "object",
                  "properties": {
                    "totalQuizzes": {
                      "type": "number"
                    },
                    "totalQuestions": {
                      "type": "number"
                    },
                    "totalCorrect": {
                      "type": "number"
                    },
                    "totalWrong": {
                      "type": "number"
                    },
                    "totalSkipped": {
                      "type": "number"
                    },
                    "accuracy": {
                      "type": "number",
                      "description": "0–100 percentage"
                    },
                    "lastActivityAt": {
                      "type": "string",
                      "nullable": true,
                      "format": "date-time"
                    }
                  },
                  "required": [
                    "totalQuizzes",
                    "totalQuestions",
                    "totalCorrect",
                    "totalWrong",
                    "totalSkipped",
                    "accuracy",
                    "lastActivityAt"
                  ]
                },
                "charts": {
                  "type": "object",
                  "properties": {
                    "dailyActivity": {
                      "type": "array",
                      "items": {
                        "type": "object",
                        "properties": {
                          "date": {
                            "type": "string"
                          },
                          "questionsAnswered": {
                            "type": "number"
                          },
                          "quizzesCompleted": {
                            "type": "number"
                          }
                        },
                        "required": [
                          "date",
                          "questionsAnswered",
                          "quizzesCompleted"
                        ]
                      }
                    },
                    "subjectPerformance": {
                      "type": "array",
                      "items": {
                        "type": "object",
                        "properties": {
                          "subject": {
                            "type": "string"
                          },
                          "total": {
                            "type": "number"
                          },
                          "accuracy": {
                            "type": "number"
                          }
                        },
                        "required": [
                          "subject",
                          "total",
                          "accuracy"
                        ]
                      }
                    },
                    "weakestSubjects": {
                      "type": "array",
                      "items": {
                        "type": "object",
                        "properties": {
                          "subject": {
                            "type": "string"
                          },
                          "total": {
                            "type": "number"
                          },
                          "accuracy": {
                            "type": "number"
                          }
                        },
                        "required": [
                          "subject",
                          "total",
                          "accuracy"
                        ]
                      }
                    }
                  },
                  "required": [
                    "dailyActivity",
                    "subjectPerformance",
                    "weakestSubjects"
                  ]
                }
              },
              "required": [
                "global",
                "charts"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Aggregated global stats and chart data"
        },
        "StreakStatsResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "currentStreak": {
                  "type": "number",
                  "description": "Consecutive active days up to today"
                },
                "longestStreak": {
                  "type": "number",
                  "description": "Longest streak in the trailing 90-day window"
                },
                "todayActive": {
                  "type": "boolean",
                  "description": "Whether the user has already streaked today"
                },
                "last30Days": {
                  "type": "array",
                  "items": {
                    "type": "object",
                    "properties": {
                      "date": {
                        "type": "string",
                        "format": "date"
                      },
                      "hasActivity": {
                        "type": "boolean"
                      }
                    },
                    "required": [
                      "date",
                      "hasActivity"
                    ]
                  },
                  "description": "Chronological activity heatmap for the last 30 study days"
                }
              },
              "required": [
                "currentStreak",
                "longestStreak",
                "todayActive",
                "last30Days"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Study streak statistics and heatmap"
        },
        "PerformanceTrendResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "days": {
                  "type": "number"
                },
                "trendDirection": {
                  "type": "string",
                  "enum": [
                    "improving",
                    "declining",
                    "stable"
                  ]
                },
                "items": {
                  "type": "array",
                  "items": {
                    "type": "object",
                    "properties": {
                      "date": {
                        "type": "string",
                        "format": "date"
                      },
                      "avgAccuracy": {
                        "type": "number",
                        "description": "Average quiz percentage score for this day"
                      },
                      "totalQuestions": {
                        "type": "number"
                      },
                      "quizzesCompleted": {
                        "type": "number"
                      },
                      "avgTimeTakenSeconds": {
                        "type": "number"
                      }
                    },
                    "required": [
                      "date",
                      "avgAccuracy",
                      "totalQuestions",
                      "quizzesCompleted",
                      "avgTimeTakenSeconds"
                    ]
                  }
                }
              },
              "required": [
                "days",
                "trendDirection",
                "items"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Daily aggregated quiz performance over a configurable time window"
        },
        "SubjectAnalyticsResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "array",
              "items": {
                "type": "object",
                "properties": {
                  "subject": {
                    "type": "string",
                    "description": "examSubjectSlug identifier"
                  },
                  "total": {
                    "type": "number"
                  },
                  "correct": {
                    "type": "number"
                  },
                  "wrong": {
                    "type": "number"
                  },
                  "skipped": {
                    "type": "number"
                  },
                  "accuracy": {
                    "type": "number",
                    "description": "0–100 percentage"
                  },
                  "avgTimePerQuestion": {
                    "type": "number",
                    "nullable": true,
                    "description": "Average seconds per question for this subject — null if no attempts yet"
                  }
                },
                "required": [
                  "subject",
                  "total",
                  "correct",
                  "wrong",
                  "skipped",
                  "accuracy",
                  "avgTimePerQuestion"
                ]
              }
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Per-subject accuracy and speed analytics — suitable for a speed-vs-accuracy scatter chart"
        },
        "DifficultyBreakdownResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "array",
              "items": {
                "type": "object",
                "properties": {
                  "difficulty": {
                    "type": "string",
                    "nullable": true,
                    "description": "easy | medium | hard | null (untagged)"
                  },
                  "total": {
                    "type": "number"
                  },
                  "correct": {
                    "type": "number"
                  },
                  "accuracy": {
                    "type": "number",
                    "description": "0–100 percentage"
                  },
                  "avgTimePerQuestion": {
                    "type": "number"
                  }
                },
                "required": [
                  "difficulty",
                  "total",
                  "correct",
                  "accuracy",
                  "avgTimePerQuestion"
                ]
              }
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Question attempt counts and accuracy grouped by difficulty band"
        },
        "AttemptStartResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "attemptId": {
                  "type": "string"
                },
                "expiresAt": {
                  "type": "string",
                  "format": "date-time"
                },
                "durationSeconds": {
                  "type": "number"
                },
                "questions": {
                  "type": "array",
                  "items": {
                    "type": "object",
                    "properties": {
                      "id": {
                        "type": "string"
                      },
                      "question": {
                        "type": "string"
                      },
                      "options": {
                        "type": "array",
                        "items": {
                          "type": "string"
                        }
                      },
                      "examSubjectSlug": {
                        "type": "string"
                      },
                      "type": {
                        "type": "string"
                      }
                    },
                    "required": [
                      "id",
                      "question",
                      "options",
                      "examSubjectSlug",
                      "type"
                    ]
                  }
                }
              },
              "required": [
                "attemptId",
                "expiresAt",
                "durationSeconds",
                "questions"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Attempt started — includes sanitized questions (no correct answers)"
        },
        "AutosaveResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "saved": {
                  "type": "boolean"
                },
                "autoSubmitted": {
                  "type": "boolean"
                }
              },
              "required": [
                "saved"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Delta saved or timeout triggered auto-submit"
        },
        "SubmitResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "attemptId": {
                  "type": "string"
                },
                "totalQuestions": {
                  "type": "number"
                },
                "correct": {
                  "type": "number"
                },
                "wrong": {
                  "type": "number"
                },
                "skipped": {
                  "type": "number"
                },
                "percentage": {
                  "type": "number"
                },
                "timeTakenSeconds": {
                  "type": "number"
                },
                "submittedAt": {
                  "type": "string",
                  "format": "date-time"
                },
                "perQuestion": {
                  "type": "array",
                  "items": {
                    "type": "object",
                    "properties": {
                      "questionId": {
                        "type": "string"
                      },
                      "selectedOption": {
                        "type": "string",
                        "nullable": true
                      },
                      "correctOption": {
                        "type": "string"
                      },
                      "isCorrect": {
                        "type": "boolean"
                      },
                      "timeSpent": {
                        "type": "number"
                      },
                      "explanation": {
                        "type": "string",
                        "nullable": true,
                        "description": "Explanation for the correct answer (populated on result and completed history routes)"
                      }
                    },
                    "required": [
                      "questionId",
                      "selectedOption",
                      "correctOption",
                      "isCorrect",
                      "timeSpent",
                      "explanation"
                    ]
                  }
                }
              },
              "required": [
                "attemptId",
                "totalQuestions",
                "correct",
                "wrong",
                "skipped",
                "percentage",
                "timeTakenSeconds",
                "submittedAt",
                "perQuestion"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ],
          "description": "Evaluation result after submit"
        },
        "AttemptHistoryResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "data": {
              "type": "object",
              "properties": {
                "page": {
                  "type": "number"
                },
                "limit": {
                  "type": "number"
                },
                "total": {
                  "type": "number"
                },
                "activeStudyDayKey": {
                  "type": "string"
                },
                "timezone": {
                  "type": "string"
                },
                "requestedAt": {
                  "type": "string",
                  "format": "date-time"
                },
                "requestedAtServer": {
                  "type": "string",
                  "format": "date-time"
                },
                "items": {
                  "type": "array",
                  "items": {
                    "type": "object",
                    "properties": {
                      "attemptId": {
                        "type": "string"
                      },
                      "status": {
                        "type": "string"
                      },
                      "quizTemplateId": {
                        "type": "string",
                        "nullable": true
                      },
                      "studyDayKey": {
                        "type": "string"
                      },
                      "startedAt": {
                        "type": "string",
                        "format": "date-time"
                      },
                      "startedAtServer": {
                        "type": "string",
                        "format": "date-time"
                      },
                      "expiresAt": {
                        "type": "string",
                        "format": "date-time"
                      },
                      "expiresAtServer": {
                        "type": "string",
                        "format": "date-time"
                      },
                      "evaluatedAt": {
                        "type": "string",
                        "nullable": true,
                        "format": "date-time"
                      },
                      "evaluatedAtServer": {
                        "type": "string",
                        "nullable": true,
                        "format": "date-time"
                      },
                      "durationSeconds": {
                        "type": "number"
                      },
                      "submitSource": {
                        "type": "string",
                        "nullable": true,
                        "enum": [
                          "manual",
                          "timeout",
                          null
                        ]
                      },
                      "result": {
                        "type": "object",
                        "nullable": true,
                        "properties": {
                          "totalQuestions": {
                            "type": "number"
                          },
                          "correct": {
                            "type": "number"
                          },
                          "wrong": {
                            "type": "number"
                          },
                          "skipped": {
                            "type": "number"
                          },
                          "percentage": {
                            "type": "number"
                          },
                          "timeTakenSeconds": {
                            "type": "number"
                          },
                          "submittedAt": {
                            "type": "string",
                            "format": "date-time"
                          },
                          "submittedAtServer": {
                            "type": "string",
                            "format": "date-time"
                          }
                        },
                        "required": [
                          "totalQuestions",
                          "correct",
                          "wrong",
                          "skipped",
                          "percentage",
                          "timeTakenSeconds",
                          "submittedAt",
                          "submittedAtServer"
                        ]
                      },
                      "questions": {
                        "type": "array",
                        "items": {
                          "type": "object",
                          "properties": {
                            "questionId": {
                              "type": "string"
                            },
                            "question": {
                              "type": "string"
                            },
                            "options": {
                              "type": "array",
                              "items": {
                                "type": "string"
                              }
                            },
                            "examSubjectSlug": {
                              "type": "string",
                              "nullable": true
                            },
                            "type": {
                              "type": "string"
                            },
                            "selectedOption": {
                              "type": "string",
                              "nullable": true
                            },
                            "correctOption": {
                              "type": "string",
                              "nullable": true
                            },
                            "isCorrect": {
                              "type": "boolean",
                              "nullable": true
                            },
                            "timeSpent": {
                              "type": "number"
                            },
                            "visits": {
                              "type": "number"
                            },
                            "markedForReview": {
                              "type": "boolean"
                            },
                            "explanation": {
                              "type": "string",
                              "nullable": true,
                              "description": "Explanation for the correct answer — null for IN_PROGRESS attempts"
                            }
                          },
                          "required": [
                            "questionId",
                            "question",
                            "options",
                            "examSubjectSlug",
                            "type",
                            "selectedOption",
                            "correctOption",
                            "isCorrect",
                            "timeSpent",
                            "visits",
                            "markedForReview",
                            "explanation"
                          ]
                        }
                      }
                    },
                    "required": [
                      "attemptId",
                      "status",
                      "quizTemplateId",
                      "studyDayKey",
                      "startedAt",
                      "startedAtServer",
                      "expiresAt",
                      "expiresAtServer",
                      "evaluatedAt",
                      "evaluatedAtServer",
                      "durationSeconds",
                      "submitSource",
                      "result",
                      "questions"
                    ]
                  }
                }
              },
              "required": [
                "page",
                "limit",
                "total",
                "activeStudyDayKey",
                "timezone",
                "requestedAt",
                "requestedAtServer",
                "items"
              ]
            }
          },
          "required": [
            "success",
            "data"
          ]
        },
        "AiChatResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "reply": {
              "type": "string",
              "description": "AI-generated reply text"
            },
            "sessionId": {
              "type": "string",
              "description": "The session ID of this conversation thread"
            }
          },
          "required": [
            "success",
            "reply",
            "sessionId"
          ],
          "description": "AI chat response"
        },
        "AiExplainResponse": {
          "type": "object",
          "properties": {
            "success": {
              "type": "boolean"
            },
            "explanation": {
              "type": "string",
              "description": "Detailed explanation of the question"
            }
          },
          "required": [
            "success",
            "explanation"
          ],
          "description": "AI explain response"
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
        "QuestionResponse": {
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
          "description": "Standard question response envelope"
        },
        "QuestionListResponse": {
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
          ],
          "description": "Paginated question list response"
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
              "description": "Planned exam date (ISO 8601). Must be at least 1 week in advance.",
              "example": "2026-06-15T00:00:00.000Z"
            },
            "dailyQuestionGoal": {
              "type": "integer",
              "minimum": 1,
              "maximum": 200,
              "description": "Number of questions the user aims to answer per day.",
              "example": 20
            }
          }
        },
        "StartAttemptBody": {
          "anyOf": [
            {
              "$ref": "#/components/schemas/TemplateModeBody"
            },
            {
              "$ref": "#/components/schemas/PracticeModeBody"
            }
          ]
        },
        "TemplateModeBody": {
          "type": "object",
          "properties": {
            "templateId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "QuizTemplate ObjectId"
            }
          },
          "required": [
            "templateId"
          ]
        },
        "PracticeModeBody": {
          "type": "object",
          "properties": {
            "mode": {
              "type": "string",
              "enum": [
                "PRACTICE"
              ]
            },
            "totalQuestions": {
              "type": "integer",
              "minimum": 5,
              "maximum": 50,
              "description": "Number of questions for practice session"
            },
            "subjects": {
              "type": "array",
              "items": {
                "type": "string"
              },
              "description": "Filter by subject slugs"
            },
            "difficulty": {
              "type": "string",
              "enum": [
                "easy",
                "medium",
                "hard"
              ],
              "description": "Filter by difficulty level"
            },
            "duration": {
              "type": "number",
              "description": "Duration of the practice session in minutes"
            }
          },
          "required": [
            "mode",
            "totalQuestions"
          ]
        },
        "AutosaveDeltaBody": {
          "type": "object",
          "properties": {
            "fromQuestionId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "Question being left (time is applied to this one)"
            },
            "toQuestionId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "Question being navigated to (becomes activeQuestionId)"
            },
            "selectedOption": {
              "type": "string",
              "nullable": true,
              "description": "Selected answer option. null = clear selection."
            },
            "markedForReview": {
              "type": "boolean",
              "description": "Mark question for review flag"
            },
            "timeDeltaSeconds": {
              "type": "integer",
              "minimum": 0,
              "maximum": 300,
              "description": "Client-measured seconds spent on fromQuestion"
            }
          },
          "required": [
            "fromQuestionId",
            "toQuestionId",
            "timeDeltaSeconds"
          ]
        },
        "AiChatBody": {
          "type": "object",
          "properties": {
            "message": {
              "type": "string",
              "minLength": 1,
              "maxLength": 2000,
              "description": "User message to the AI assistant"
            },
            "sessionId": {
              "type": "string",
              "minLength": 1,
              "maxLength": 128,
              "description": "Client-generated session ID to group a conversation thread"
            }
          },
          "required": [
            "message",
            "sessionId"
          ]
        },
        "AiExplainBody": {
          "type": "object",
          "properties": {
            "questionId": {
              "type": "string",
              "minLength": 24,
              "maxLength": 24,
              "description": "ID of the question to explain"
            }
          },
          "required": [
            "questionId"
          ]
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
        "CreateQuestionBody": {
          "type": "object",
          "properties": {
            "examSubjectSlug": {
              "type": "string",
              "minLength": 1,
              "description": "Subject slug this question belongs to",
              "example": "project-management"
            },
            "question": {
              "type": "string",
              "minLength": 5,
              "description": "Question text",
              "example": "What does PMBOK stand for?"
            },
            "options": {
              "type": "array",
              "items": {
                "type": "string",
                "minLength": 1
              },
              "minItems": 2,
              "maxItems": 6,
              "description": "Answer options (min 2, max 6)"
            },
            "answer": {
              "type": "string",
              "minLength": 1,
              "description": "Correct answer (must match one of the options)"
            },
            "explanation": {
              "type": "string",
              "description": "Explanation shown after answering"
            },
            "tags": {
              "type": "array",
              "items": {
                "type": "string"
              },
              "description": "Tags for categorization"
            },
            "type": {
              "type": "string",
              "enum": [
                "MCQ",
                "True/False"
              ],
              "description": "Question type (default: MCQ)"
            }
          },
          "required": [
            "examSubjectSlug",
            "question",
            "options",
            "answer"
          ]
        },
        "UpdateQuestionBody": {
          "type": "object",
          "properties": {
            "question": {
              "type": "string",
              "minLength": 5
            },
            "options": {
              "type": "array",
              "items": {
                "type": "string",
                "minLength": 1
              },
              "minItems": 2,
              "maxItems": 6
            },
            "answer": {
              "type": "string",
              "minLength": 1
            },
            "explanation": {
              "type": "string"
            },
            "tags": {
              "type": "array",
              "items": {
                "type": "string"
              }
            },
            "type": {
              "type": "string",
              "enum": [
                "MCQ",
                "True/False"
              ]
            }
          }
        }
      },
      "parameters": {}
    },
    "paths": {
      "/api/v1/subscriptions/verify": {
        "post": {
          "description": "Verify an App Store or Play Store purchase receipt/token and activate subscription.",
          "summary": "Verify Subscription",
          "tags": [
            "Subscriptions"
          ],
          "security": [
            {
              "bearerAuth": []
            },
            {
              "tenantIdAuth": []
            }
          ],
          "requestBody": {
            "description": "Store receipt payload",
            "content": {
              "application/json": {
                "schema": {
                  "type": "object",
                  "properties": {
                    "platform": {
                      "type": "string",
                      "enum": [
                        "android",
                        "ios"
                      ],
                      "description": "The platform the purchase was made on.",
                      "example": "android"
                    },
                    "productId": {
                      "type": "string",
                      "description": "The product ID of the subscription.",
                      "example": "premium_weekly"
                    },
                    "receiptToken": {
                      "type": "string",
                      "description": "The purchase token (Android) or receipt data (iOS).",
                      "example": "token_abc123"
                    }
                  },
                  "required": [
                    "platform",
                    "productId",
                    "receiptToken"
                  ]
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Successfully verified and activated",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "status": {
                        "type": "string",
                        "enum": [
                          "active",
                          "expired",
                          "canceled",
                          "grace_period",
                          "paused"
                        ]
                      },
                      "expiresAt": {
                        "type": "string",
                        "format": "date-time"
                      },
                      "isSandbox": {
                        "type": "boolean"
                      }
                    },
                    "required": [
                      "success",
                      "status",
                      "expiresAt",
                      "isSandbox"
                    ]
                  }
                }
              }
            },
            "400": {
              "description": "Bad Request"
            },
            "401": {
              "description": "Unauthorized"
            }
          }
        }
      },
      "/api/v1/subscriptions/status": {
        "get": {
          "description": "Get the current active subscription status for the user.",
          "summary": "Get Subscription Status",
          "tags": [
            "Subscriptions"
          ],
          "security": [
            {
              "bearerAuth": []
            },
            {
              "tenantIdAuth": []
            }
          ],
          "responses": {
            "200": {
              "description": "Current subscription status",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "type": "object",
                        "properties": {
                          "status": {
                            "anyOf": [
                              {
                                "type": "string",
                                "enum": [
                                  "active",
                                  "expired",
                                  "canceled",
                                  "grace_period",
                                  "paused"
                                ]
                              },
                              {
                                "type": "string",
                                "enum": [
                                  "none"
                                ]
                              }
                            ]
                          },
                          "expiresAt": {
                            "type": "string",
                            "nullable": true,
                            "format": "date-time"
                          },
                          "productId": {
                            "type": "string",
                            "nullable": true
                          },
                          "platform": {
                            "type": "string",
                            "nullable": true,
                            "enum": [
                              "android",
                              "ios",
                              null
                            ]
                          }
                        },
                        "required": [
                          "status",
                          "expiresAt",
                          "productId",
                          "platform"
                        ]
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
            "401": {
              "description": "Unauthorized"
            }
          }
        }
      },
      "/api/v1/auth/sync": {
        "post": {
          "tags": [
            "Authentication"
          ],
          "summary": "Sync Firebase user with backend",
          "description": "Resolves Firebase identity to backend account and exam-scoping. Creates the user and UserExam if they do not exist.",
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
      "/api/v1/auth/link": {
        "post": {
          "tags": [
            "Authentication"
          ],
          "summary": "Link social provider to anonymous account",
          "description": "Called after the user links Google/Apple in Firebase (in-place UID upgrade). Updates the UserIdentity provider, email, name, and picture. Send the new social Firebase ID token in the Authorization header.",
          "responses": {
            "200": {
              "description": "Provider linked successfully",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "userId": {
                        "type": "string",
                        "example": "65f1a..."
                      },
                      "userExamId": {
                        "type": "string",
                        "example": "65f1b..."
                      }
                    },
                    "required": [
                      "success",
                      "userId",
                      "userExamId"
                    ]
                  }
                }
              }
            },
            "400": {
              "description": "Token is not a social provider token"
            },
            "401": {
              "description": "Unauthorized"
            },
            "428": {
              "description": "Identity not yet synced — call /auth/sync first"
            }
          }
        }
      },
      "/api/v1/auth/merge": {
        "post": {
          "tags": [
            "Authentication"
          ],
          "summary": "Merge anonymous account into social account",
          "description": "Resolves a Firebase \"account-exists-with-different-credential\" conflict. The Authorization header must carry the **anonymous** Firebase ID token. The body carries the **social** (Google/Apple) Firebase ID token. The anonymous user's exam data is migrated to the social account.",
          "requestBody": {
            "description": "Social credential token",
            "content": {
              "application/json": {
                "schema": {
                  "type": "object",
                  "properties": {
                    "credentialToken": {
                      "type": "string",
                      "description": "Firebase ID token for the Google/Apple account to merge into. Passed in the body because the Authorization header carries the anonymous token.",
                      "example": "eyJhbGciOiJSUzI1NiIs..."
                    }
                  },
                  "required": [
                    "credentialToken"
                  ]
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Accounts merged successfully",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "userId": {
                        "type": "string",
                        "example": "65f1a..."
                      },
                      "userExamId": {
                        "type": "string",
                        "example": "65f1b..."
                      }
                    },
                    "required": [
                      "success",
                      "userId",
                      "userExamId"
                    ]
                  }
                }
              }
            },
            "400": {
              "description": "credentialToken is not a social provider token, or same account"
            },
            "401": {
              "description": "Unauthorized"
            },
            "428": {
              "description": "Anonymous or social identity not yet synced"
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
          "description": "Returns the authenticated user's `UserExam` record with the parent exam details populated and the user identity credentials (provider, email, etc). Requires `x-exam-id` header (exam slug) for tenant resolution.",
          "responses": {
            "200": {
              "description": "UserExam with populated exam details and identity credentials.",
              "content": {
                "application/json": {
                  "schema": {
                    "type": "object",
                    "properties": {
                      "success": {
                        "type": "boolean"
                      },
                      "data": {
                        "type": "object",
                        "properties": {
                          "_id": {
                            "type": "string"
                          },
                          "userId": {
                            "type": "string"
                          },
                          "examId": {
                            "nullable": true
                          },
                          "isActive": {
                            "type": "boolean"
                          },
                          "enrolledAt": {
                            "type": "string"
                          },
                          "identity": {
                            "type": "object",
                            "nullable": true,
                            "properties": {
                              "provider": {
                                "type": "string"
                              },
                              "email": {
                                "type": "string"
                              },
                              "name": {
                                "type": "string"
                              },
                              "picture": {
                                "type": "string"
                              }
                            },
                            "required": [
                              "provider"
                            ]
                          }
                        },
                        "required": [
                          "_id",
                          "userId",
                          "isActive",
                          "enrolledAt",
                          "identity"
                        ]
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
      },
      "/api/v1/system-day/active": {
        "get": {
          "tags": [
            "SystemDay (Admin)"
          ],
          "summary": "Get active system day",
          "description": "Returns the active system day based on current time. Admin only.",
          "responses": {
            "200": {
              "description": "Active system day details",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/SystemDayResponse"
                  }
                }
              }
            },
            "404": {
              "description": "No active system day found."
            }
          }
        }
      },
      "/api/v1/system-day/today": {
        "post": {
          "tags": [
            "SystemDay (Admin)"
          ],
          "summary": "Get or create today's system day",
          "description": "Creates today's system day if it does not exist, or returns the existing one. For internal/admin test usage.",
          "responses": {
            "200": {
              "description": "Today's system day created or returned",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/SystemDayResponse"
                  }
                }
              }
            },
            "500": {
              "description": "Failed to create system day."
            }
          }
        }
      },
      "/api/v1/flashcards/daily": {
        "get": {
          "tags": [
            "Flashcards"
          ],
          "summary": "Get daily flashcards",
          "description": "Returns a personalized set of daily flashcard for the authenticated user.\n\n**Priority logic:**\n1. First picks from the user's bookmarked questions (those with an `explanation`).\n2. If bookmarks are insufficient, randomly selects remaining questions from the current exam.\n\nThe flashcard `text` is derived from the underlying question's `explanation` field.",
          "responses": {
            "200": {
              "description": "Array of flashcard objects with source indicator.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/DailyFlashcardResponse"
                  }
                }
              }
            },
            "401": {
              "description": "Unauthorized — missing or invalid Firebase token."
            },
            "404": {
              "description": "Exam not found."
            }
          }
        }
      },
      "/api/v1/flashcards/random": {
        "get": {
          "tags": [
            "Flashcards"
          ],
          "summary": "Get random flashcards",
          "description": "Returns a personalized set of daily flashcards for the authenticated user.\n\n**Priority logic:**\n1. First picks from the user's bookmarked questions (those with an `explanation`).\n2. If bookmarks are insufficient, randomly selects remaining questions from the current exam.\n\nThe flashcard `text` is derived from the underlying question's `explanation` field.",
          "parameters": [
            {
              "in": "query",
              "name": "limit",
              "required": false,
              "schema": {
                "type": "string"
              },
              "description": "Number of flashcards to return (default: 5, max: 20)"
            }
          ],
          "responses": {
            "200": {
              "description": "Array of flashcard objects with source indicator.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/DailyFlashcardResponse"
                  }
                }
              }
            },
            "401": {
              "description": "Unauthorized — missing or invalid Firebase token."
            },
            "404": {
              "description": "Exam not found."
            }
          }
        }
      },
      "/api/v1/statistics/dashboard": {
        "get": {
          "tags": [
            "User Statistics"
          ],
          "summary": "Get dashboard statistics",
          "description": "Fetches aggregated global stats (totals, accuracy, last activity) and chart data (30-day daily activity, per-subject performance, and top-5 weakest subjects).",
          "responses": {
            "200": {
              "description": "Dashboard statistics retrieved.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/DashboardStatsResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/statistics/streak": {
        "get": {
          "tags": [
            "User Statistics"
          ],
          "summary": "Get streak stats",
          "description": "Returns current streak, longest streak (over trailing 90 days), whether the user has already streaked today, and a 30-day activity heatmap. A streak day is any study day on which a quiz attempt was submitted.",
          "responses": {
            "200": {
              "description": "Streak statistics retrieved.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/StreakStatsResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/statistics/performance-trend": {
        "get": {
          "tags": [
            "User Statistics"
          ],
          "summary": "Get performance trend over time",
          "description": "Returns daily aggregated quiz accuracy and question counts for the last 30, 60, or 90 days. Also returns a `trendDirection` field (`improving` | `declining` | `stable`) computed by comparing first-half vs second-half average accuracy.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "enum": [
                  "30",
                  "60",
                  "90"
                ],
                "description": "Trailing window in days (30 | 60 | 90). Defaults to 30."
              },
              "required": false,
              "description": "Trailing window in days (30 | 60 | 90). Defaults to 30.",
              "name": "days",
              "in": "query"
            }
          ],
          "responses": {
            "200": {
              "description": "Performance trend retrieved.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/PerformanceTrendResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/statistics/subject-analytics": {
        "get": {
          "tags": [
            "User Statistics"
          ],
          "summary": "Get per-subject accuracy and speed analytics",
          "description": "Combines accuracy from `UserStatistics.subjectAccuracy` with `avgTimePerQuestion` aggregated live from `QuestionAttempt` records. Returns one entry per subject sorted by accuracy ascending (weakest first). Suitable for a speed-vs-accuracy scatter chart.",
          "responses": {
            "200": {
              "description": "Subject analytics retrieved.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/SubjectAnalyticsResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/statistics/difficulty-breakdown": {
        "get": {
          "tags": [
            "User Statistics"
          ],
          "summary": "Get accuracy breakdown by difficulty",
          "description": "Aggregates all `QuestionAttempt` records for the user and groups by `difficulty` (`easy` | `medium` | `hard` | `null`). `null` represents questions that have not been tagged with a difficulty level.",
          "responses": {
            "200": {
              "description": "Difficulty breakdown retrieved.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/DifficultyBreakdownResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/attempts": {
        "post": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Start a quiz attempt",
          "description": "Creates a new IN_PROGRESS quiz attempt. Accepts either a `templateId` or practice mode config `{ mode, totalQuestions, subjects?, difficulty? }`. Returns sanitized questions (no `answer` field) and session metadata. Duration is clamped: `totalQ × 30s ≤ duration ≤ totalQ × 120s`.",
          "requestBody": {
            "description": "Start attempt payload (template or practice mode)",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/StartAttemptBody"
                }
              }
            }
          },
          "responses": {
            "201": {
              "description": "Attempt started successfully.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/AttemptStartResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Template not found"
            },
            "422": {
              "description": "Insufficient questions available"
            }
          }
        }
      },
      "/api/v1/attempts/{id}": {
        "get": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Get attempt state (refresh recovery)",
          "description": "Returns current session state with questions for refresh recovery. If attempt has expired, auto-submits and returns the result. **Never exposes `answer`/`correctOption` fields.**",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "description": "Quiz attempt ObjectId"
              },
              "required": true,
              "description": "Quiz attempt ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Attempt state + sanitized questions.",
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
                    ],
                    "description": "Attempt state"
                  }
                }
              }
            },
            "403": {
              "description": "Attempt belongs to a different user"
            },
            "404": {
              "description": "Attempt not found"
            }
          }
        },
        "patch": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Autosave delta (question navigation)",
          "description": "Atomically saves answer + time delta for `fromQuestionId` and moves `activeQuestionId` to `toQuestionId`. Time delta is capped to `min(clientDelta, wallClockDelta, 45s)` to prevent cheating. If expired, triggers auto-submit with `submitSource=\"timeout\"`.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "description": "Quiz attempt ObjectId"
              },
              "required": true,
              "description": "Quiz attempt ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "requestBody": {
            "description": "Autosave delta payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/AutosaveDeltaBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Delta saved (or auto-submitted on timeout).",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/AutosaveResponse"
                  }
                }
              }
            },
            "409": {
              "description": "Attempt is no longer IN_PROGRESS"
            }
          }
        }
      },
      "/api/v1/attempts/{id}/submit": {
        "post": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Submit attempt for evaluation",
          "description": "Atomically claims the evaluation lock (`IN_PROGRESS → EVALUATING`) and runs server-side scoring in a MongoDB transaction: `insertMany(question_attempts)`, `insertOne(quiz_results)`, `updateOne(quiz_attempts)`, `upsert(user_statistics)`. **Idempotent** — double-submit returns the existing result instead of re-evaluating.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "description": "Quiz attempt ObjectId"
              },
              "required": true,
              "description": "Quiz attempt ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Evaluation result.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/SubmitResponse"
                  }
                }
              }
            },
            "202": {
              "description": "Evaluation in progress — retry in a moment"
            },
            "403": {
              "description": "Attempt belongs to a different user"
            },
            "404": {
              "description": "Attempt not found"
            }
          }
        }
      },
      "/api/v1/attempts/{id}/result": {
        "get": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Fetch result after submission",
          "description": "Returns the stored `QuizResult` document plus per-question `QuestionAttempt` records. Only available after the attempt status is `SUBMITTED`.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "minLength": 24,
                "maxLength": 24,
                "description": "Quiz attempt ObjectId"
              },
              "required": true,
              "description": "Quiz attempt ObjectId",
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Evaluation result.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/SubmitResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Attempt not found"
            },
            "409": {
              "description": "Attempt not yet submitted"
            }
          }
        }
      },
      "/api/v1/attempts/history": {
        "get": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Get all attempts for current user",
          "description": "Returns paginated attempt history for the authenticated user in the current exam context. Includes server-time mapped fields and can include question-level details.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "pattern": "^\\d+$",
                "description": "Page number (default: 1)"
              },
              "required": false,
              "description": "Page number (default: 1)",
              "name": "page",
              "in": "query"
            },
            {
              "schema": {
                "type": "string",
                "pattern": "^\\d+$",
                "description": "Items per page (default: 10, max: 50)"
              },
              "required": false,
              "description": "Items per page (default: 10, max: 50)",
              "name": "limit",
              "in": "query"
            },
            {
              "schema": {
                "type": "string",
                "enum": [
                  "true",
                  "false"
                ],
                "description": "Include question-level details (selected/correct/time). Default: true"
              },
              "required": false,
              "description": "Include question-level details (selected/correct/time). Default: true",
              "name": "includeQuestions",
              "in": "query"
            }
          ],
          "responses": {
            "200": {
              "description": "Attempt history fetched.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/AttemptHistoryResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/attempts/history/completed": {
        "get": {
          "tags": [
            "Quiz Attempts"
          ],
          "summary": "Get completed attempts for current user",
          "description": "Returns paginated history of only SUBMITTED attempts with result and optional question-level details.",
          "parameters": [
            {
              "schema": {
                "type": "string",
                "pattern": "^\\d+$",
                "description": "Page number (default: 1)"
              },
              "required": false,
              "description": "Page number (default: 1)",
              "name": "page",
              "in": "query"
            },
            {
              "schema": {
                "type": "string",
                "pattern": "^\\d+$",
                "description": "Items per page (default: 10, max: 50)"
              },
              "required": false,
              "description": "Items per page (default: 10, max: 50)",
              "name": "limit",
              "in": "query"
            },
            {
              "schema": {
                "type": "string",
                "enum": [
                  "true",
                  "false"
                ],
                "description": "Include question-level details (selected/correct/time). Default: true"
              },
              "required": false,
              "description": "Include question-level details (selected/correct/time). Default: true",
              "name": "includeQuestions",
              "in": "query"
            }
          ],
          "responses": {
            "200": {
              "description": "Completed attempt history fetched.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/AttemptHistoryResponse"
                  }
                }
              }
            }
          }
        }
      },
      "/api/v1/ai/chat": {
        "post": {
          "tags": [
            "AI"
          ],
          "summary": "AI exam chat",
          "description": "Send a message to the AI study assistant. Maintains conversation history per sessionId. Limited to 5 messages per day per user exam context.",
          "requestBody": {
            "description": "Chat payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/AiChatBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "AI reply",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/AiChatResponse"
                  }
                }
              }
            },
            "400": {
              "description": "Validation error"
            },
            "401": {
              "description": "Unauthorized"
            },
            "429": {
              "description": "Daily chat limit reached or IP rate limit exceeded"
            }
          }
        }
      },
      "/api/v1/ai/chat/stream": {
        "post": {
          "tags": [
            "AI"
          ],
          "summary": "AI exam chat — Server-Sent Events (streaming)",
          "description": "Same as POST /ai/chat but streams the reply token-by-token via SSE. Subject to the same daily limit (5 chat messages/day) and IP rate limit. \n\n**SSE event frames:**\n- Chunk: `data: {\"chunk\":\"...text...\"}\\n\\n`\n- Done:  `data: {\"done\":true,\"reply\":\"...full...\",\"sessionId\":\"...\"}\\n\\n`\n- Error: `event: error\\ndata: {\"error\":\"...\"}\\n\\n`",
          "requestBody": {
            "description": "Chat payload (identical to /ai/chat)",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/AiChatBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "text/event-stream — token chunks then a done frame",
              "content": {
                "text/event-stream": {
                  "schema": {
                    "type": "string",
                    "description": "SSE stream. Each data frame is a JSON-encoded chunk or done object."
                  }
                }
              }
            },
            "400": {
              "description": "Validation error"
            },
            "401": {
              "description": "Unauthorized"
            },
            "429": {
              "description": "Daily chat limit reached or IP rate limit exceeded"
            }
          }
        }
      },
      "/api/v1/ai/explain": {
        "post": {
          "tags": [
            "AI"
          ],
          "summary": "Explain a question",
          "description": "Ask the AI to explain why a question has a particular correct answer and why the other options are wrong. Recorded in daily activity.",
          "requestBody": {
            "description": "Explain payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/AiExplainBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "AI explanation",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/AiExplainResponse"
                  }
                }
              }
            },
            "400": {
              "description": "Validation error"
            },
            "401": {
              "description": "Unauthorized"
            },
            "404": {
              "description": "Question not found"
            },
            "429": {
              "description": "IP rate limit exceeded"
            }
          }
        }
      },
      "/api/v1/ai/explain/stream": {
        "post": {
          "tags": [
            "AI"
          ],
          "summary": "Explain a question — Server-Sent Events (streaming)",
          "description": "Same as POST /ai/explain but streams the explanation token-by-token via SSE. Subject to the same IP rate limit. Question not-found errors are returned as JSON (before SSE headers are flushed).\n\n**SSE event frames:**\n- Chunk: `data: {\"chunk\":\"...text...\"}\\n\\n`\n- Done:  `data: {\"done\":true,\"explanation\":\"...full...\"}\\n\\n`\n- Error: `event: error\\ndata: {\"error\":\"...\"}\\n\\n`",
          "requestBody": {
            "description": "Explain payload (identical to /ai/explain)",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/AiExplainBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "text/event-stream — token chunks then a done frame",
              "content": {
                "text/event-stream": {
                  "schema": {
                    "type": "string",
                    "description": "SSE stream. Each data frame is a JSON-encoded chunk or done object."
                  }
                }
              }
            },
            "400": {
              "description": "Validation error"
            },
            "401": {
              "description": "Unauthorized"
            },
            "404": {
              "description": "Question not found (returned as JSON before SSE is committed)"
            },
            "429": {
              "description": "IP rate limit exceeded"
            }
          }
        }
      },
      "/api/v1/exams": {
        "post": {
          "tags": [
            "Exam (Admin)"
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
            "Exam (Admin)"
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
            "Exam (Admin)"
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
            "Exam (Admin)"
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
            "Exam (Admin)"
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
            "Exam (Admin)"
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
            "Exam Subjects (Admin)"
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
            "Exam Subjects (Admin)"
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
            "Exam Subjects (Admin)"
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
            "Exam Subjects (Admin)"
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
            "Exam Subjects (Admin)"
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
      "/api/v1/questions": {
        "get": {
          "tags": [
            "Questions (Admin)"
          ],
          "summary": "List all questions",
          "description": "🔒 **Admin only.** Requires `Authorization: Bearer <token>` and `x-exam-app` header.\n\nReturns all active questions scoped to the current exam. Supports filtering by subject slug, tags, and type.",
          "responses": {
            "200": {
              "description": "Paginated list of questions.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/QuestionListResponse"
                  }
                }
              }
            },
            "401": {
              "description": "Unauthorized"
            },
            "403": {
              "description": "Forbidden — admin role required."
            }
          }
        },
        "post": {
          "tags": [
            "Questions (Admin)"
          ],
          "summary": "Create a new question",
          "description": "🔒 **Admin only.** Requires `Authorization: Bearer <token>` and `x-exam-app` header.\n\nCreates a new question scoped to the current exam. The `examId` is derived from the `x-exam-id` header.",
          "requestBody": {
            "description": "Question creation payload",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/CreateQuestionBody"
                }
              }
            }
          },
          "responses": {
            "201": {
              "description": "Question created.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/QuestionResponse"
                  }
                }
              }
            },
            "400": {
              "description": "Validation error."
            }
          }
        }
      },
      "/api/v1/questions/{id}": {
        "get": {
          "tags": [
            "Questions (Admin)"
          ],
          "summary": "Get a question by ID",
          "description": "🔒 **Admin only.** Requires `Authorization: Bearer <token>` and `x-exam-app` header.",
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
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "Question document.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/QuestionResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Question not found."
            }
          }
        },
        "put": {
          "tags": [
            "Questions (Admin)"
          ],
          "summary": "Update a question",
          "description": "🔒 **Admin only.** Requires `Authorization: Bearer <token>` and `x-exam-app` header.\n\nPartially updates a question. All fields are optional.",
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
              "name": "id",
              "in": "path"
            }
          ],
          "requestBody": {
            "description": "Fields to update.",
            "content": {
              "application/json": {
                "schema": {
                  "$ref": "#/components/schemas/UpdateQuestionBody"
                }
              }
            }
          },
          "responses": {
            "200": {
              "description": "Updated question document.",
              "content": {
                "application/json": {
                  "schema": {
                    "$ref": "#/components/schemas/QuestionResponse"
                  }
                }
              }
            },
            "404": {
              "description": "Question not found."
            }
          }
        },
        "delete": {
          "tags": [
            "Questions (Admin)"
          ],
          "summary": "Soft-delete a question",
          "description": "🔒 **Admin only.** Requires `Authorization: Bearer <token>` and `x-exam-app` header.\n\nSoft-deletes a question (`isActive: false`, `deletedAt: now`). Retained for 30 days by TTL index.",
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
              "name": "id",
              "in": "path"
            }
          ],
          "responses": {
            "200": {
              "description": "{ success: true }"
            },
            "404": {
              "description": "Question not found."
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
