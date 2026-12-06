```mermaid
erDiagram
    "skateshop.stores" ||--o{ "skateshop.orders" : "(id) - (storeId)"
    "skateshop.orders" ||--o{ "skateshop.order_items" : "(id, storeId) - (orderId, storeId)"
    "skateshop.variants" |o--o{ "skateshop.order_items" : "(id, storeId) - (variantId, storeId)"
    "skateshop.stores" ||--o{ "skateshop.products" : "(id) - (storeId)"
    "skateshop.products" ||--o{ "skateshop.product_translations" : "(id, storeId) - (productId, storeId)"
    "skateshop.products" ||--o{ "skateshop.variants" : "(id, storeId) - (productId, storeId)"
    "skateshop.users" ||--o{ "skateshop.stores" : "(id) - (ownerId)"
    "skateshop.products" ||..o{ "skateshop.product_translations" : "(id) - (productId)"
    "skateshop.products" ||..o{ "skateshop.variants" : "(id) - (productId)"
    "skateshop.orders" ||..o{ "skateshop.order_items" : "(id) - (orderId)"
    "skateshop.variants" |o..o{ "skateshop.order_items" : "(id) - (variantId)"
    "skateshop.orders" {
        uuid id PK
        uuid storeId FK
        skateshop_order_status status
        text email
        text locale
        text currency
        integer subtotal
        integer applicationFee
        integer total
        text stripeAccountId
        text stripeCheckoutSessionId
        text stripePaymentIntentId
        jsonb shippingAddress
        timestamptz paidAt
        timestamptz createdAt
        timestamptz updatedAt
    }
    "skateshop.order_items" {
        uuid id PK
        uuid orderId FK
        uuid storeId FK
        uuid variantId FK
        text productName
        text variantName
        integer unitPrice
        integer quantity
    }
    "skateshop.products" {
        uuid id PK
        uuid storeId FK
        skateshop_product_status status
        timestamptz createdAt
        timestamptz updatedAt
    }
    "skateshop.product_translations" {
        uuid productId PK, FK
        uuid storeId FK
        text locale PK
        text name
        text description
        text slug
        timestamptz createdAt
        timestamptz updatedAt
    }
    "skateshop.variants" {
        uuid id PK
        uuid productId FK
        uuid storeId FK
        text name
        jsonb options
        text sku
        integer price
        integer inventory
        integer position
        timestamptz createdAt
        timestamptz updatedAt
    }
    "skateshop.stores" {
        uuid id PK
        text slug
        text name
        text description
        text ownerId FK
        text defaultLocale
        text locales
        text country
        text currency
        text stripeAccountId
        boolean canAcceptPayments
        timestamptz createdAt
        timestamptz updatedAt
    }
    "skateshop.users" {
        text id PK
        text email
        text name
        text imageUrl
        timestamptz clerkUpdatedAt
        timestamptz deletedAt
        timestamptz createdAt
        timestamptz updatedAt
    }
```
