SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

CREATE EXTENSION IF NOT EXISTS btree_gin WITH SCHEMA public;

COMMENT ON EXTENSION btree_gin IS 'support for indexing common datatypes in GIN';

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';

CREATE EXTENSION IF NOT EXISTS citext WITH SCHEMA public;

COMMENT ON EXTENSION citext IS 'data type for case-insensitive character strings';

CREATE EXTENSION IF NOT EXISTS hstore WITH SCHEMA public;

COMMENT ON EXTENSION hstore IS 'data type for storing sets of (key, value) pairs';

CREATE EXTENSION IF NOT EXISTS ltree WITH SCHEMA public;

COMMENT ON EXTENSION ltree IS 'data type for hierarchical tree-like structures';

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';

CREATE EXTENSION IF NOT EXISTS unaccent WITH SCHEMA public;

COMMENT ON EXTENSION unaccent IS 'text search dictionary that removes accents';

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';

SET default_tablespace = '';

SET default_table_access_method = heap;

CREATE TABLE public.auth_group (
    id integer NOT NULL,
    name character varying(150) NOT NULL
);

CREATE SEQUENCE public.auth_group_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.auth_group_id_seq OWNED BY public.auth_group.id;

CREATE TABLE public.auth_group_permissions (
    id integer NOT NULL,
    group_id integer NOT NULL,
    permission_id integer NOT NULL
);

CREATE SEQUENCE public.auth_group_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.auth_group_permissions_id_seq OWNED BY public.auth_group_permissions.id;

CREATE TABLE public.auth_permission (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    content_type_id integer NOT NULL,
    codename character varying(100) NOT NULL
);

CREATE SEQUENCE public.auth_permission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.auth_permission_id_seq OWNED BY public.auth_permission.id;

CREATE TABLE public.auth_user (
    id integer NOT NULL,
    password character varying(128) NOT NULL,
    last_login timestamp(6) with time zone,
    is_superuser boolean NOT NULL,
    username character varying(150) NOT NULL,
    first_name character varying(150) NOT NULL,
    last_name character varying(150) NOT NULL,
    email character varying(254) NOT NULL,
    is_staff boolean NOT NULL,
    is_active boolean NOT NULL,
    date_joined timestamp(6) with time zone NOT NULL
);

CREATE TABLE public.auth_user_groups (
    id integer NOT NULL,
    user_id integer NOT NULL,
    group_id integer NOT NULL
);

CREATE SEQUENCE public.auth_user_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.auth_user_groups_id_seq OWNED BY public.auth_user_groups.id;

CREATE SEQUENCE public.auth_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.auth_user_id_seq OWNED BY public.auth_user.id;

CREATE TABLE public.auth_user_user_permissions (
    id integer NOT NULL,
    user_id integer NOT NULL,
    permission_id integer NOT NULL
);

CREATE SEQUENCE public.auth_user_user_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.auth_user_user_permissions_id_seq OWNED BY public.auth_user_user_permissions.id;

CREATE TABLE public.django_admin_log (
    id integer NOT NULL,
    action_time timestamp(6) with time zone NOT NULL,
    user_id integer NOT NULL,
    content_type_id integer,
    object_id text,
    object_repr character varying(200) NOT NULL,
    action_flag smallint NOT NULL,
    change_message text NOT NULL
);

CREATE SEQUENCE public.django_admin_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.django_admin_log_id_seq OWNED BY public.django_admin_log.id;

CREATE TABLE public.django_content_type (
    id integer NOT NULL,
    app_label character varying(100) NOT NULL,
    model character varying(100) NOT NULL
);

CREATE SEQUENCE public.django_content_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.django_content_type_id_seq OWNED BY public.django_content_type.id;

CREATE TABLE public.django_session (
    session_key character varying(40) NOT NULL,
    session_data text NOT NULL,
    expire_date timestamp(6) with time zone NOT NULL
);

CREATE TABLE public.django_site (
    id integer NOT NULL,
    domain character varying(100) NOT NULL,
    name character varying(50) NOT NULL
);

CREATE SEQUENCE public.django_site_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.django_site_id_seq OWNED BY public.django_site.id;

CREATE TABLE public.plans_billinginfo (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    user_id integer NOT NULL,
    tax_number character varying(200) NOT NULL,
    name character varying(200) NOT NULL,
    street character varying(200) NOT NULL,
    zipcode character varying(200) NOT NULL,
    city character varying(200) NOT NULL,
    country character varying(2) NOT NULL,
    shipping_name character varying(200) NOT NULL,
    shipping_street character varying(200) NOT NULL,
    shipping_zipcode character varying(200) NOT NULL,
    shipping_city character varying(200) NOT NULL
);

CREATE SEQUENCE public.plans_billinginfo_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_billinginfo_id_seq OWNED BY public.plans_billinginfo.id;

CREATE TABLE public.plans_invoice (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    user_id integer NOT NULL,
    order_id bigint NOT NULL,
    credit_note_for_id bigint,
    number integer NOT NULL,
    full_number character varying(200) NOT NULL,
    type integer NOT NULL,
    issued date NOT NULL,
    issued_duplicate date,
    selling_date date,
    payment_date date NOT NULL,
    unit_price_net numeric(7,2) NOT NULL,
    quantity integer NOT NULL,
    total_net numeric(7,2) NOT NULL,
    total numeric(7,2) NOT NULL,
    tax_total numeric(7,2) NOT NULL,
    tax numeric(4,2),
    rebate numeric(4,2) NOT NULL,
    currency character varying(3) NOT NULL,
    item_description character varying(200) NOT NULL,
    buyer_name character varying(200) NOT NULL,
    buyer_street character varying(200) NOT NULL,
    buyer_zipcode character varying(200) NOT NULL,
    buyer_city character varying(200) NOT NULL,
    buyer_country character varying(2) NOT NULL,
    buyer_tax_number character varying(200) NOT NULL,
    shipping_name character varying(200) NOT NULL,
    shipping_street character varying(200) NOT NULL,
    shipping_zipcode character varying(200) NOT NULL,
    shipping_city character varying(200) NOT NULL,
    shipping_country character varying(2) NOT NULL,
    require_shipment boolean NOT NULL,
    issuer_name character varying(200) NOT NULL,
    issuer_street character varying(200) NOT NULL,
    issuer_zipcode character varying(200) NOT NULL,
    issuer_city character varying(200) NOT NULL,
    issuer_country character varying(2) NOT NULL,
    issuer_tax_number character varying(200) NOT NULL,
    cancellation_reason text NOT NULL
);

CREATE SEQUENCE public.plans_invoice_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_invoice_id_seq OWNED BY public.plans_invoice.id;

CREATE TABLE public.plans_order (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    user_id integer NOT NULL,
    flat_name character varying(200),
    plan_id bigint NOT NULL,
    pricing_id bigint,
    completed timestamp(6) with time zone,
    plan_extended_from date,
    plan_extended_until date,
    userplan_expire_before date,
    userplan_active_before boolean,
    userplan_plan_before_id bigint,
    amount numeric(7,2) NOT NULL,
    tax numeric(4,2),
    gross_amount numeric(7,2),
    currency character varying(3) NOT NULL,
    status integer NOT NULL
);

CREATE SEQUENCE public.plans_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_order_id_seq OWNED BY public.plans_order.id;

CREATE TABLE public.plans_plan (
    id bigint NOT NULL,
    "order" integer NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    name character varying(100) NOT NULL,
    slug character varying(100) NOT NULL,
    description text NOT NULL,
    "default" boolean,
    available boolean NOT NULL,
    visible boolean NOT NULL,
    customized_id integer,
    url character varying(200) NOT NULL
);

CREATE SEQUENCE public.plans_plan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_plan_id_seq OWNED BY public.plans_plan.id;

CREATE TABLE public.plans_planpricing (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    plan_id bigint NOT NULL,
    pricing_id bigint NOT NULL,
    price numeric(7,2) NOT NULL,
    "order" integer NOT NULL,
    has_automatic_renewal boolean NOT NULL,
    visible boolean NOT NULL
);

CREATE SEQUENCE public.plans_planpricing_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_planpricing_id_seq OWNED BY public.plans_planpricing.id;

CREATE TABLE public.plans_planquota (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    plan_id bigint NOT NULL,
    quota_id bigint NOT NULL,
    value bigint
);

CREATE SEQUENCE public.plans_planquota_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_planquota_id_seq OWNED BY public.plans_planquota.id;

CREATE TABLE public.plans_pricing (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    name character varying(100) NOT NULL,
    period integer,
    url character varying(200) NOT NULL
);

CREATE SEQUENCE public.plans_pricing_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_pricing_id_seq OWNED BY public.plans_pricing.id;

CREATE TABLE public.plans_quota (
    id bigint NOT NULL,
    "order" integer NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    codename character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    unit character varying(100) NOT NULL,
    description text NOT NULL,
    is_boolean boolean NOT NULL,
    url character varying(200) NOT NULL
);

CREATE SEQUENCE public.plans_quota_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_quota_id_seq OWNED BY public.plans_quota.id;

CREATE TABLE public.plans_recurringuserplan (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    user_plan_id bigint NOT NULL,
    token character varying(255),
    payment_provider character varying(255),
    pricing_id bigint,
    amount numeric(7,2),
    tax numeric(4,2),
    currency character varying(3),
    renewal_triggered_by integer NOT NULL,
    has_automatic_renewal boolean NOT NULL,
    token_verified boolean NOT NULL,
    card_expire_year integer,
    card_expire_month integer,
    card_masked_number character varying(255),
    last_renewal_attempt timestamp(6) with time zone
);

CREATE SEQUENCE public.plans_recurringuserplan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_recurringuserplan_id_seq OWNED BY public.plans_recurringuserplan.id;

CREATE TABLE public.plans_userplan (
    id bigint NOT NULL,
    created timestamp(6) with time zone,
    updated_at timestamp(6) with time zone,
    user_id integer NOT NULL,
    plan_id bigint NOT NULL,
    expire date,
    active boolean NOT NULL
);

CREATE SEQUENCE public.plans_userplan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.plans_userplan_id_seq OWNED BY public.plans_userplan.id;

ALTER TABLE ONLY public.auth_group ALTER COLUMN id SET DEFAULT nextval('public.auth_group_id_seq'::regclass);

ALTER TABLE ONLY public.auth_group_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_group_permissions_id_seq'::regclass);

ALTER TABLE ONLY public.auth_permission ALTER COLUMN id SET DEFAULT nextval('public.auth_permission_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user ALTER COLUMN id SET DEFAULT nextval('public.auth_user_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user_groups ALTER COLUMN id SET DEFAULT nextval('public.auth_user_groups_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user_user_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_user_user_permissions_id_seq'::regclass);

ALTER TABLE ONLY public.django_admin_log ALTER COLUMN id SET DEFAULT nextval('public.django_admin_log_id_seq'::regclass);

ALTER TABLE ONLY public.django_content_type ALTER COLUMN id SET DEFAULT nextval('public.django_content_type_id_seq'::regclass);

ALTER TABLE ONLY public.django_site ALTER COLUMN id SET DEFAULT nextval('public.django_site_id_seq'::regclass);

ALTER TABLE ONLY public.plans_billinginfo ALTER COLUMN id SET DEFAULT nextval('public.plans_billinginfo_id_seq'::regclass);

ALTER TABLE ONLY public.plans_invoice ALTER COLUMN id SET DEFAULT nextval('public.plans_invoice_id_seq'::regclass);

ALTER TABLE ONLY public.plans_order ALTER COLUMN id SET DEFAULT nextval('public.plans_order_id_seq'::regclass);

ALTER TABLE ONLY public.plans_plan ALTER COLUMN id SET DEFAULT nextval('public.plans_plan_id_seq'::regclass);

ALTER TABLE ONLY public.plans_planpricing ALTER COLUMN id SET DEFAULT nextval('public.plans_planpricing_id_seq'::regclass);

ALTER TABLE ONLY public.plans_planquota ALTER COLUMN id SET DEFAULT nextval('public.plans_planquota_id_seq'::regclass);

ALTER TABLE ONLY public.plans_pricing ALTER COLUMN id SET DEFAULT nextval('public.plans_pricing_id_seq'::regclass);

ALTER TABLE ONLY public.plans_quota ALTER COLUMN id SET DEFAULT nextval('public.plans_quota_id_seq'::regclass);

ALTER TABLE ONLY public.plans_recurringuserplan ALTER COLUMN id SET DEFAULT nextval('public.plans_recurringuserplan_id_seq'::regclass);

ALTER TABLE ONLY public.plans_userplan ALTER COLUMN id SET DEFAULT nextval('public.plans_userplan_id_seq'::regclass);

ALTER TABLE ONLY public.auth_group
    ADD CONSTRAINT auth_group_name_key UNIQUE (name);

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_group_id_permission_id_0cd325b0_uniq UNIQUE (group_id, permission_id);

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_group
    ADD CONSTRAINT auth_group_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permission_content_type_id_codename_01ab375a_uniq UNIQUE (content_type_id, codename);

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permission_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_user_id_group_id_94350c0c_uniq UNIQUE (user_id, group_id);

ALTER TABLE ONLY public.auth_user
    ADD CONSTRAINT auth_user_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_user_id_permission_id_14a6b632_uniq UNIQUE (user_id, permission_id);

ALTER TABLE ONLY public.auth_user
    ADD CONSTRAINT auth_user_username_key UNIQUE (username);

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.django_content_type
    ADD CONSTRAINT django_content_type_app_label_model_76bd3d3b_uniq UNIQUE (app_label, model);

ALTER TABLE ONLY public.django_content_type
    ADD CONSTRAINT django_content_type_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.django_session
    ADD CONSTRAINT django_session_pkey PRIMARY KEY (session_key);

ALTER TABLE ONLY public.django_site
    ADD CONSTRAINT django_site_domain_key UNIQUE (domain);

ALTER TABLE ONLY public.django_site
    ADD CONSTRAINT django_site_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_billinginfo
    ADD CONSTRAINT plans_billinginfo_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_billinginfo
    ADD CONSTRAINT plans_billinginfo_user_id_key UNIQUE (user_id);

ALTER TABLE ONLY public.plans_invoice
    ADD CONSTRAINT plans_invoice_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_order
    ADD CONSTRAINT plans_order_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_default_key UNIQUE ("default");

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_slug_key UNIQUE (slug);

ALTER TABLE ONLY public.plans_planpricing
    ADD CONSTRAINT plans_planpricing_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_planquota
    ADD CONSTRAINT plans_planquota_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_pricing
    ADD CONSTRAINT plans_pricing_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_quota
    ADD CONSTRAINT plans_quota_codename_key UNIQUE (codename);

ALTER TABLE ONLY public.plans_quota
    ADD CONSTRAINT plans_quota_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_recurringuserplan
    ADD CONSTRAINT plans_recurringuserplan_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_recurringuserplan
    ADD CONSTRAINT plans_recurringuserplan_user_plan_id_key UNIQUE (user_plan_id);

ALTER TABLE ONLY public.plans_userplan
    ADD CONSTRAINT plans_userplan_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.plans_userplan
    ADD CONSTRAINT plans_userplan_user_id_key UNIQUE (user_id);

CREATE INDEX auth_group_name_a6ea08ec_like ON public.auth_group USING btree (name);

CREATE INDEX auth_group_permissions_group_id_b120cbf9 ON public.auth_group_permissions USING btree (group_id);

CREATE INDEX auth_group_permissions_permission_id_84c5c92e ON public.auth_group_permissions USING btree (permission_id);

CREATE INDEX auth_permission_content_type_id_2f476e4b ON public.auth_permission USING btree (content_type_id);

CREATE INDEX auth_user_groups_group_id_97559544 ON public.auth_user_groups USING btree (group_id);

CREATE INDEX auth_user_groups_user_id_6a12ed8b ON public.auth_user_groups USING btree (user_id);

CREATE INDEX auth_user_user_permissions_permission_id_1fbb5f2c ON public.auth_user_user_permissions USING btree (permission_id);

CREATE INDEX auth_user_user_permissions_user_id_a95ead1b ON public.auth_user_user_permissions USING btree (user_id);

CREATE INDEX auth_user_username_6821ab7c_like ON public.auth_user USING btree (username);

CREATE INDEX django_admin_log_content_type_id_c4bce8eb ON public.django_admin_log USING btree (content_type_id);

CREATE INDEX django_admin_log_user_id_c564eba6 ON public.django_admin_log USING btree (user_id);

CREATE INDEX django_session_expire_date_a5c62663 ON public.django_session USING btree (expire_date);

CREATE INDEX django_session_session_key_c0390e0f_like ON public.django_session USING btree (session_key);

CREATE INDEX django_site_domain_a2e37b91_like ON public.django_site USING btree (domain);

CREATE INDEX plans_billinginfo_created_e5762fb7 ON public.plans_billinginfo USING btree (created);

CREATE INDEX plans_billinginfo_name_e69c18c3 ON public.plans_billinginfo USING btree (name);

CREATE INDEX plans_billinginfo_name_e69c18c3_like ON public.plans_billinginfo USING btree (name);

CREATE INDEX plans_billinginfo_tax_number_afb5dea3 ON public.plans_billinginfo USING btree (tax_number);

CREATE INDEX plans_billinginfo_tax_number_afb5dea3_like ON public.plans_billinginfo USING btree (tax_number);

CREATE INDEX plans_invoice_created_d7962606 ON public.plans_invoice USING btree (created);

CREATE INDEX plans_invoice_credit_note_for_id_1da49395 ON public.plans_invoice USING btree (credit_note_for_id);

CREATE INDEX plans_invoice_issued_74955383 ON public.plans_invoice USING btree (issued);

CREATE INDEX plans_invoice_issued_duplicate_3993f4e4 ON public.plans_invoice USING btree (issued_duplicate);

CREATE INDEX plans_invoice_number_029c6241 ON public.plans_invoice USING btree (number);

CREATE INDEX plans_invoice_order_id_85fdb39d ON public.plans_invoice USING btree (order_id);

CREATE INDEX plans_invoice_payment_date_165bea35 ON public.plans_invoice USING btree (payment_date);

CREATE INDEX plans_invoice_require_shipment_6591adce ON public.plans_invoice USING btree (require_shipment);

CREATE INDEX plans_invoice_selling_date_a8bf61a5 ON public.plans_invoice USING btree (selling_date);

CREATE INDEX plans_invoice_tax_bbc119a4 ON public.plans_invoice USING btree (tax);

CREATE INDEX plans_invoice_type_d48ee091 ON public.plans_invoice USING btree (type);

CREATE INDEX plans_invoice_user_id_2acf7921 ON public.plans_invoice USING btree (user_id);

CREATE INDEX plans_order_amount_b26e68f2 ON public.plans_order USING btree (amount);

CREATE INDEX plans_order_completed_6c33dd84 ON public.plans_order USING btree (completed);

CREATE INDEX plans_order_created_643392c9 ON public.plans_order USING btree (created);

CREATE INDEX plans_order_plan_id_a7d62a45 ON public.plans_order USING btree (plan_id);

CREATE INDEX plans_order_pricing_id_0dbc53e8 ON public.plans_order USING btree (pricing_id);

CREATE INDEX plans_order_tax_1ee29bf0 ON public.plans_order USING btree (tax);

CREATE INDEX plans_order_user_id_d59f4b51 ON public.plans_order USING btree (user_id);

CREATE INDEX plans_order_userplan_plan_before_id_7b2d56f3 ON public.plans_order USING btree (userplan_plan_before_id);

CREATE INDEX plans_plan_available_a258855c ON public.plans_plan USING btree (available);

CREATE INDEX plans_plan_created_07bdbc3f ON public.plans_plan USING btree (created);

CREATE INDEX plans_plan_customized_id_a5e0e78b ON public.plans_plan USING btree (customized_id);

CREATE INDEX plans_plan_order_579f69c5 ON public.plans_plan USING btree ("order");

CREATE INDEX plans_plan_slug_ac82072e_like ON public.plans_plan USING btree (slug);

CREATE INDEX plans_plan_visible_f04f078b ON public.plans_plan USING btree (visible);

CREATE INDEX plans_planpricing_created_e2beaf3d ON public.plans_planpricing USING btree (created);

CREATE INDEX plans_planpricing_plan_id_4072d329 ON public.plans_planpricing USING btree (plan_id);

CREATE INDEX plans_planpricing_price_3d4f8940 ON public.plans_planpricing USING btree (price);

CREATE INDEX plans_planpricing_pricing_id_2c2b0761 ON public.plans_planpricing USING btree (pricing_id);

CREATE INDEX plans_planquota_created_afe30275 ON public.plans_planquota USING btree (created);

CREATE INDEX plans_planquota_plan_id_9d7fe141 ON public.plans_planquota USING btree (plan_id);

CREATE INDEX plans_planquota_quota_id_72a65bec ON public.plans_planquota USING btree (quota_id);

CREATE INDEX plans_pricing_created_211aacc8 ON public.plans_pricing USING btree (created);

CREATE INDEX plans_pricing_period_db4f2428 ON public.plans_pricing USING btree (period);

CREATE INDEX plans_quota_codename_4db005b7_like ON public.plans_quota USING btree (codename);

CREATE INDEX plans_quota_created_8ae02a42 ON public.plans_quota USING btree (created);

CREATE INDEX plans_quota_order_dee24da3 ON public.plans_quota USING btree ("order");

CREATE INDEX plans_recurringuserplan_amount_bb726812 ON public.plans_recurringuserplan USING btree (amount);

CREATE INDEX plans_recurringuserplan_created_e1b360e5 ON public.plans_recurringuserplan USING btree (created);

CREATE INDEX plans_recurringuserplan_pricing_id_d27a589c ON public.plans_recurringuserplan USING btree (pricing_id);

CREATE INDEX plans_recurringuserplan_renewal_triggered_by_c4ca3377 ON public.plans_recurringuserplan USING btree (renewal_triggered_by);

CREATE INDEX plans_recurringuserplan_tax_fb303de5 ON public.plans_recurringuserplan USING btree (tax);

CREATE INDEX plans_userplan_active_d4023ffa ON public.plans_userplan USING btree (active);

CREATE INDEX plans_userplan_created_5193d3db ON public.plans_userplan USING btree (created);

CREATE INDEX plans_userplan_expire_f939a8c9 ON public.plans_userplan USING btree (expire);

CREATE INDEX plans_userplan_plan_id_0d1d0b4b ON public.plans_userplan USING btree (plan_id);

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissio_permission_id_84c5c92e_fk_auth_perm FOREIGN KEY (permission_id) REFERENCES public.auth_permission(id);

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_group_id_b120cbf9_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id);

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permission_content_type_id_2f476e4b_fk_django_co FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id);

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_group_id_97559544_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id);

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_user_id_6a12ed8b_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm FOREIGN KEY (permission_id) REFERENCES public.auth_permission(id);

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_content_type_id_c4bce8eb_fk_django_co FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id);

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_user_id_c564eba6_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.plans_billinginfo
    ADD CONSTRAINT plans_billinginfo_user_id_4e590872_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.plans_invoice
    ADD CONSTRAINT plans_invoice_credit_note_for_id_1da49395_fk_plans_invoice_id FOREIGN KEY (credit_note_for_id) REFERENCES public.plans_invoice(id);

ALTER TABLE ONLY public.plans_invoice
    ADD CONSTRAINT plans_invoice_order_id_85fdb39d_fk_plans_order_id FOREIGN KEY (order_id) REFERENCES public.plans_order(id);

ALTER TABLE ONLY public.plans_invoice
    ADD CONSTRAINT plans_invoice_user_id_2acf7921_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.plans_order
    ADD CONSTRAINT plans_order_plan_id_a7d62a45_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id);

ALTER TABLE ONLY public.plans_order
    ADD CONSTRAINT plans_order_pricing_id_0dbc53e8_fk_plans_pricing_id FOREIGN KEY (pricing_id) REFERENCES public.plans_pricing(id);

ALTER TABLE ONLY public.plans_order
    ADD CONSTRAINT plans_order_user_id_d59f4b51_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.plans_order
    ADD CONSTRAINT plans_order_userplan_plan_before_id_7b2d56f3_fk_plans_plan_id FOREIGN KEY (userplan_plan_before_id) REFERENCES public.plans_plan(id);

ALTER TABLE ONLY public.plans_plan
    ADD CONSTRAINT plans_plan_customized_id_a5e0e78b_fk_auth_user_id FOREIGN KEY (customized_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.plans_planpricing
    ADD CONSTRAINT plans_planpricing_plan_id_4072d329_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id);

ALTER TABLE ONLY public.plans_planpricing
    ADD CONSTRAINT plans_planpricing_pricing_id_2c2b0761_fk_plans_pricing_id FOREIGN KEY (pricing_id) REFERENCES public.plans_pricing(id);

ALTER TABLE ONLY public.plans_planquota
    ADD CONSTRAINT plans_planquota_plan_id_9d7fe141_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id);

ALTER TABLE ONLY public.plans_planquota
    ADD CONSTRAINT plans_planquota_quota_id_72a65bec_fk_plans_quota_id FOREIGN KEY (quota_id) REFERENCES public.plans_quota(id);

ALTER TABLE ONLY public.plans_recurringuserplan
    ADD CONSTRAINT plans_recurringuserp_user_plan_id_9128bc03_fk_plans_use FOREIGN KEY (user_plan_id) REFERENCES public.plans_userplan(id);

ALTER TABLE ONLY public.plans_recurringuserplan
    ADD CONSTRAINT plans_recurringuserplan_pricing_id_d27a589c_fk_plans_pricing_id FOREIGN KEY (pricing_id) REFERENCES public.plans_pricing(id);

ALTER TABLE ONLY public.plans_userplan
    ADD CONSTRAINT plans_userplan_plan_id_0d1d0b4b_fk_plans_plan_id FOREIGN KEY (plan_id) REFERENCES public.plans_plan(id);

ALTER TABLE ONLY public.plans_userplan
    ADD CONSTRAINT plans_userplan_user_id_80dd1e54_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

