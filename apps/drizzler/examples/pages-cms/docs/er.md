```mermaid
erDiagram
    user ||--o{ session : "(id) - (user_id)"
    user ||--o{ account : "(id) - (user_id)"
    user |o--o{ collaborator : "(id) - (user_id)"
    user |o--o{ collaborator : "(id) - (invited_by)"
    repository ||--o{ config : "(id) - (repository_id)"
    repository ||--o{ repository_address : "(id) - (repository_id)"
    repository ||--o{ cache_file : "(id) - (repository_id)"
    repository ||--o{ cache_file_meta : "(id) - (repository_id)"
    repository ||--o{ activity : "(id) - (repository_id)"
    repository ||--o{ action_run : "(id) - (repository_id)"
    user {
        text id PK
        text name
        text image
        text github_username
        integer onboarding_completed_at
        text preferences
        text email
        integer email_verified
        integer created_at
        integer updated_at
    }
    session {
        text id PK
        integer expires_at
        text token
        integer created_at
        integer updated_at
        text ip_address
        text user_agent
        text user_id FK
    }
    account {
        text id PK
        text account_id
        text provider_id
        text user_id FK
        text access_token
        text refresh_token
        text id_token
        integer access_token_expires_at
        integer refresh_token_expires_at
        text scope
        text password
        integer created_at
        integer updated_at
    }
    verification {
        text id PK
        text identifier
        text value
        integer expires_at
        integer created_at
        integer updated_at
    }
    github_installation_token {
        integer id PK
        text ciphertext
        text iv
        integer installation_id
        integer expires_at
    }
    collaborator {
        integer id PK
        text type
        integer installation_id
        integer owner_id
        integer repo_id
        text owner
        text repo
        text email
        text name
        text user_id FK
        text invited_by FK
        integer pending
        integer created_at
    }
    collaborator_invite {
        integer id PK
        integer repo_id
        text token
        text email
        text owner
        text repo
        integer expires_at
        integer created_at
        integer updated_at
    }
    config {
        integer id PK
        integer repository_id FK
        text source
        text owner
        text repo
        text branch
        text sha
        text version
        text object
        integer last_checked_at
    }
    repository {
        integer id PK
        text source
        text external_id
        text owner_id
        text owner
        text repo
        integer last_opened_at
    }
    repository_address {
        text source
        text owner
        text repo
        integer repository_id FK
    }
    cache_file {
        integer id PK
        integer repository_id FK
        text source
        text context
        text owner
        text repo
        text branch
        text parent_path
        text name
        text path
        text type
        text content
        text sha
        integer size
        text commit_sha "Known file-change commit; directory snapshot revisions live in cache_file_meta."
        integer commit_timestamp
        integer updated_at
    }
    cache_file_meta {
        integer id PK
        integer repository_id FK
        text source
        text owner
        text repo
        text branch
        text path
        text context
        text commit_sha
        integer commit_timestamp
        integer refreshed_at
        text status
        text error
        text publication_token
        integer updated_at
        integer last_checked_at
    }
    activity {
        text id PK
        integer repository_id FK
        text source
        text owner
        text repo
        text branch "Empty branch is repository-wide activity, retained once rather than copied to every branch."
        text kind
        text area
        text resource
        text path
        text previous_path
        text actor
        text actor_image
        text actor_id
        text title
        text commit_sha
        text origin
        integer occurred_at
    }
    action_run {
        integer id PK
        integer repository_id FK
        text owner
        text repo
        text ref
        text workflow_ref
        text sha
        text action_name
        text context_type
        text context_name
        text context_path
        text workflow
        integer workflow_run_id
        text status
        text conclusion
        text html_url
        text triggered_by
        text failure
        text payload
        integer created_at
        integer checked_at
        integer updated_at
        integer completed_at
    }
    rate_limit {
        text id PK
        text key
        integer count
        integer last_request
    }
    deployment_settings {
        integer id PK
        text default_language
    }
    sign_in_allowlist {
        text id PK
        text type
        text value
        integer created_at
    }
    auth_email_rate {
        text key PK
        integer count
        integer started_at
    }
```
