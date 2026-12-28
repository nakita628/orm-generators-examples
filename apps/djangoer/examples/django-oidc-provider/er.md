```mermaid
erDiagram
    auth_user ||--o{ django_admin_log : "(id) - (user_id)"
    django_content_type |o--o{ django_admin_log : "(id) - (content_type_id)"
    django_content_type ||--o{ auth_permission : "(id) - (content_type_id)"
    auth_group }o--o{ auth_permission : "(permissions) - (group_set)"
    auth_user }o--o{ auth_group : "(groups) - (user_set)"
    auth_user }o--o{ auth_permission : "(user_permissions) - (user_set)"
    auth_user |o--o{ oidc_provider_client : "(id) - (owner_id)"
    oidc_provider_client }o--o{ oidc_provider_responsetype : "(response_types) - (client_set)"
    oidc_provider_client ||--o{ oidc_provider_code : "(id) - (client_id)"
    auth_user ||--o{ oidc_provider_code : "(id) - (user_id)"
    oidc_provider_client ||--o{ oidc_provider_token : "(id) - (client_id)"
    auth_user |o--o{ oidc_provider_token : "(id) - (user_id)"
    oidc_provider_client ||--o{ oidc_provider_userconsent : "(id) - (client_id)"
    auth_user ||--o{ oidc_provider_userconsent : "(id) - (user_id)"
    django_admin_log {
        AutoField id PK
        DateTimeField action_time
        ForeignKey user_id FK
        ForeignKey content_type_id FK
        TextField object_id
        CharField object_repr
        LogEntryActionFlag action_flag
        TextField change_message
    }
    auth_permission {
        AutoField id PK
        CharField name
        ForeignKey content_type_id FK
        CharField codename
    }
    auth_group {
        AutoField id PK
        CharField name UK
    }
    auth_user {
        AutoField id PK
        CharField password
        DateTimeField last_login
        BooleanField is_superuser "Designates that this user has all permissions without explicitly assigning them."
        CharField username UK "Required. 150 characters or fewer. Letters, digits and @/./+/-/_ only."
        CharField first_name
        CharField last_name
        EmailField email
        BooleanField is_staff "Designates whether the user can log into this admin site."
        BooleanField is_active "Designates whether this user should be treated as active. Unselect this instead of deleting accounts."
        DateTimeField date_joined
    }
    django_content_type {
        AutoField id PK
        CharField app_label
        CharField model
    }
    django_session {
        CharField session_key PK
        TextField session_data
        DateTimeField expire_date
    }
    oidc_provider_responsetype {
        BigAutoField id PK
        ResponseTypeValue value UK
        CharField description
    }
    oidc_provider_client {
        BigAutoField id PK
        CharField name
        ForeignKey owner_id FK
        ClientClientType client_type "<b>Confidential</b> clients are capable of maintaining the confidentiality of their credentials. <b>Public</b> clients are incapable."
        CharField client_id UK
        CharField client_secret
        ClientJwtAlg jwt_alg "Algorithm used to encode ID Tokens."
        DateField date_created
        CharField website_url
        CharField terms_url "External reference to the privacy policy of the client."
        CharField contact_email
        FileField logo
        BooleanField reuse_consent "If enabled, server will save the user consent given to a specific client, so that user won't be prompted for the same authorization multiple times."
        BooleanField require_consent "If disabled, the Server will NEVER ask the user for consent."
        TextField _redirect_uris "Enter each URI on a new line."
        TextField _post_logout_redirect_uris "Enter each URI on a new line."
        TextField _scope "Scopes for the client_credentials and password grants, and token introspection permissions. Login flows only check it when OIDC_RESTRICT_SCOPES_TO_CLIENT is enabled."
        CharField frontchannel_logout_uri "Client URL loaded in an iframe when the user logs out, so it can end its session. Same scheme, host and port as one of the redirect URIs."
        BooleanField frontchannel_logout_session_required "If enabled, iss and sid are added to the Front-Channel Logout URI."
        CharField backchannel_logout_uri "Client URL that receives a Logout Token by POST when the user logs out."
        BooleanField backchannel_logout_session_required "If enabled, the Logout Token always includes sid."
    }
    oidc_provider_code {
        BigAutoField id PK
        ForeignKey client_id FK
        DateTimeField expires_at
        TextField _scope
        ForeignKey user_id FK
        CharField code UK
        CharField nonce
        BooleanField is_authentication
        TextField redirect_uri "The redirect_uri of the authorization request."
        CharField code_challenge
        CharField code_challenge_method
        CharField sid "The sid for the ID Token, for clients with a logout URI."
    }
    oidc_provider_token {
        BigAutoField id PK
        ForeignKey client_id FK
        DateTimeField expires_at
        TextField _scope
        ForeignKey user_id FK
        CharField access_token UK
        CharField refresh_token UK
        DateTimeField refresh_expires_at
        TextField _id_token
        CharField code_hash "SHA-256 of the authorization code the token comes from, to revoke it if the code is used again."
    }
    oidc_provider_userconsent {
        BigAutoField id PK
        ForeignKey client_id FK
        DateTimeField expires_at
        TextField _scope
        ForeignKey user_id FK
        DateTimeField date_given
    }
    oidc_provider_rsakey {
        BigAutoField id PK
        TextField key "Paste your private RSA Key here."
    }
```
