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

CREATE TABLE public.todo_attachment (
    id integer NOT NULL,
    task_id integer NOT NULL,
    added_by_id integer NOT NULL,
    "timestamp" timestamp(6) with time zone NOT NULL,
    file character varying(255) NOT NULL
);

CREATE SEQUENCE public.todo_attachment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.todo_attachment_id_seq OWNED BY public.todo_attachment.id;

CREATE TABLE public.todo_comment (
    id integer NOT NULL,
    author_id integer,
    task_id integer NOT NULL,
    date timestamp(6) with time zone NOT NULL,
    email_from character varying(320),
    email_message_id character varying(255),
    body text NOT NULL
);

CREATE SEQUENCE public.todo_comment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.todo_comment_id_seq OWNED BY public.todo_comment.id;

CREATE TABLE public.todo_task (
    id integer NOT NULL,
    title character varying(140) NOT NULL,
    task_list_id integer,
    created_date date,
    due_date date,
    completed boolean NOT NULL,
    completed_date date,
    created_by_id integer,
    note text,
    priority integer
);

CREATE TABLE public.todo_task_assigned_to (
    id integer NOT NULL,
    task_id integer NOT NULL,
    user_id integer NOT NULL
);

CREATE SEQUENCE public.todo_task_assigned_to_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.todo_task_assigned_to_id_seq OWNED BY public.todo_task_assigned_to.id;

CREATE SEQUENCE public.todo_task_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.todo_task_id_seq OWNED BY public.todo_task.id;

CREATE TABLE public.todo_tasklist (
    id integer NOT NULL,
    name character varying(60) NOT NULL,
    slug character varying(50) NOT NULL,
    group_id integer NOT NULL
);

CREATE SEQUENCE public.todo_tasklist_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.todo_tasklist_id_seq OWNED BY public.todo_tasklist.id;

ALTER TABLE ONLY public.auth_group ALTER COLUMN id SET DEFAULT nextval('public.auth_group_id_seq'::regclass);

ALTER TABLE ONLY public.auth_group_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_group_permissions_id_seq'::regclass);

ALTER TABLE ONLY public.auth_permission ALTER COLUMN id SET DEFAULT nextval('public.auth_permission_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user ALTER COLUMN id SET DEFAULT nextval('public.auth_user_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user_groups ALTER COLUMN id SET DEFAULT nextval('public.auth_user_groups_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user_user_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_user_user_permissions_id_seq'::regclass);

ALTER TABLE ONLY public.django_admin_log ALTER COLUMN id SET DEFAULT nextval('public.django_admin_log_id_seq'::regclass);

ALTER TABLE ONLY public.django_content_type ALTER COLUMN id SET DEFAULT nextval('public.django_content_type_id_seq'::regclass);

ALTER TABLE ONLY public.django_site ALTER COLUMN id SET DEFAULT nextval('public.django_site_id_seq'::regclass);

ALTER TABLE ONLY public.todo_attachment ALTER COLUMN id SET DEFAULT nextval('public.todo_attachment_id_seq'::regclass);

ALTER TABLE ONLY public.todo_comment ALTER COLUMN id SET DEFAULT nextval('public.todo_comment_id_seq'::regclass);

ALTER TABLE ONLY public.todo_task ALTER COLUMN id SET DEFAULT nextval('public.todo_task_id_seq'::regclass);

ALTER TABLE ONLY public.todo_task_assigned_to ALTER COLUMN id SET DEFAULT nextval('public.todo_task_assigned_to_id_seq'::regclass);

ALTER TABLE ONLY public.todo_tasklist ALTER COLUMN id SET DEFAULT nextval('public.todo_tasklist_id_seq'::regclass);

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

ALTER TABLE ONLY public.todo_attachment
    ADD CONSTRAINT todo_attachment_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.todo_comment
    ADD CONSTRAINT todo_comment_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.todo_comment
    ADD CONSTRAINT todo_comment_task_id_email_message_id_e3285750_uniq UNIQUE (task_id, email_message_id);

ALTER TABLE ONLY public.todo_task_assigned_to
    ADD CONSTRAINT todo_task_assigned_to_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.todo_task_assigned_to
    ADD CONSTRAINT todo_task_assigned_to_task_id_user_id_0a3ae658_uniq UNIQUE (task_id, user_id);

ALTER TABLE ONLY public.todo_task
    ADD CONSTRAINT todo_task_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.todo_tasklist
    ADD CONSTRAINT todo_tasklist_group_id_slug_a69c70d4_uniq UNIQUE (group_id, slug);

ALTER TABLE ONLY public.todo_tasklist
    ADD CONSTRAINT todo_tasklist_pkey PRIMARY KEY (id);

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

CREATE INDEX todo_attachment_added_by_id_c0eddca8 ON public.todo_attachment USING btree (added_by_id);

CREATE INDEX todo_attachment_task_id_723db8a9 ON public.todo_attachment USING btree (task_id);

CREATE INDEX todo_comment_author_id_bb272a3e ON public.todo_comment USING btree (author_id);

CREATE INDEX todo_comment_task_id_d1cd6029 ON public.todo_comment USING btree (task_id);

CREATE INDEX todo_task_assigned_to_task_id_781d84aa ON public.todo_task_assigned_to USING btree (task_id);

CREATE INDEX todo_task_assigned_to_user_id_5b264195 ON public.todo_task_assigned_to USING btree (user_id);

CREATE INDEX todo_task_created_by_id_675890c0 ON public.todo_task USING btree (created_by_id);

CREATE INDEX todo_task_task_list_id_2c4320a7 ON public.todo_task USING btree (task_list_id);

CREATE INDEX todo_tasklist_group_id_cbdd94b9 ON public.todo_tasklist USING btree (group_id);

CREATE INDEX todo_tasklist_slug_27c23193 ON public.todo_tasklist USING btree (slug);

CREATE INDEX todo_tasklist_slug_27c23193_like ON public.todo_tasklist USING btree (slug);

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

ALTER TABLE ONLY public.todo_attachment
    ADD CONSTRAINT todo_attachment_added_by_id_c0eddca8_fk_auth_user_id FOREIGN KEY (added_by_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.todo_attachment
    ADD CONSTRAINT todo_attachment_task_id_723db8a9_fk_todo_task_id FOREIGN KEY (task_id) REFERENCES public.todo_task(id);

ALTER TABLE ONLY public.todo_comment
    ADD CONSTRAINT todo_comment_author_id_bb272a3e_fk_auth_user_id FOREIGN KEY (author_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.todo_comment
    ADD CONSTRAINT todo_comment_task_id_d1cd6029_fk_todo_task_id FOREIGN KEY (task_id) REFERENCES public.todo_task(id);

ALTER TABLE ONLY public.todo_task_assigned_to
    ADD CONSTRAINT todo_task_assigned_to_task_id_781d84aa_fk_todo_task_id FOREIGN KEY (task_id) REFERENCES public.todo_task(id);

ALTER TABLE ONLY public.todo_task_assigned_to
    ADD CONSTRAINT todo_task_assigned_to_user_id_5b264195_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.todo_task
    ADD CONSTRAINT todo_task_created_by_id_675890c0_fk_auth_user_id FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.todo_task
    ADD CONSTRAINT todo_task_task_list_id_2c4320a7_fk_todo_tasklist_id FOREIGN KEY (task_list_id) REFERENCES public.todo_tasklist(id);

ALTER TABLE ONLY public.todo_tasklist
    ADD CONSTRAINT todo_tasklist_group_id_cbdd94b9_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id);

