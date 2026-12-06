# Schema docs

![ER diagram](er.svg)

<details>
<summary>The whole schema as SQL</summary>

```sql
CREATE SCHEMA "skateshop";

CREATE TYPE "skateshop"."order_status" AS ENUM('pending', 'paid', 'fulfilled', 'canceled', 'refunded');

CREATE TYPE "skateshop"."product_status" AS ENUM('draft', 'active', 'archived');

CREATE TABLE "skateshop"."order_items" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"orderId" uuid NOT NULL,
	"storeId" uuid NOT NULL,
	"variantId" uuid,
	"productName" text NOT NULL,
	"variantName" text NOT NULL,
	"unitPrice" integer NOT NULL,
	"quantity" integer NOT NULL,
	CONSTRAINT "order_items_unit_price_non_negative" CHECK ("unitPrice" >= 0),
	CONSTRAINT "order_items_quantity_positive" CHECK ("quantity" > 0)
);

CREATE TABLE "skateshop"."orders" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"storeId" uuid NOT NULL,
	"status" "skateshop"."order_status" DEFAULT 'pending'::"skateshop"."order_status" NOT NULL,
	"email" text,
	"locale" text NOT NULL,
	"currency" text NOT NULL,
	"subtotal" integer NOT NULL,
	"applicationFee" integer DEFAULT 0 NOT NULL,
	"total" integer NOT NULL,
	"stripeAccountId" text NOT NULL,
	"stripeCheckoutSessionId" text NOT NULL UNIQUE,
	"stripePaymentIntentId" text UNIQUE,
	"shippingAddress" jsonb,
	"shippingTotal" integer DEFAULT 0 NOT NULL,
	"shippingRateName" text,
	"trackingNumber" text,
	"refundedAmount" integer DEFAULT 0 NOT NULL,
	"paidAt" timestamp with time zone,
	"shippedAt" timestamp with time zone,
	"refundedAt" timestamp with time zone,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "orders_id_storeId_unique" UNIQUE("id","storeId"),
	CONSTRAINT "orders_amounts_non_negative" CHECK ("subtotal" >= 0 and "applicationFee" >= 0 and "total" >= 0),
	CONSTRAINT "orders_shipping_refund_non_negative" CHECK ("shippingTotal" >= 0 and "refundedAmount" >= 0)
);

CREATE TABLE "skateshop"."product_images" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"productId" uuid NOT NULL,
	"storeId" uuid NOT NULL,
	"key" text NOT NULL UNIQUE,
	"url" text NOT NULL,
	"alt" text,
	"position" integer DEFAULT 0 NOT NULL,
	"width" integer,
	"height" integer,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "product_images_size_positive" CHECK ("width" > 0 and "height" > 0)
);

CREATE TABLE "skateshop"."product_translations" (
	"productId" uuid,
	"storeId" uuid NOT NULL,
	"locale" text,
	"name" text NOT NULL,
	"description" text,
	"slug" text NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "product_translations_pkey" PRIMARY KEY("productId","locale"),
	CONSTRAINT "product_translations_storeId_locale_slug_unique" UNIQUE("storeId","locale","slug"),
	CONSTRAINT "product_translations_slug_format" CHECK ("slug" ~ '^[^/?#%[:space:]]+$' and "slug" not in ('.', '..', 'checkout', 'cart'))
);

CREATE TABLE "skateshop"."products" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"storeId" uuid NOT NULL,
	"status" "skateshop"."product_status" DEFAULT 'draft'::"skateshop"."product_status" NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "products_id_storeId_unique" UNIQUE("id","storeId")
);

CREATE TABLE "skateshop"."shipping_rates" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"storeId" uuid NOT NULL,
	"name" text NOT NULL,
	"amount" integer NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "shipping_rates_id_storeId_unique" UNIQUE("id","storeId"),
	CONSTRAINT "shipping_rates_amount_non_negative" CHECK ("amount" >= 0)
);

CREATE TABLE "skateshop"."stores" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"slug" text NOT NULL UNIQUE,
	"name" text NOT NULL,
	"description" text,
	"ownerId" text NOT NULL,
	"defaultLocale" text DEFAULT 'en' NOT NULL,
	"locales" text[] DEFAULT '{en}'::text[] NOT NULL,
	"country" text DEFAULT 'us' NOT NULL,
	"currency" text DEFAULT 'usd' NOT NULL,
	"stripeAccountId" text UNIQUE,
	"canAcceptPayments" boolean DEFAULT false NOT NULL,
	"logo" text,
	"logoKey" text,
	"accentColor" text,
	"coverImage" text,
	"coverImageKey" text,
	"coverHeadline" jsonb,
	"coverTagline" jsonb,
	"archivedAt" timestamp with time zone,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "stores_slug_format" CHECK ("slug" ~ '^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$' and "slug" !~ '--' and "slug" not in ('accounts', 'admin', 'api', 'app', 'assets', 'auth', 'blog', 'cdn', 'clerk', 'clkmail', 'dashboard', 'docs', 'help', 'mail', 'new', 'preview', 'shop', 'static', 'status', 'store', 'support', 'www')),
	CONSTRAINT "stores_default_locale_enabled" CHECK ("defaultLocale" = any("locales")),
	CONSTRAINT "stores_country_format" CHECK ("country" ~ '^[a-z]{2}$'),
	CONSTRAINT "stores_currency_format" CHECK ("currency" ~ '^[a-z]{3}$'),
	CONSTRAINT "stores_accent_color_format" CHECK ("accentColor" ~ '^#[0-9A-F]{6}$')
);

CREATE TABLE "skateshop"."users" (
	"id" text PRIMARY KEY,
	"email" text,
	"name" text,
	"imageUrl" text,
	"clerkUpdatedAt" timestamp with time zone,
	"deletedAt" timestamp with time zone,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL
);

CREATE TABLE "skateshop"."variants" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"productId" uuid NOT NULL,
	"storeId" uuid NOT NULL,
	"name" text NOT NULL,
	"options" jsonb DEFAULT '{}' NOT NULL,
	"sku" text,
	"price" integer NOT NULL,
	"inventory" integer DEFAULT 0 NOT NULL,
	"position" integer DEFAULT 0 NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "variants_id_storeId_unique" UNIQUE("id","storeId"),
	CONSTRAINT "variants_price_non_negative" CHECK ("price" >= 0),
	CONSTRAINT "variants_inventory_non_negative" CHECK ("inventory" >= 0)
);

CREATE INDEX "order_items_orderId_index" ON "skateshop"."order_items" ("orderId");

CREATE INDEX "order_items_variantId_index" ON "skateshop"."order_items" ("variantId");

CREATE INDEX "orders_storeId_index" ON "skateshop"."orders" ("storeId");

CREATE INDEX "orders_email_index" ON "skateshop"."orders" ("email");

CREATE INDEX "product_images_productId_position_index" ON "skateshop"."product_images" ("productId","position");

CREATE INDEX "products_storeId_index" ON "skateshop"."products" ("storeId");

CREATE INDEX "shipping_rates_storeId_index" ON "skateshop"."shipping_rates" ("storeId");

CREATE INDEX "stores_ownerId_index" ON "skateshop"."stores" ("ownerId");

CREATE INDEX "variants_productId_index" ON "skateshop"."variants" ("productId");

CREATE UNIQUE INDEX "variants_storeId_sku_index" ON "skateshop"."variants" ("storeId","sku") WHERE "sku" is not null;

ALTER TABLE "skateshop"."order_items" ADD CONSTRAINT "order_items_order_fk" FOREIGN KEY ("orderId","storeId") REFERENCES "skateshop"."orders"("id","storeId") ON DELETE CASCADE;

ALTER TABLE "skateshop"."order_items" ADD CONSTRAINT "order_items_variant_fk" FOREIGN KEY ("variantId","storeId") REFERENCES "skateshop"."variants"("id","storeId");

ALTER TABLE "skateshop"."orders" ADD CONSTRAINT "orders_storeId_stores_id_fkey" FOREIGN KEY ("storeId") REFERENCES "skateshop"."stores"("id") ON DELETE RESTRICT;

ALTER TABLE "skateshop"."product_images" ADD CONSTRAINT "product_images_product_fk" FOREIGN KEY ("productId","storeId") REFERENCES "skateshop"."products"("id","storeId") ON DELETE CASCADE;

ALTER TABLE "skateshop"."product_translations" ADD CONSTRAINT "product_translations_product_fk" FOREIGN KEY ("productId","storeId") REFERENCES "skateshop"."products"("id","storeId") ON DELETE CASCADE;

ALTER TABLE "skateshop"."products" ADD CONSTRAINT "products_storeId_stores_id_fkey" FOREIGN KEY ("storeId") REFERENCES "skateshop"."stores"("id") ON DELETE CASCADE;

ALTER TABLE "skateshop"."shipping_rates" ADD CONSTRAINT "shipping_rates_storeId_stores_id_fkey" FOREIGN KEY ("storeId") REFERENCES "skateshop"."stores"("id") ON DELETE CASCADE;

ALTER TABLE "skateshop"."stores" ADD CONSTRAINT "stores_ownerId_users_id_fkey" FOREIGN KEY ("ownerId") REFERENCES "skateshop"."users"("id");

ALTER TABLE "skateshop"."variants" ADD CONSTRAINT "variants_product_fk" FOREIGN KEY ("productId","storeId") REFERENCES "skateshop"."products"("id","storeId") ON DELETE CASCADE;
```

</details>

## Contents

| Table                                             | Name in the database             | Description |
| ------------------------------------------------- | -------------------------------- | ----------- |
| [orders](#table-orders)                           | `skateshop.orders`               |             |
| [orderItems](#table-orderItems)                   | `skateshop.order_items`          |             |
| [products](#table-products)                       | `skateshop.products`             |             |
| [productTranslations](#table-productTranslations) | `skateshop.product_translations` |             |
| [variants](#table-variants)                       | `skateshop.variants`             |             |
| [productImages](#table-productImages)             | `skateshop.product_images`       |             |
| [shippingRates](#table-shippingRates)             | `skateshop.shipping_rates`       |             |
| [stores](#table-stores)                           | `skateshop.stores`               |             |
| [users](#table-users)                             | `skateshop.users`                |             |

| Enum                                 | Name in the database       | Description |
| ------------------------------------ | -------------------------- | ----------- |
| [orderStatus](#enum-orderStatus)     | `skateshop.order_status`   |             |
| [productStatus](#enum-productStatus) | `skateshop.product_status` |             |

## Tables

<a id="table-orders"></a>

### orders

Table `skateshop.orders`.

![orders and the tables it relates to](tables/orders.svg)

| Column                    | Type                               | Constraints                           | Default                        | Description |
| ------------------------- | ---------------------------------- | ------------------------------------- | ------------------------------ | ----------- |
| `id`                      | `uuid`                             | PK NOT NULL                           | `.defaultRandom()`             |             |
| `storeId`                 | `uuid`                             | NOT NULL → [stores.id](#table-stores) |                                |             |
| `status`                  | [`orderStatus`](#enum-orderStatus) | NOT NULL                              | `.default("pending")`          |             |
| `email`                   | `text`                             | NULL                                  |                                |             |
| `locale`                  | `text`                             | NOT NULL                              |                                |             |
| `currency`                | `text`                             | NOT NULL                              |                                |             |
| `subtotal`                | `integer`                          | NOT NULL                              |                                |             |
| `applicationFee`          | `integer`                          | NOT NULL                              | `.default(0)`                  |             |
| `total`                   | `integer`                          | NOT NULL                              |                                |             |
| `stripeAccountId`         | `text`                             | NOT NULL                              |                                |             |
| `stripeCheckoutSessionId` | `text`                             | UNIQUE NOT NULL                       |                                |             |
| `stripePaymentIntentId`   | `text`                             | UNIQUE NULL                           |                                |             |
| `shippingAddress`         | `jsonb`                            | NULL                                  |                                |             |
| `shippingTotal`           | `integer`                          | NOT NULL                              | `.default(0)`                  |             |
| `shippingRateName`        | `text`                             | NULL                                  |                                |             |
| `trackingNumber`          | `text`                             | NULL                                  |                                |             |
| `refundedAmount`          | `integer`                          | NOT NULL                              | `.default(0)`                  |             |
| `paidAt`                  | `timestamp`                        | NULL                                  |                                |             |
| `shippedAt`               | `timestamp`                        | NULL                                  |                                |             |
| `refundedAt`              | `timestamp`                        | NULL                                  |                                |             |
| `createdAt`               | `timestamp`                        | NOT NULL                              | `.defaultNow()`                |             |
| `updatedAt`               | `timestamp`                        | NOT NULL                              | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."orders" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"storeId" uuid NOT NULL,
	"status" "skateshop"."order_status" DEFAULT 'pending'::"skateshop"."order_status" NOT NULL,
	"email" text,
	"locale" text NOT NULL,
	"currency" text NOT NULL,
	"subtotal" integer NOT NULL,
	"applicationFee" integer DEFAULT 0 NOT NULL,
	"total" integer NOT NULL,
	"stripeAccountId" text NOT NULL,
	"stripeCheckoutSessionId" text NOT NULL UNIQUE,
	"stripePaymentIntentId" text UNIQUE,
	"shippingAddress" jsonb,
	"shippingTotal" integer DEFAULT 0 NOT NULL,
	"shippingRateName" text,
	"trackingNumber" text,
	"refundedAmount" integer DEFAULT 0 NOT NULL,
	"paidAt" timestamp with time zone,
	"shippedAt" timestamp with time zone,
	"refundedAt" timestamp with time zone,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "orders_id_storeId_unique" UNIQUE("id","storeId"),
	CONSTRAINT "orders_amounts_non_negative" CHECK ("subtotal" >= 0 and "applicationFee" >= 0 and "total" >= 0),
	CONSTRAINT "orders_shipping_refund_non_negative" CHECK ("shippingTotal" >= 0 and "refundedAmount" >= 0)
);

CREATE INDEX "orders_storeId_index" ON "skateshop"."orders" ("storeId");

CREATE INDEX "orders_email_index" ON "skateshop"."orders" ("email");

ALTER TABLE "skateshop"."orders" ADD CONSTRAINT "orders_storeId_stores_id_fkey" FOREIGN KEY ("storeId") REFERENCES "skateshop"."stores"("id") ON DELETE RESTRICT;
```

#### Indexes

- INDEX `storeId`
- INDEX `email`
- UNIQUE `id`, `storeId`

#### References

- `storeId` → [stores.id](#table-stores) (many to one, on delete restrict)

#### Referenced by

- `id` → [orderItems.orderId](#table-orderItems) (one to many, on delete cascade)
- `id` → [orderItems.orderId](#table-orderItems) (one to many, defineRelations)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of orders.

```ts
db.select().from(orders);
```

```sql
select "id", "storeId", "status", "email", "locale", "currency", "subtotal", "applicationFee", "total", "stripeAccountId", "stripeCheckoutSessionId", "stripePaymentIntentId", "shippingAddress", "shippingTotal", "shippingRateName", "trackingNumber", "refundedAmount", "paidAt", "shippedAt", "refundedAt", "createdAt", "updatedAt"
from "skateshop"."orders"
```

**Count**: How many rows orders has.

```ts
db.select({ count: count() }).from(orders);
```

```sql
select count(*)
from "skateshop"."orders"
```

**Find many**: The rows of orders, through the relational query API.

```ts
db.query.orders.findMany();
```

```sql
select "d0"."id" as "id", "d0"."storeId" as "storeId", "d0"."status" as "status", "d0"."email" as "email", "d0"."locale" as "locale", "d0"."currency" as "currency", "d0"."subtotal" as "subtotal", "d0"."applicationFee" as "applicationFee", "d0"."total" as "total", "d0"."stripeAccountId" as "stripeAccountId", "d0"."stripeCheckoutSessionId" as "stripeCheckoutSessionId", "d0"."stripePaymentIntentId" as "stripePaymentIntentId", "d0"."shippingAddress" as "shippingAddress", "d0"."shippingTotal" as "shippingTotal", "d0"."shippingRateName" as "shippingRateName", "d0"."trackingNumber" as "trackingNumber", "d0"."refundedAmount" as "refundedAmount", "d0"."paidAt" as "paidAt", "d0"."shippedAt" as "shippedAt", "d0"."refundedAt" as "refundedAt", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."orders" as "d0"
```

**Find by primary key**: One row of orders, through the relational query API.

```ts
db.query.orders.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."storeId" as "storeId", "d0"."status" as "status", "d0"."email" as "email", "d0"."locale" as "locale", "d0"."currency" as "currency", "d0"."subtotal" as "subtotal", "d0"."applicationFee" as "applicationFee", "d0"."total" as "total", "d0"."stripeAccountId" as "stripeAccountId", "d0"."stripeCheckoutSessionId" as "stripeCheckoutSessionId", "d0"."stripePaymentIntentId" as "stripePaymentIntentId", "d0"."shippingAddress" as "shippingAddress", "d0"."shippingTotal" as "shippingTotal", "d0"."shippingRateName" as "shippingRateName", "d0"."trackingNumber" as "trackingNumber", "d0"."refundedAmount" as "refundedAmount", "d0"."paidAt" as "paidAt", "d0"."shippedAt" as "shippedAt", "d0"."refundedAt" as "refundedAt", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."orders" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to orders, giving the columns that have no default.

```ts
db.insert(orders).values({
  storeId: "00000000-0000-0000-0000-000000000000",
  locale: "locale",
  currency: "currency",
  subtotal: 1,
  total: 1,
  stripeAccountId: "stripeAccountId",
  stripeCheckoutSessionId: "stripeCheckoutSessionId",
});
```

```sql
insert into "skateshop"."orders" ("id", "storeId", "status", "email", "locale", "currency", "subtotal", "applicationFee", "total", "stripeAccountId", "stripeCheckoutSessionId", "stripePaymentIntentId", "shippingAddress", "shippingTotal", "shippingRateName", "trackingNumber", "refundedAmount", "paidAt", "shippedAt", "refundedAt", "createdAt", "updatedAt")
values (default, $1, default, default, $2, $3, $4, default, $5, $6, $7, default, default, default, default, default, default, default, default, default, default, default)
-- params: ["00000000-0000-0000-0000-000000000000","locale","currency",1,1,"stripeAccountId","stripeCheckoutSessionId"]
```

**Update**: Changes a row of orders, found by its primary key.

```ts
db.update(orders)
  .set({ storeId: "00000000-0000-0000-0000-000000000000" })
  .where(eq(orders.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."orders"
set "storeId" = $1, "updatedAt" = $2
where "skateshop"."orders"."id" = $3
-- params: ["00000000-0000-0000-0000-000000000000","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of orders, found by its primary key.

```ts
db.delete(orders).where(eq(orders.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."orders"
where "skateshop"."orders"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-orderItems"></a>

### orderItems

Table `skateshop.order_items`.

![orderItems and the tables it relates to](tables/orderItems.svg)

| Column        | Type      | Constraints                           | Default            | Description |
| ------------- | --------- | ------------------------------------- | ------------------ | ----------- |
| `id`          | `uuid`    | PK NOT NULL                           | `.defaultRandom()` |             |
| `orderId`     | `uuid`    | NOT NULL → [orders.id](#table-orders) |                    |             |
| `storeId`     | `uuid`    | NOT NULL                              |                    |             |
| `variantId`   | `uuid`    | NULL → [variants.id](#table-variants) |                    |             |
| `productName` | `text`    | NOT NULL                              |                    |             |
| `variantName` | `text`    | NOT NULL                              |                    |             |
| `unitPrice`   | `integer` | NOT NULL                              |                    |             |
| `quantity`    | `integer` | NOT NULL                              |                    |             |

#### Definition

```sql
CREATE TABLE "skateshop"."order_items" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"orderId" uuid NOT NULL,
	"storeId" uuid NOT NULL,
	"variantId" uuid,
	"productName" text NOT NULL,
	"variantName" text NOT NULL,
	"unitPrice" integer NOT NULL,
	"quantity" integer NOT NULL,
	CONSTRAINT "order_items_unit_price_non_negative" CHECK ("unitPrice" >= 0),
	CONSTRAINT "order_items_quantity_positive" CHECK ("quantity" > 0)
);

CREATE INDEX "order_items_orderId_index" ON "skateshop"."order_items" ("orderId");

CREATE INDEX "order_items_variantId_index" ON "skateshop"."order_items" ("variantId");

ALTER TABLE "skateshop"."order_items" ADD CONSTRAINT "order_items_order_fk" FOREIGN KEY ("orderId","storeId") REFERENCES "skateshop"."orders"("id","storeId") ON DELETE CASCADE;

ALTER TABLE "skateshop"."order_items" ADD CONSTRAINT "order_items_variant_fk" FOREIGN KEY ("variantId","storeId") REFERENCES "skateshop"."variants"("id","storeId");
```

#### Indexes

- INDEX `orderId`
- INDEX `variantId`

#### References

- `orderId` → [orders.id](#table-orders) (many to one, on delete cascade)
- `variantId` → [variants.id](#table-variants) (many to one)
- `orderId` → [orders.id](#table-orders) (many to one, defineRelations, no foreign key)
- `variantId` → [variants.id](#table-variants) (many to one, defineRelations, no foreign key)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of orderItems.

```ts
db.select().from(orderItems);
```

```sql
select "id", "orderId", "storeId", "variantId", "productName", "variantName", "unitPrice", "quantity"
from "skateshop"."order_items"
```

**Count**: How many rows orderItems has.

```ts
db.select({ count: count() }).from(orderItems);
```

```sql
select count(*)
from "skateshop"."order_items"
```

**Find many**: The rows of orderItems, through the relational query API.

```ts
db.query.orderItems.findMany();
```

```sql
select "d0"."id" as "id", "d0"."orderId" as "orderId", "d0"."storeId" as "storeId", "d0"."variantId" as "variantId", "d0"."productName" as "productName", "d0"."variantName" as "variantName", "d0"."unitPrice" as "unitPrice", "d0"."quantity" as "quantity"
from "skateshop"."order_items" as "d0"
```

**Find by primary key**: One row of orderItems, through the relational query API.

```ts
db.query.orderItems.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."orderId" as "orderId", "d0"."storeId" as "storeId", "d0"."variantId" as "variantId", "d0"."productName" as "productName", "d0"."variantName" as "variantName", "d0"."unitPrice" as "unitPrice", "d0"."quantity" as "quantity"
from "skateshop"."order_items" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to orderItems, giving the columns that have no default.

```ts
db.insert(orderItems).values({
  orderId: "00000000-0000-0000-0000-000000000000",
  storeId: "00000000-0000-0000-0000-000000000000",
  productName: "productName",
  variantName: "variantName",
  unitPrice: 1,
  quantity: 1,
});
```

```sql
insert into "skateshop"."order_items" ("id", "orderId", "storeId", "variantId", "productName", "variantName", "unitPrice", "quantity")
values (default, $1, $2, default, $3, $4, $5, $6)
-- params: ["00000000-0000-0000-0000-000000000000","00000000-0000-0000-0000-000000000000","productName","variantName",1,1]
```

**Update**: Changes a row of orderItems, found by its primary key.

```ts
db.update(orderItems)
  .set({ orderId: "00000000-0000-0000-0000-000000000000" })
  .where(eq(orderItems.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."order_items"
set "orderId" = $1
where "skateshop"."order_items"."id" = $2
-- params: ["00000000-0000-0000-0000-000000000000","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of orderItems, found by its primary key.

```ts
db.delete(orderItems).where(eq(orderItems.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."order_items"
where "skateshop"."order_items"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-products"></a>

### products

Table `skateshop.products`.

![products and the tables it relates to](tables/products.svg)

| Column      | Type                                   | Constraints                           | Default                        | Description |
| ----------- | -------------------------------------- | ------------------------------------- | ------------------------------ | ----------- |
| `id`        | `uuid`                                 | PK NOT NULL                           | `.defaultRandom()`             |             |
| `storeId`   | `uuid`                                 | NOT NULL → [stores.id](#table-stores) |                                |             |
| `status`    | [`productStatus`](#enum-productStatus) | NOT NULL                              | `.default("draft")`            |             |
| `createdAt` | `timestamp`                            | NOT NULL                              | `.defaultNow()`                |             |
| `updatedAt` | `timestamp`                            | NOT NULL                              | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."products" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"storeId" uuid NOT NULL,
	"status" "skateshop"."product_status" DEFAULT 'draft'::"skateshop"."product_status" NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "products_id_storeId_unique" UNIQUE("id","storeId")
);

CREATE INDEX "products_storeId_index" ON "skateshop"."products" ("storeId");

ALTER TABLE "skateshop"."products" ADD CONSTRAINT "products_storeId_stores_id_fkey" FOREIGN KEY ("storeId") REFERENCES "skateshop"."stores"("id") ON DELETE CASCADE;
```

#### Indexes

- INDEX `storeId`
- UNIQUE `id`, `storeId`

#### References

- `storeId` → [stores.id](#table-stores) (many to one, on delete cascade)

#### Referenced by

- `id` → [productTranslations.productId](#table-productTranslations) (one to many, on delete cascade)
- `id` → [variants.productId](#table-variants) (one to many, on delete cascade)
- `id` → [productImages.productId](#table-productImages) (one to many, on delete cascade)
- `id` → [productTranslations.productId](#table-productTranslations) (one to many, defineRelations)
- `id` → [variants.productId](#table-variants) (one to many, defineRelations)
- `id` → [productImages.productId](#table-productImages) (one to many, defineRelations)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of products.

```ts
db.select().from(products);
```

```sql
select "id", "storeId", "status", "createdAt", "updatedAt"
from "skateshop"."products"
```

**Count**: How many rows products has.

```ts
db.select({ count: count() }).from(products);
```

```sql
select count(*)
from "skateshop"."products"
```

**Find many**: The rows of products, through the relational query API.

```ts
db.query.products.findMany();
```

```sql
select "d0"."id" as "id", "d0"."storeId" as "storeId", "d0"."status" as "status", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."products" as "d0"
```

**Find by primary key**: One row of products, through the relational query API.

```ts
db.query.products.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."storeId" as "storeId", "d0"."status" as "status", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."products" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to products, giving the columns that have no default.

```ts
db.insert(products).values({ storeId: "00000000-0000-0000-0000-000000000000" });
```

```sql
insert into "skateshop"."products" ("id", "storeId", "status", "createdAt", "updatedAt")
values (default, $1, default, default, default)
-- params: ["00000000-0000-0000-0000-000000000000"]
```

**Update**: Changes a row of products, found by its primary key.

```ts
db.update(products)
  .set({ storeId: "00000000-0000-0000-0000-000000000000" })
  .where(eq(products.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."products"
set "storeId" = $1, "updatedAt" = $2
where "skateshop"."products"."id" = $3
-- params: ["00000000-0000-0000-0000-000000000000","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of products, found by its primary key.

```ts
db.delete(products).where(eq(products.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."products"
where "skateshop"."products"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-productTranslations"></a>

### productTranslations

Table `skateshop.product_translations`.

![productTranslations and the tables it relates to](tables/productTranslations.svg)

| Column        | Type        | Constraints                                  | Default                        | Description |
| ------------- | ----------- | -------------------------------------------- | ------------------------------ | ----------- |
| `productId`   | `uuid`      | PK NOT NULL → [products.id](#table-products) |                                |             |
| `storeId`     | `uuid`      | NOT NULL                                     |                                |             |
| `locale`      | `text`      | PK NOT NULL                                  |                                |             |
| `name`        | `text`      | NOT NULL                                     |                                |             |
| `description` | `text`      | NULL                                         |                                |             |
| `slug`        | `text`      | NOT NULL                                     |                                |             |
| `createdAt`   | `timestamp` | NOT NULL                                     | `.defaultNow()`                |             |
| `updatedAt`   | `timestamp` | NOT NULL                                     | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."product_translations" (
	"productId" uuid,
	"storeId" uuid NOT NULL,
	"locale" text,
	"name" text NOT NULL,
	"description" text,
	"slug" text NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "product_translations_pkey" PRIMARY KEY("productId","locale"),
	CONSTRAINT "product_translations_storeId_locale_slug_unique" UNIQUE("storeId","locale","slug"),
	CONSTRAINT "product_translations_slug_format" CHECK ("slug" ~ '^[^/?#%[:space:]]+$' and "slug" not in ('.', '..', 'checkout', 'cart'))
);

ALTER TABLE "skateshop"."product_translations" ADD CONSTRAINT "product_translations_product_fk" FOREIGN KEY ("productId","storeId") REFERENCES "skateshop"."products"("id","storeId") ON DELETE CASCADE;
```

#### Indexes

- PRIMARY KEY `productId`, `locale`
- UNIQUE `storeId`, `locale`, `slug`

#### References

- `productId` → [products.id](#table-products) (many to one, on delete cascade)
- `productId` → [products.id](#table-products) (many to one, defineRelations, no foreign key)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of productTranslations.

```ts
db.select().from(productTranslations);
```

```sql
select "productId", "storeId", "locale", "name", "description", "slug", "createdAt", "updatedAt"
from "skateshop"."product_translations"
```

**Count**: How many rows productTranslations has.

```ts
db.select({ count: count() }).from(productTranslations);
```

```sql
select count(*)
from "skateshop"."product_translations"
```

**Find many**: The rows of productTranslations, through the relational query API.

```ts
db.query.productTranslations.findMany();
```

```sql
select "d0"."productId" as "productId", "d0"."storeId" as "storeId", "d0"."locale" as "locale", "d0"."name" as "name", "d0"."description" as "description", "d0"."slug" as "slug", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."product_translations" as "d0"
```

**Find by primary key**: One row of productTranslations, through the relational query API.

```ts
db.query.productTranslations.findFirst({
  where: { productId: "00000000-0000-0000-0000-000000000000", locale: "locale" },
});
```

```sql
select "d0"."productId" as "productId", "d0"."storeId" as "storeId", "d0"."locale" as "locale", "d0"."name" as "name", "d0"."description" as "description", "d0"."slug" as "slug", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."product_translations" as "d0"
where (("d0"."productId" = $1) and ("d0"."locale" = $2))
limit $3
-- params: ["00000000-0000-0000-0000-000000000000","locale",1]
```

**Insert**: Adds a row to productTranslations, giving the columns that have no default.

```ts
db.insert(productTranslations).values({
  productId: "00000000-0000-0000-0000-000000000000",
  storeId: "00000000-0000-0000-0000-000000000000",
  locale: "locale",
  name: "name",
  slug: "slug",
});
```

```sql
insert into "skateshop"."product_translations" ("productId", "storeId", "locale", "name", "description", "slug", "createdAt", "updatedAt")
values ($1, $2, $3, $4, default, $5, default, default)
-- params: ["00000000-0000-0000-0000-000000000000","00000000-0000-0000-0000-000000000000","locale","name","slug"]
```

**Update**: Changes a row of productTranslations, found by its primary key.

```ts
db.update(productTranslations)
  .set({ storeId: "00000000-0000-0000-0000-000000000000" })
  .where(
    and(
      eq(productTranslations.productId, "00000000-0000-0000-0000-000000000000"),
      eq(productTranslations.locale, "locale"),
    ),
  );
```

```sql
update "skateshop"."product_translations"
set "storeId" = $1, "updatedAt" = $2
where (("skateshop"."product_translations"."productId" = $3) and ("skateshop"."product_translations"."locale" = $4))
-- params: ["00000000-0000-0000-0000-000000000000","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000","locale"]
```

**Delete**: Deletes a row of productTranslations, found by its primary key.

```ts
db.delete(productTranslations).where(
  and(
    eq(productTranslations.productId, "00000000-0000-0000-0000-000000000000"),
    eq(productTranslations.locale, "locale"),
  ),
);
```

```sql
delete from "skateshop"."product_translations"
where (("skateshop"."product_translations"."productId" = $1) and ("skateshop"."product_translations"."locale" = $2))
-- params: ["00000000-0000-0000-0000-000000000000","locale"]
```

</details>

<a id="table-variants"></a>

### variants

Table `skateshop.variants`.

![variants and the tables it relates to](tables/variants.svg)

| Column      | Type        | Constraints                               | Default                        | Description |
| ----------- | ----------- | ----------------------------------------- | ------------------------------ | ----------- |
| `id`        | `uuid`      | PK NOT NULL                               | `.defaultRandom()`             |             |
| `productId` | `uuid`      | NOT NULL → [products.id](#table-products) |                                |             |
| `storeId`   | `uuid`      | NOT NULL                                  |                                |             |
| `name`      | `text`      | NOT NULL                                  |                                |             |
| `options`   | `jsonb`     | NOT NULL                                  | `.default({})`                 |             |
| `sku`       | `text`      | NULL                                      |                                |             |
| `price`     | `integer`   | NOT NULL                                  |                                |             |
| `inventory` | `integer`   | NOT NULL                                  | `.default(0)`                  |             |
| `position`  | `integer`   | NOT NULL                                  | `.default(0)`                  |             |
| `createdAt` | `timestamp` | NOT NULL                                  | `.defaultNow()`                |             |
| `updatedAt` | `timestamp` | NOT NULL                                  | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."variants" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"productId" uuid NOT NULL,
	"storeId" uuid NOT NULL,
	"name" text NOT NULL,
	"options" jsonb DEFAULT '{}' NOT NULL,
	"sku" text,
	"price" integer NOT NULL,
	"inventory" integer DEFAULT 0 NOT NULL,
	"position" integer DEFAULT 0 NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "variants_id_storeId_unique" UNIQUE("id","storeId"),
	CONSTRAINT "variants_price_non_negative" CHECK ("price" >= 0),
	CONSTRAINT "variants_inventory_non_negative" CHECK ("inventory" >= 0)
);

CREATE INDEX "variants_productId_index" ON "skateshop"."variants" ("productId");

CREATE UNIQUE INDEX "variants_storeId_sku_index" ON "skateshop"."variants" ("storeId","sku") WHERE "sku" is not null;

ALTER TABLE "skateshop"."variants" ADD CONSTRAINT "variants_product_fk" FOREIGN KEY ("productId","storeId") REFERENCES "skateshop"."products"("id","storeId") ON DELETE CASCADE;
```

#### Indexes

- INDEX `productId`
- UNIQUE `id`, `storeId`
- UNIQUE `storeId`, `sku`

#### References

- `productId` → [products.id](#table-products) (many to one, on delete cascade)
- `productId` → [products.id](#table-products) (many to one, defineRelations, no foreign key)

#### Referenced by

- `id` → [orderItems.variantId](#table-orderItems) (one to many)
- `id` → [orderItems.variantId](#table-orderItems) (one to many, defineRelations)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of variants.

```ts
db.select().from(variants);
```

```sql
select "id", "productId", "storeId", "name", "options", "sku", "price", "inventory", "position", "createdAt", "updatedAt"
from "skateshop"."variants"
```

**Count**: How many rows variants has.

```ts
db.select({ count: count() }).from(variants);
```

```sql
select count(*)
from "skateshop"."variants"
```

**Find many**: The rows of variants, through the relational query API.

```ts
db.query.variants.findMany();
```

```sql
select "d0"."id" as "id", "d0"."productId" as "productId", "d0"."storeId" as "storeId", "d0"."name" as "name", "d0"."options" as "options", "d0"."sku" as "sku", "d0"."price" as "price", "d0"."inventory" as "inventory", "d0"."position" as "position", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."variants" as "d0"
```

**Find by primary key**: One row of variants, through the relational query API.

```ts
db.query.variants.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."productId" as "productId", "d0"."storeId" as "storeId", "d0"."name" as "name", "d0"."options" as "options", "d0"."sku" as "sku", "d0"."price" as "price", "d0"."inventory" as "inventory", "d0"."position" as "position", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."variants" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to variants, giving the columns that have no default.

```ts
db.insert(variants).values({
  productId: "00000000-0000-0000-0000-000000000000",
  storeId: "00000000-0000-0000-0000-000000000000",
  name: "name",
  price: 1,
});
```

```sql
insert into "skateshop"."variants" ("id", "productId", "storeId", "name", "options", "sku", "price", "inventory", "position", "createdAt", "updatedAt")
values (default, $1, $2, $3, default, default, $4, default, default, default, default)
-- params: ["00000000-0000-0000-0000-000000000000","00000000-0000-0000-0000-000000000000","name",1]
```

**Update**: Changes a row of variants, found by its primary key.

```ts
db.update(variants)
  .set({ productId: "00000000-0000-0000-0000-000000000000" })
  .where(eq(variants.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."variants"
set "productId" = $1, "updatedAt" = $2
where "skateshop"."variants"."id" = $3
-- params: ["00000000-0000-0000-0000-000000000000","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of variants, found by its primary key.

```ts
db.delete(variants).where(eq(variants.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."variants"
where "skateshop"."variants"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-productImages"></a>

### productImages

Table `skateshop.product_images`.

![productImages and the tables it relates to](tables/productImages.svg)

| Column      | Type        | Constraints                               | Default                        | Description |
| ----------- | ----------- | ----------------------------------------- | ------------------------------ | ----------- |
| `id`        | `uuid`      | PK NOT NULL                               | `.defaultRandom()`             |             |
| `productId` | `uuid`      | NOT NULL → [products.id](#table-products) |                                |             |
| `storeId`   | `uuid`      | NOT NULL                                  |                                |             |
| `key`       | `text`      | UNIQUE NOT NULL                           |                                |             |
| `url`       | `text`      | NOT NULL                                  |                                |             |
| `alt`       | `text`      | NULL                                      |                                |             |
| `position`  | `integer`   | NOT NULL                                  | `.default(0)`                  |             |
| `width`     | `integer`   | NULL                                      |                                |             |
| `height`    | `integer`   | NULL                                      |                                |             |
| `createdAt` | `timestamp` | NOT NULL                                  | `.defaultNow()`                |             |
| `updatedAt` | `timestamp` | NOT NULL                                  | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."product_images" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"productId" uuid NOT NULL,
	"storeId" uuid NOT NULL,
	"key" text NOT NULL UNIQUE,
	"url" text NOT NULL,
	"alt" text,
	"position" integer DEFAULT 0 NOT NULL,
	"width" integer,
	"height" integer,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "product_images_size_positive" CHECK ("width" > 0 and "height" > 0)
);

CREATE INDEX "product_images_productId_position_index" ON "skateshop"."product_images" ("productId","position");

ALTER TABLE "skateshop"."product_images" ADD CONSTRAINT "product_images_product_fk" FOREIGN KEY ("productId","storeId") REFERENCES "skateshop"."products"("id","storeId") ON DELETE CASCADE;
```

#### Indexes

- INDEX `productId`, `position`

#### References

- `productId` → [products.id](#table-products) (many to one, on delete cascade)
- `productId` → [products.id](#table-products) (many to one, defineRelations, no foreign key)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of productImages.

```ts
db.select().from(productImages);
```

```sql
select "id", "productId", "storeId", "key", "url", "alt", "position", "width", "height", "createdAt", "updatedAt"
from "skateshop"."product_images"
```

**Count**: How many rows productImages has.

```ts
db.select({ count: count() }).from(productImages);
```

```sql
select count(*)
from "skateshop"."product_images"
```

**Find many**: The rows of productImages, through the relational query API.

```ts
db.query.productImages.findMany();
```

```sql
select "d0"."id" as "id", "d0"."productId" as "productId", "d0"."storeId" as "storeId", "d0"."key" as "key", "d0"."url" as "url", "d0"."alt" as "alt", "d0"."position" as "position", "d0"."width" as "width", "d0"."height" as "height", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."product_images" as "d0"
```

**Find by primary key**: One row of productImages, through the relational query API.

```ts
db.query.productImages.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."productId" as "productId", "d0"."storeId" as "storeId", "d0"."key" as "key", "d0"."url" as "url", "d0"."alt" as "alt", "d0"."position" as "position", "d0"."width" as "width", "d0"."height" as "height", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."product_images" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to productImages, giving the columns that have no default.

```ts
db.insert(productImages).values({
  productId: "00000000-0000-0000-0000-000000000000",
  storeId: "00000000-0000-0000-0000-000000000000",
  key: "key",
  url: "url",
});
```

```sql
insert into "skateshop"."product_images" ("id", "productId", "storeId", "key", "url", "alt", "position", "width", "height", "createdAt", "updatedAt")
values (default, $1, $2, $3, $4, default, default, default, default, default, default)
-- params: ["00000000-0000-0000-0000-000000000000","00000000-0000-0000-0000-000000000000","key","url"]
```

**Update**: Changes a row of productImages, found by its primary key.

```ts
db.update(productImages)
  .set({ productId: "00000000-0000-0000-0000-000000000000" })
  .where(eq(productImages.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."product_images"
set "productId" = $1, "updatedAt" = $2
where "skateshop"."product_images"."id" = $3
-- params: ["00000000-0000-0000-0000-000000000000","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of productImages, found by its primary key.

```ts
db.delete(productImages).where(eq(productImages.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."product_images"
where "skateshop"."product_images"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-shippingRates"></a>

### shippingRates

Table `skateshop.shipping_rates`.

![shippingRates and the tables it relates to](tables/shippingRates.svg)

| Column      | Type        | Constraints                           | Default                        | Description |
| ----------- | ----------- | ------------------------------------- | ------------------------------ | ----------- |
| `id`        | `uuid`      | PK NOT NULL                           | `.defaultRandom()`             |             |
| `storeId`   | `uuid`      | NOT NULL → [stores.id](#table-stores) |                                |             |
| `name`      | `text`      | NOT NULL                              |                                |             |
| `amount`    | `integer`   | NOT NULL                              |                                |             |
| `createdAt` | `timestamp` | NOT NULL                              | `.defaultNow()`                |             |
| `updatedAt` | `timestamp` | NOT NULL                              | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."shipping_rates" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"storeId" uuid NOT NULL,
	"name" text NOT NULL,
	"amount" integer NOT NULL,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "shipping_rates_id_storeId_unique" UNIQUE("id","storeId"),
	CONSTRAINT "shipping_rates_amount_non_negative" CHECK ("amount" >= 0)
);

CREATE INDEX "shipping_rates_storeId_index" ON "skateshop"."shipping_rates" ("storeId");

ALTER TABLE "skateshop"."shipping_rates" ADD CONSTRAINT "shipping_rates_storeId_stores_id_fkey" FOREIGN KEY ("storeId") REFERENCES "skateshop"."stores"("id") ON DELETE CASCADE;
```

#### Indexes

- INDEX `storeId`
- UNIQUE `id`, `storeId`

#### References

- `storeId` → [stores.id](#table-stores) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of shippingRates.

```ts
db.select().from(shippingRates);
```

```sql
select "id", "storeId", "name", "amount", "createdAt", "updatedAt"
from "skateshop"."shipping_rates"
```

**Count**: How many rows shippingRates has.

```ts
db.select({ count: count() }).from(shippingRates);
```

```sql
select count(*)
from "skateshop"."shipping_rates"
```

**Find many**: The rows of shippingRates, through the relational query API.

```ts
db.query.shippingRates.findMany();
```

```sql
select "d0"."id" as "id", "d0"."storeId" as "storeId", "d0"."name" as "name", "d0"."amount" as "amount", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."shipping_rates" as "d0"
```

**Find by primary key**: One row of shippingRates, through the relational query API.

```ts
db.query.shippingRates.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."storeId" as "storeId", "d0"."name" as "name", "d0"."amount" as "amount", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."shipping_rates" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to shippingRates, giving the columns that have no default.

```ts
db.insert(shippingRates).values({
  storeId: "00000000-0000-0000-0000-000000000000",
  name: "name",
  amount: 1,
});
```

```sql
insert into "skateshop"."shipping_rates" ("id", "storeId", "name", "amount", "createdAt", "updatedAt")
values (default, $1, $2, $3, default, default)
-- params: ["00000000-0000-0000-0000-000000000000","name",1]
```

**Update**: Changes a row of shippingRates, found by its primary key.

```ts
db.update(shippingRates)
  .set({ storeId: "00000000-0000-0000-0000-000000000000" })
  .where(eq(shippingRates.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."shipping_rates"
set "storeId" = $1, "updatedAt" = $2
where "skateshop"."shipping_rates"."id" = $3
-- params: ["00000000-0000-0000-0000-000000000000","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of shippingRates, found by its primary key.

```ts
db.delete(shippingRates).where(eq(shippingRates.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."shipping_rates"
where "skateshop"."shipping_rates"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-stores"></a>

### stores

Table `skateshop.stores`.

![stores and the tables it relates to](tables/stores.svg)

| Column              | Type        | Constraints                         | Default                           | Description |
| ------------------- | ----------- | ----------------------------------- | --------------------------------- | ----------- |
| `id`                | `uuid`      | PK NOT NULL                         | `.defaultRandom()`                |             |
| `slug`              | `text`      | UNIQUE NOT NULL                     |                                   |             |
| `name`              | `text`      | NOT NULL                            |                                   |             |
| `description`       | `text`      | NULL                                |                                   |             |
| `ownerId`           | `text`      | NOT NULL → [users.id](#table-users) |                                   |             |
| `defaultLocale`     | `text`      | NOT NULL                            | `.default("en")`                  |             |
| `locales`           | `text[]`    | NOT NULL                            | ``.default(sql`'{en}'::text[]`)`` |             |
| `country`           | `text`      | NOT NULL                            | `.default("us")`                  |             |
| `currency`          | `text`      | NOT NULL                            | `.default("usd")`                 |             |
| `stripeAccountId`   | `text`      | UNIQUE NULL                         |                                   |             |
| `canAcceptPayments` | `boolean`   | NOT NULL                            | `.default(false)`                 |             |
| `logo`              | `text`      | NULL                                |                                   |             |
| `logoKey`           | `text`      | NULL                                |                                   |             |
| `accentColor`       | `text`      | NULL                                |                                   |             |
| `coverImage`        | `text`      | NULL                                |                                   |             |
| `coverImageKey`     | `text`      | NULL                                |                                   |             |
| `coverHeadline`     | `jsonb`     | NULL                                |                                   |             |
| `coverTagline`      | `jsonb`     | NULL                                |                                   |             |
| `archivedAt`        | `timestamp` | NULL                                |                                   |             |
| `createdAt`         | `timestamp` | NOT NULL                            | `.defaultNow()`                   |             |
| `updatedAt`         | `timestamp` | NOT NULL                            | `.defaultNow()` `.$onUpdate()`    |             |

#### Definition

```sql
CREATE TABLE "skateshop"."stores" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	"slug" text NOT NULL UNIQUE,
	"name" text NOT NULL,
	"description" text,
	"ownerId" text NOT NULL,
	"defaultLocale" text DEFAULT 'en' NOT NULL,
	"locales" text[] DEFAULT '{en}'::text[] NOT NULL,
	"country" text DEFAULT 'us' NOT NULL,
	"currency" text DEFAULT 'usd' NOT NULL,
	"stripeAccountId" text UNIQUE,
	"canAcceptPayments" boolean DEFAULT false NOT NULL,
	"logo" text,
	"logoKey" text,
	"accentColor" text,
	"coverImage" text,
	"coverImageKey" text,
	"coverHeadline" jsonb,
	"coverTagline" jsonb,
	"archivedAt" timestamp with time zone,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "stores_slug_format" CHECK ("slug" ~ '^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$' and "slug" !~ '--' and "slug" not in ('accounts', 'admin', 'api', 'app', 'assets', 'auth', 'blog', 'cdn', 'clerk', 'clkmail', 'dashboard', 'docs', 'help', 'mail', 'new', 'preview', 'shop', 'static', 'status', 'store', 'support', 'www')),
	CONSTRAINT "stores_default_locale_enabled" CHECK ("defaultLocale" = any("locales")),
	CONSTRAINT "stores_country_format" CHECK ("country" ~ '^[a-z]{2}$'),
	CONSTRAINT "stores_currency_format" CHECK ("currency" ~ '^[a-z]{3}$'),
	CONSTRAINT "stores_accent_color_format" CHECK ("accentColor" ~ '^#[0-9A-F]{6}$')
);

CREATE INDEX "stores_ownerId_index" ON "skateshop"."stores" ("ownerId");

ALTER TABLE "skateshop"."stores" ADD CONSTRAINT "stores_ownerId_users_id_fkey" FOREIGN KEY ("ownerId") REFERENCES "skateshop"."users"("id");
```

#### Indexes

- INDEX `ownerId`

#### References

- `ownerId` → [users.id](#table-users) (many to one)

#### Referenced by

- `id` → [orders.storeId](#table-orders) (one to many, on delete restrict)
- `id` → [products.storeId](#table-products) (one to many, on delete cascade)
- `id` → [shippingRates.storeId](#table-shippingRates) (one to many, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of stores.

```ts
db.select().from(stores);
```

```sql
select "id", "slug", "name", "description", "ownerId", "defaultLocale", "locales", "country", "currency", "stripeAccountId", "canAcceptPayments", "logo", "logoKey", "accentColor", "coverImage", "coverImageKey", "coverHeadline", "coverTagline", "archivedAt", "createdAt", "updatedAt"
from "skateshop"."stores"
```

**Count**: How many rows stores has.

```ts
db.select({ count: count() }).from(stores);
```

```sql
select count(*)
from "skateshop"."stores"
```

**Find many**: The rows of stores, through the relational query API.

```ts
db.query.stores.findMany();
```

```sql
select "d0"."id" as "id", "d0"."slug" as "slug", "d0"."name" as "name", "d0"."description" as "description", "d0"."ownerId" as "ownerId", "d0"."defaultLocale" as "defaultLocale", "d0"."locales" as "locales", "d0"."country" as "country", "d0"."currency" as "currency", "d0"."stripeAccountId" as "stripeAccountId", "d0"."canAcceptPayments" as "canAcceptPayments", "d0"."logo" as "logo", "d0"."logoKey" as "logoKey", "d0"."accentColor" as "accentColor", "d0"."coverImage" as "coverImage", "d0"."coverImageKey" as "coverImageKey", "d0"."coverHeadline" as "coverHeadline", "d0"."coverTagline" as "coverTagline", "d0"."archivedAt" as "archivedAt", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."stores" as "d0"
```

**Find by primary key**: One row of stores, through the relational query API.

```ts
db.query.stores.findFirst({ where: { id: "00000000-0000-0000-0000-000000000000" } });
```

```sql
select "d0"."id" as "id", "d0"."slug" as "slug", "d0"."name" as "name", "d0"."description" as "description", "d0"."ownerId" as "ownerId", "d0"."defaultLocale" as "defaultLocale", "d0"."locales" as "locales", "d0"."country" as "country", "d0"."currency" as "currency", "d0"."stripeAccountId" as "stripeAccountId", "d0"."canAcceptPayments" as "canAcceptPayments", "d0"."logo" as "logo", "d0"."logoKey" as "logoKey", "d0"."accentColor" as "accentColor", "d0"."coverImage" as "coverImage", "d0"."coverImageKey" as "coverImageKey", "d0"."coverHeadline" as "coverHeadline", "d0"."coverTagline" as "coverTagline", "d0"."archivedAt" as "archivedAt", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."stores" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["00000000-0000-0000-0000-000000000000",1]
```

**Insert**: Adds a row to stores, giving the columns that have no default.

```ts
db.insert(stores).values({ slug: "slug", name: "name", ownerId: "ownerId" });
```

```sql
insert into "skateshop"."stores" ("id", "slug", "name", "description", "ownerId", "defaultLocale", "locales", "country", "currency", "stripeAccountId", "canAcceptPayments", "logo", "logoKey", "accentColor", "coverImage", "coverImageKey", "coverHeadline", "coverTagline", "archivedAt", "createdAt", "updatedAt")
values (default, $1, $2, default, $3, default, default, default, default, default, default, default, default, default, default, default, default, default, default, default, default)
-- params: ["slug","name","ownerId"]
```

**Update**: Changes a row of stores, found by its primary key.

```ts
db.update(stores)
  .set({ slug: "slug" })
  .where(eq(stores.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
update "skateshop"."stores"
set "slug" = $1, "updatedAt" = $2
where "skateshop"."stores"."id" = $3
-- params: ["slug","2026-01-01T00:00:00.000Z","00000000-0000-0000-0000-000000000000"]
```

**Delete**: Deletes a row of stores, found by its primary key.

```ts
db.delete(stores).where(eq(stores.id, "00000000-0000-0000-0000-000000000000"));
```

```sql
delete from "skateshop"."stores"
where "skateshop"."stores"."id" = $1
-- params: ["00000000-0000-0000-0000-000000000000"]
```

</details>

<a id="table-users"></a>

### users

Table `skateshop.users`.

![users and the tables it relates to](tables/users.svg)

| Column           | Type        | Constraints | Default                        | Description |
| ---------------- | ----------- | ----------- | ------------------------------ | ----------- |
| `id`             | `text`      | PK NOT NULL |                                |             |
| `email`          | `text`      | NULL        |                                |             |
| `name`           | `text`      | NULL        |                                |             |
| `imageUrl`       | `text`      | NULL        |                                |             |
| `clerkUpdatedAt` | `timestamp` | NULL        |                                |             |
| `deletedAt`      | `timestamp` | NULL        |                                |             |
| `createdAt`      | `timestamp` | NOT NULL    | `.defaultNow()`                |             |
| `updatedAt`      | `timestamp` | NOT NULL    | `.defaultNow()` `.$onUpdate()` |             |

#### Definition

```sql
CREATE TABLE "skateshop"."users" (
	"id" text PRIMARY KEY,
	"email" text,
	"name" text,
	"imageUrl" text,
	"clerkUpdatedAt" timestamp with time zone,
	"deletedAt" timestamp with time zone,
	"createdAt" timestamp with time zone DEFAULT now() NOT NULL,
	"updatedAt" timestamp with time zone DEFAULT now() NOT NULL
);
```

#### Referenced by

- `id` → [stores.ownerId](#table-stores) (one to many)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of users.

```ts
db.select().from(users);
```

```sql
select "id", "email", "name", "imageUrl", "clerkUpdatedAt", "deletedAt", "createdAt", "updatedAt"
from "skateshop"."users"
```

**Count**: How many rows users has.

```ts
db.select({ count: count() }).from(users);
```

```sql
select count(*)
from "skateshop"."users"
```

**Find many**: The rows of users, through the relational query API.

```ts
db.query.users.findMany();
```

```sql
select "d0"."id" as "id", "d0"."email" as "email", "d0"."name" as "name", "d0"."imageUrl" as "imageUrl", "d0"."clerkUpdatedAt" as "clerkUpdatedAt", "d0"."deletedAt" as "deletedAt", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."users" as "d0"
```

**Find by primary key**: One row of users, through the relational query API.

```ts
db.query.users.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."email" as "email", "d0"."name" as "name", "d0"."imageUrl" as "imageUrl", "d0"."clerkUpdatedAt" as "clerkUpdatedAt", "d0"."deletedAt" as "deletedAt", "d0"."createdAt" as "createdAt", "d0"."updatedAt" as "updatedAt"
from "skateshop"."users" as "d0"
where "d0"."id" = $1
limit $2
-- params: ["id",1]
```

**Insert**: Adds a row to users, giving the columns that have no default.

```ts
db.insert(users).values({ id: "id" });
```

```sql
insert into "skateshop"."users" ("id", "email", "name", "imageUrl", "clerkUpdatedAt", "deletedAt", "createdAt", "updatedAt")
values ($1, default, default, default, default, default, default, default)
-- params: ["id"]
```

**Update**: Changes a row of users, found by its primary key.

```ts
db.update(users).set({ email: "email" }).where(eq(users.id, "id"));
```

```sql
update "skateshop"."users"
set "email" = $1, "updatedAt" = $2
where "skateshop"."users"."id" = $3
-- params: ["email","2026-01-01T00:00:00.000Z","id"]
```

**Delete**: Deletes a row of users, found by its primary key.

```ts
db.delete(users).where(eq(users.id, "id"));
```

```sql
delete from "skateshop"."users"
where "skateshop"."users"."id" = $1
-- params: ["id"]
```

</details>

## Enums

<a id="enum-orderStatus"></a>

### orderStatus

Type `skateshop.order_status`.

- `pending`
- `paid`
- `fulfilled`
- `canceled`
- `refunded`

#### Definition

```sql
CREATE TYPE "skateshop"."order_status" AS ENUM('pending', 'paid', 'fulfilled', 'canceled', 'refunded');
```

<a id="enum-productStatus"></a>

### productStatus

Type `skateshop.product_status`.

- `draft`
- `active`
- `archived`

#### Definition

```sql
CREATE TYPE "skateshop"."product_status" AS ENUM('draft', 'active', 'archived');
```
