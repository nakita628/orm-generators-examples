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

CREATE TABLE public.cms_aliaspluginmodel (
    cmsplugin_ptr_id integer NOT NULL,
    plugin_id integer,
    alias_placeholder_id integer
);

CREATE TABLE public.cms_cmsplugin (
    id integer NOT NULL,
    placeholder_id integer,
    parent_id integer,
    "position" smallint NOT NULL,
    language character varying(15) NOT NULL,
    plugin_type character varying(50) NOT NULL,
    creation_date timestamp(6) with time zone NOT NULL,
    changed_date timestamp(6) with time zone NOT NULL
);

CREATE SEQUENCE public.cms_cmsplugin_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_cmsplugin_id_seq OWNED BY public.cms_cmsplugin.id;

CREATE TABLE public.cms_globalpagepermission (
    id integer NOT NULL,
    user_id integer,
    group_id integer,
    can_change boolean NOT NULL,
    can_add boolean NOT NULL,
    can_delete boolean NOT NULL,
    can_publish boolean NOT NULL,
    can_change_advanced_settings boolean NOT NULL,
    can_change_permissions boolean NOT NULL,
    can_move_page boolean NOT NULL,
    can_view boolean NOT NULL,
    can_recover_page boolean NOT NULL
);

CREATE SEQUENCE public.cms_globalpagepermission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_globalpagepermission_id_seq OWNED BY public.cms_globalpagepermission.id;

CREATE TABLE public.cms_globalpagepermission_sites (
    id integer NOT NULL,
    globalpagepermission_id integer NOT NULL,
    site_id integer NOT NULL
);

CREATE SEQUENCE public.cms_globalpagepermission_sites_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_globalpagepermission_sites_id_seq OWNED BY public.cms_globalpagepermission_sites.id;

CREATE TABLE public.cms_page (
    id integer NOT NULL,
    path character varying(255) NOT NULL,
    depth integer NOT NULL,
    numchild integer NOT NULL,
    parent_id integer,
    site_id integer NOT NULL,
    created_by character varying(255) NOT NULL,
    changed_by character varying(255) NOT NULL,
    creation_date timestamp(6) with time zone NOT NULL,
    changed_date timestamp(6) with time zone NOT NULL,
    reverse_id character varying(40),
    navigation_extenders character varying(80),
    login_required boolean NOT NULL,
    is_home boolean NOT NULL,
    application_urls character varying(200),
    application_namespace character varying(200),
    is_page_type boolean NOT NULL
);

CREATE SEQUENCE public.cms_page_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_page_id_seq OWNED BY public.cms_page.id;

CREATE TABLE public.cms_pagecontent (
    id integer NOT NULL,
    language character varying(15) NOT NULL,
    title character varying(255) NOT NULL,
    page_title character varying(255),
    menu_title character varying(255),
    meta_description text,
    redirect character varying(2048),
    slug character varying(255) NOT NULL,
    overwrite_url character varying(255),
    page_id integer NOT NULL,
    creation_date timestamp(6) with time zone NOT NULL,
    created_by character varying(255) NOT NULL,
    changed_by character varying(255) NOT NULL,
    changed_date timestamp(6) with time zone NOT NULL,
    in_navigation boolean NOT NULL,
    soft_root boolean NOT NULL,
    template character varying(100) NOT NULL,
    limit_visibility_in_menu smallint,
    xframe_options integer NOT NULL
);

CREATE SEQUENCE public.cms_pagecontent_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_pagecontent_id_seq OWNED BY public.cms_pagecontent.id;

CREATE TABLE public.cms_pagepermission (
    id integer NOT NULL,
    user_id integer,
    group_id integer,
    can_change boolean NOT NULL,
    can_add boolean NOT NULL,
    can_delete boolean NOT NULL,
    can_publish boolean NOT NULL,
    can_change_advanced_settings boolean NOT NULL,
    can_change_permissions boolean NOT NULL,
    can_move_page boolean NOT NULL,
    can_view boolean NOT NULL,
    grant_on integer NOT NULL,
    page_id integer
);

CREATE SEQUENCE public.cms_pagepermission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_pagepermission_id_seq OWNED BY public.cms_pagepermission.id;

CREATE TABLE public.cms_pageurl (
    id integer NOT NULL,
    slug character varying(255) NOT NULL,
    path character varying(255),
    language character varying(15) NOT NULL,
    page_id integer NOT NULL,
    site_id integer NOT NULL,
    managed boolean NOT NULL
);

CREATE SEQUENCE public.cms_pageurl_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_pageurl_id_seq OWNED BY public.cms_pageurl.id;

CREATE TABLE public.cms_pageuser (
    user_ptr_id integer NOT NULL,
    created_by_id integer
);

CREATE TABLE public.cms_pageusergroup (
    group_ptr_id integer NOT NULL,
    created_by_id integer
);

CREATE TABLE public.cms_placeholder (
    id integer NOT NULL,
    slot character varying(255) NOT NULL,
    default_width smallint,
    content_type_id integer,
    object_id integer
);

CREATE SEQUENCE public.cms_placeholder_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_placeholder_id_seq OWNED BY public.cms_placeholder.id;

CREATE TABLE public.cms_placeholderreference (
    cmsplugin_ptr_id integer NOT NULL,
    name character varying(255) NOT NULL
);

CREATE TABLE public.cms_urlconfrevision (
    id integer NOT NULL,
    revision character varying(255) NOT NULL
);

CREATE SEQUENCE public.cms_urlconfrevision_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_urlconfrevision_id_seq OWNED BY public.cms_urlconfrevision.id;

CREATE TABLE public.cms_usersettings (
    id integer NOT NULL,
    user_id integer NOT NULL,
    language character varying(10) NOT NULL,
    clipboard_id integer
);

CREATE SEQUENCE public.cms_usersettings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.cms_usersettings_id_seq OWNED BY public.cms_usersettings.id;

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

CREATE TABLE public.djangocms_stories_authorentriesplugin (
    cmsplugin_ptr_id integer NOT NULL,
    app_config_id bigint,
    current_site boolean NOT NULL,
    template_folder character varying(200) NOT NULL,
    latest_posts integer NOT NULL
);

CREATE TABLE public.djangocms_stories_authorentriesplugin_authors (
    id bigint NOT NULL,
    authorentriesplugin_id integer NOT NULL,
    user_id integer NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_authorentriesplugin_authors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_authorentriesplugin_authors_id_seq OWNED BY public.djangocms_stories_authorentriesplugin_authors.id;

CREATE TABLE public.djangocms_stories_featuredpostsplugin (
    cmsplugin_ptr_id integer NOT NULL,
    app_config_id bigint,
    current_site boolean NOT NULL,
    template_folder character varying(200) NOT NULL
);

CREATE TABLE public.djangocms_stories_featuredpostsplugin_posts (
    id bigint NOT NULL,
    sort_value integer NOT NULL,
    featuredpostsplugin_id integer NOT NULL,
    post_id bigint NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_featuredpostsplugin_posts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_featuredpostsplugin_posts_id_seq OWNED BY public.djangocms_stories_featuredpostsplugin_posts.id;

CREATE TABLE public.djangocms_stories_genericblogplugin (
    cmsplugin_ptr_id integer NOT NULL,
    app_config_id bigint,
    current_site boolean NOT NULL,
    template_folder character varying(200) NOT NULL
);

CREATE TABLE public.djangocms_stories_latestpostsplugin (
    cmsplugin_ptr_id integer NOT NULL,
    app_config_id bigint,
    current_site boolean NOT NULL,
    template_folder character varying(200) NOT NULL,
    latest_posts integer NOT NULL,
    featured_first boolean NOT NULL
);

CREATE TABLE public.djangocms_stories_latestpostsplugin_categories (
    id bigint NOT NULL,
    latestpostsplugin_id integer NOT NULL,
    postcategory_id bigint NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_latestpostsplugin_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_latestpostsplugin_categories_id_seq OWNED BY public.djangocms_stories_latestpostsplugin_categories.id;

CREATE TABLE public.djangocms_stories_post (
    id bigint NOT NULL,
    author_id integer,
    date_created timestamp(6) with time zone NOT NULL,
    date_modified timestamp(6) with time zone NOT NULL,
    date_published timestamp(6) with time zone,
    date_published_end timestamp(6) with time zone,
    date_featured timestamp(6) with time zone,
    include_in_rss boolean NOT NULL,
    main_image_id integer,
    main_image_thumbnail_id integer,
    main_image_full_id integer,
    enable_comments boolean NOT NULL,
    app_config_id bigint
);

CREATE TABLE public.djangocms_stories_post_categories (
    id bigint NOT NULL,
    post_id bigint NOT NULL,
    postcategory_id bigint NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_post_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_post_categories_id_seq OWNED BY public.djangocms_stories_post_categories.id;

CREATE SEQUENCE public.djangocms_stories_post_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_post_id_seq OWNED BY public.djangocms_stories_post.id;

CREATE TABLE public.djangocms_stories_post_related (
    id bigint NOT NULL,
    sort_value integer NOT NULL,
    from_post_id bigint NOT NULL,
    to_post_id bigint NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_post_related_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_post_related_id_seq OWNED BY public.djangocms_stories_post_related.id;

CREATE TABLE public.djangocms_stories_post_sites (
    id bigint NOT NULL,
    post_id bigint NOT NULL,
    site_id integer NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_post_sites_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_post_sites_id_seq OWNED BY public.djangocms_stories_post_sites.id;

CREATE TABLE public.djangocms_stories_postcategory (
    id bigint NOT NULL,
    parent_id bigint,
    date_created timestamp(6) with time zone NOT NULL,
    date_modified timestamp(6) with time zone NOT NULL,
    app_config_id bigint,
    priority integer,
    main_image_id integer,
    main_image_thumbnail_id integer,
    main_image_full_id integer
);

CREATE SEQUENCE public.djangocms_stories_postcategory_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_postcategory_id_seq OWNED BY public.djangocms_stories_postcategory.id;

CREATE TABLE public.djangocms_stories_postcategory_translation (
    id bigint NOT NULL,
    language_code character varying(15) NOT NULL,
    name character varying(752) NOT NULL,
    slug character varying(752) NOT NULL,
    meta_description text NOT NULL,
    abstract text NOT NULL,
    master_id bigint
);

CREATE SEQUENCE public.djangocms_stories_postcategory_translation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_postcategory_translation_id_seq OWNED BY public.djangocms_stories_postcategory_translation.id;

CREATE TABLE public.djangocms_stories_postcontent (
    id bigint NOT NULL,
    post_id bigint NOT NULL,
    language character varying(15) NOT NULL,
    title character varying(752) NOT NULL,
    slug character varying(752) NOT NULL,
    subtitle character varying(767) NOT NULL,
    abstract text NOT NULL,
    meta_description text NOT NULL,
    meta_keywords text NOT NULL,
    meta_title character varying(2000) NOT NULL,
    post_text text NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_postcontent_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_postcontent_id_seq OWNED BY public.djangocms_stories_postcontent.id;

CREATE TABLE public.djangocms_stories_storiesconfig (
    id bigint NOT NULL,
    type character varying(100) NOT NULL,
    namespace character varying(100) NOT NULL,
    default_image_full_id integer,
    default_image_thumbnail_id integer,
    url_patterns character varying(12) NOT NULL,
    use_placeholder boolean NOT NULL,
    use_abstract boolean NOT NULL,
    use_related smallint NOT NULL,
    set_author boolean NOT NULL,
    paginate_by smallint,
    template_prefix character varying(200) NOT NULL,
    menu_structure character varying(200) NOT NULL,
    menu_empty_categories boolean NOT NULL,
    sitemap_changefreq character varying(12) NOT NULL,
    sitemap_priority numeric(5,3) NOT NULL,
    object_type character varying(200) NOT NULL,
    og_type character varying(200) NOT NULL,
    og_app_id character varying(200) NOT NULL,
    og_profile_id character varying(200) NOT NULL,
    og_publisher character varying(200) NOT NULL,
    og_author_url character varying(200) NOT NULL,
    og_author character varying(200) NOT NULL,
    twitter_type character varying(200) NOT NULL,
    twitter_site character varying(200) NOT NULL,
    twitter_author character varying(200) NOT NULL,
    gplus_type character varying(200) NOT NULL,
    gplus_author character varying(200) NOT NULL,
    send_knock_create boolean NOT NULL,
    send_knock_update boolean NOT NULL
);

CREATE SEQUENCE public.djangocms_stories_storiesconfig_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_storiesconfig_id_seq OWNED BY public.djangocms_stories_storiesconfig.id;

CREATE TABLE public.djangocms_stories_storiesconfig_translation (
    id bigint NOT NULL,
    language_code character varying(15) NOT NULL,
    app_title character varying(200) NOT NULL,
    object_name character varying(200) NOT NULL,
    master_id bigint
);

CREATE SEQUENCE public.djangocms_stories_storiesconfig_translation_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.djangocms_stories_storiesconfig_translation_id_seq OWNED BY public.djangocms_stories_storiesconfig_translation.id;

CREATE TABLE public.djangocms_text_text (
    cmsplugin_ptr_id integer NOT NULL,
    body text NOT NULL,
    "json" jsonb,
    rte character varying(16) NOT NULL
);

CREATE TABLE public.easy_thumbnails_source (
    id integer NOT NULL,
    storage_hash character varying(40) NOT NULL,
    name character varying(255) NOT NULL,
    modified timestamp(6) with time zone NOT NULL
);

CREATE SEQUENCE public.easy_thumbnails_source_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.easy_thumbnails_source_id_seq OWNED BY public.easy_thumbnails_source.id;

CREATE TABLE public.easy_thumbnails_thumbnail (
    id integer NOT NULL,
    storage_hash character varying(40) NOT NULL,
    name character varying(255) NOT NULL,
    modified timestamp(6) with time zone NOT NULL,
    source_id integer NOT NULL
);

CREATE SEQUENCE public.easy_thumbnails_thumbnail_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.easy_thumbnails_thumbnail_id_seq OWNED BY public.easy_thumbnails_thumbnail.id;

CREATE TABLE public.easy_thumbnails_thumbnaildimensions (
    id integer NOT NULL,
    thumbnail_id integer NOT NULL,
    width integer,
    height integer
);

CREATE SEQUENCE public.easy_thumbnails_thumbnaildimensions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.easy_thumbnails_thumbnaildimensions_id_seq OWNED BY public.easy_thumbnails_thumbnaildimensions.id;

CREATE TABLE public.filer_clipboard (
    id integer NOT NULL,
    user_id integer NOT NULL
);

CREATE SEQUENCE public.filer_clipboard_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.filer_clipboard_id_seq OWNED BY public.filer_clipboard.id;

CREATE TABLE public.filer_clipboarditem (
    id integer NOT NULL,
    file_id integer NOT NULL,
    clipboard_id integer NOT NULL
);

CREATE SEQUENCE public.filer_clipboarditem_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.filer_clipboarditem_id_seq OWNED BY public.filer_clipboarditem.id;

CREATE TABLE public.filer_file (
    id integer NOT NULL,
    polymorphic_ctype_id integer,
    folder_id integer,
    file character varying(255),
    _file_size bigint,
    sha1 character varying(40) NOT NULL,
    has_all_mandatory_data boolean NOT NULL,
    original_filename character varying(255),
    name character varying(255) NOT NULL,
    description text,
    owner_id integer,
    uploaded_at timestamp(6) with time zone NOT NULL,
    modified_at timestamp(6) with time zone NOT NULL,
    is_public boolean NOT NULL,
    mime_type character varying(255) NOT NULL
);

CREATE SEQUENCE public.filer_file_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.filer_file_id_seq OWNED BY public.filer_file.id;

CREATE TABLE public.filer_folder (
    id integer NOT NULL,
    parent_id integer,
    name character varying(255) NOT NULL,
    owner_id integer,
    uploaded_at timestamp(6) with time zone NOT NULL,
    created_at timestamp(6) with time zone NOT NULL,
    modified_at timestamp(6) with time zone NOT NULL
);

CREATE SEQUENCE public.filer_folder_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.filer_folder_id_seq OWNED BY public.filer_folder.id;

CREATE TABLE public.filer_folderpermission (
    id integer NOT NULL,
    folder_id integer,
    type smallint NOT NULL,
    user_id integer,
    group_id integer,
    everybody boolean NOT NULL,
    can_read smallint,
    can_edit smallint,
    can_add_children smallint
);

CREATE SEQUENCE public.filer_folderpermission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.filer_folderpermission_id_seq OWNED BY public.filer_folderpermission.id;

CREATE TABLE public.filer_image (
    file_ptr_id integer NOT NULL,
    _height double precision,
    _width double precision,
    _transparent boolean NOT NULL,
    default_alt_text character varying(255),
    default_caption character varying(255),
    subject_location character varying(64) NOT NULL,
    date_taken timestamp(6) with time zone,
    author character varying(255),
    must_always_publish_author_credit boolean NOT NULL,
    must_always_publish_copyright boolean NOT NULL
);

CREATE TABLE public.filer_thumbnailoption (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    width integer NOT NULL,
    height integer NOT NULL,
    crop boolean NOT NULL,
    upscale boolean NOT NULL
);

CREATE SEQUENCE public.filer_thumbnailoption_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.filer_thumbnailoption_id_seq OWNED BY public.filer_thumbnailoption.id;

CREATE TABLE public.menus_cachekey (
    id integer NOT NULL,
    language character varying(255) NOT NULL,
    site integer NOT NULL,
    key character varying(255) NOT NULL
);

CREATE SEQUENCE public.menus_cachekey_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.menus_cachekey_id_seq OWNED BY public.menus_cachekey.id;

CREATE TABLE public.taggit_tag (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    slug character varying(100) NOT NULL
);

CREATE SEQUENCE public.taggit_tag_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.taggit_tag_id_seq OWNED BY public.taggit_tag.id;

CREATE TABLE public.taggit_taggeditem (
    id integer NOT NULL,
    tag_id integer NOT NULL,
    content_type_id integer NOT NULL,
    object_id integer NOT NULL
);

CREATE SEQUENCE public.taggit_taggeditem_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.taggit_taggeditem_id_seq OWNED BY public.taggit_taggeditem.id;

ALTER TABLE ONLY public.auth_group ALTER COLUMN id SET DEFAULT nextval('public.auth_group_id_seq'::regclass);

ALTER TABLE ONLY public.auth_group_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_group_permissions_id_seq'::regclass);

ALTER TABLE ONLY public.auth_permission ALTER COLUMN id SET DEFAULT nextval('public.auth_permission_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user ALTER COLUMN id SET DEFAULT nextval('public.auth_user_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user_groups ALTER COLUMN id SET DEFAULT nextval('public.auth_user_groups_id_seq'::regclass);

ALTER TABLE ONLY public.auth_user_user_permissions ALTER COLUMN id SET DEFAULT nextval('public.auth_user_user_permissions_id_seq'::regclass);

ALTER TABLE ONLY public.cms_cmsplugin ALTER COLUMN id SET DEFAULT nextval('public.cms_cmsplugin_id_seq'::regclass);

ALTER TABLE ONLY public.cms_globalpagepermission ALTER COLUMN id SET DEFAULT nextval('public.cms_globalpagepermission_id_seq'::regclass);

ALTER TABLE ONLY public.cms_globalpagepermission_sites ALTER COLUMN id SET DEFAULT nextval('public.cms_globalpagepermission_sites_id_seq'::regclass);

ALTER TABLE ONLY public.cms_page ALTER COLUMN id SET DEFAULT nextval('public.cms_page_id_seq'::regclass);

ALTER TABLE ONLY public.cms_pagecontent ALTER COLUMN id SET DEFAULT nextval('public.cms_pagecontent_id_seq'::regclass);

ALTER TABLE ONLY public.cms_pagepermission ALTER COLUMN id SET DEFAULT nextval('public.cms_pagepermission_id_seq'::regclass);

ALTER TABLE ONLY public.cms_pageurl ALTER COLUMN id SET DEFAULT nextval('public.cms_pageurl_id_seq'::regclass);

ALTER TABLE ONLY public.cms_placeholder ALTER COLUMN id SET DEFAULT nextval('public.cms_placeholder_id_seq'::regclass);

ALTER TABLE ONLY public.cms_urlconfrevision ALTER COLUMN id SET DEFAULT nextval('public.cms_urlconfrevision_id_seq'::regclass);

ALTER TABLE ONLY public.cms_usersettings ALTER COLUMN id SET DEFAULT nextval('public.cms_usersettings_id_seq'::regclass);

ALTER TABLE ONLY public.django_admin_log ALTER COLUMN id SET DEFAULT nextval('public.django_admin_log_id_seq'::regclass);

ALTER TABLE ONLY public.django_content_type ALTER COLUMN id SET DEFAULT nextval('public.django_content_type_id_seq'::regclass);

ALTER TABLE ONLY public.django_site ALTER COLUMN id SET DEFAULT nextval('public.django_site_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin_authors ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_authorentriesplugin_authors_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin_posts ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_featuredpostsplugin_posts_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin_categories ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_latestpostsplugin_categories_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_post ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_post_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_post_categories ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_post_categories_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_post_related ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_post_related_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_post_sites ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_post_sites_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_postcategory ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_postcategory_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_postcategory_translation ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_postcategory_translation_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_postcontent ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_postcontent_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_storiesconfig_id_seq'::regclass);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig_translation ALTER COLUMN id SET DEFAULT nextval('public.djangocms_stories_storiesconfig_translation_id_seq'::regclass);

ALTER TABLE ONLY public.easy_thumbnails_source ALTER COLUMN id SET DEFAULT nextval('public.easy_thumbnails_source_id_seq'::regclass);

ALTER TABLE ONLY public.easy_thumbnails_thumbnail ALTER COLUMN id SET DEFAULT nextval('public.easy_thumbnails_thumbnail_id_seq'::regclass);

ALTER TABLE ONLY public.easy_thumbnails_thumbnaildimensions ALTER COLUMN id SET DEFAULT nextval('public.easy_thumbnails_thumbnaildimensions_id_seq'::regclass);

ALTER TABLE ONLY public.filer_clipboard ALTER COLUMN id SET DEFAULT nextval('public.filer_clipboard_id_seq'::regclass);

ALTER TABLE ONLY public.filer_clipboarditem ALTER COLUMN id SET DEFAULT nextval('public.filer_clipboarditem_id_seq'::regclass);

ALTER TABLE ONLY public.filer_file ALTER COLUMN id SET DEFAULT nextval('public.filer_file_id_seq'::regclass);

ALTER TABLE ONLY public.filer_folder ALTER COLUMN id SET DEFAULT nextval('public.filer_folder_id_seq'::regclass);

ALTER TABLE ONLY public.filer_folderpermission ALTER COLUMN id SET DEFAULT nextval('public.filer_folderpermission_id_seq'::regclass);

ALTER TABLE ONLY public.filer_thumbnailoption ALTER COLUMN id SET DEFAULT nextval('public.filer_thumbnailoption_id_seq'::regclass);

ALTER TABLE ONLY public.menus_cachekey ALTER COLUMN id SET DEFAULT nextval('public.menus_cachekey_id_seq'::regclass);

ALTER TABLE ONLY public.taggit_tag ALTER COLUMN id SET DEFAULT nextval('public.taggit_tag_id_seq'::regclass);

ALTER TABLE ONLY public.taggit_taggeditem ALTER COLUMN id SET DEFAULT nextval('public.taggit_taggeditem_id_seq'::regclass);

ALTER TABLE ONLY public.auth_group_permissions
    ADD CONSTRAINT auth_group_permissions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_group
    ADD CONSTRAINT auth_group_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_permission
    ADD CONSTRAINT auth_permission_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user_groups
    ADD CONSTRAINT auth_user_groups_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user
    ADD CONSTRAINT auth_user_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.auth_user_user_permissions
    ADD CONSTRAINT auth_user_user_permissions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_aliaspluginmodel
    ADD CONSTRAINT cms_aliaspluginmodel_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.cms_cmsplugin
    ADD CONSTRAINT cms_cmsplugin_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_globalpagepermission
    ADD CONSTRAINT cms_globalpagepermission_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_globalpagepermission_sites
    ADD CONSTRAINT cms_globalpagepermission_sites_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_page
    ADD CONSTRAINT cms_page_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_pagecontent
    ADD CONSTRAINT cms_pagecontent_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_pagepermission
    ADD CONSTRAINT cms_pagepermission_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_pageurl
    ADD CONSTRAINT cms_pageurl_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_pageuser
    ADD CONSTRAINT cms_pageuser_pkey PRIMARY KEY (user_ptr_id);

ALTER TABLE ONLY public.cms_pageusergroup
    ADD CONSTRAINT cms_pageusergroup_pkey PRIMARY KEY (group_ptr_id);

ALTER TABLE ONLY public.cms_placeholder
    ADD CONSTRAINT cms_placeholder_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_placeholderreference
    ADD CONSTRAINT cms_placeholderreference_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.cms_urlconfrevision
    ADD CONSTRAINT cms_urlconfrevision_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.cms_usersettings
    ADD CONSTRAINT cms_usersettings_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.django_content_type
    ADD CONSTRAINT django_content_type_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.django_session
    ADD CONSTRAINT django_session_pkey PRIMARY KEY (session_key);

ALTER TABLE ONLY public.django_site
    ADD CONSTRAINT django_site_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin_authors
    ADD CONSTRAINT djangocms_stories_authorentriesplugin_authors_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin
    ADD CONSTRAINT djangocms_stories_authorentriesplugin_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin
    ADD CONSTRAINT djangocms_stories_featuredpostsplugin_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin_posts
    ADD CONSTRAINT djangocms_stories_featuredpostsplugin_posts_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_genericblogplugin
    ADD CONSTRAINT djangocms_stories_genericblogplugin_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin_categories
    ADD CONSTRAINT djangocms_stories_latestpostsplugin_categories_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin
    ADD CONSTRAINT djangocms_stories_latestpostsplugin_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_post_categories
    ADD CONSTRAINT djangocms_stories_post_categories_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_post
    ADD CONSTRAINT djangocms_stories_post_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_post_related
    ADD CONSTRAINT djangocms_stories_post_related_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_post_sites
    ADD CONSTRAINT djangocms_stories_post_sites_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_postcategory
    ADD CONSTRAINT djangocms_stories_postcategory_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_postcategory_translation
    ADD CONSTRAINT djangocms_stories_postcategory_translation_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_postcontent
    ADD CONSTRAINT djangocms_stories_postcontent_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig
    ADD CONSTRAINT djangocms_stories_storiesconfig_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig_translation
    ADD CONSTRAINT djangocms_stories_storiesconfig_translation_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.djangocms_text_text
    ADD CONSTRAINT djangocms_text_text_pkey PRIMARY KEY (cmsplugin_ptr_id);

ALTER TABLE ONLY public.easy_thumbnails_source
    ADD CONSTRAINT easy_thumbnails_source_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.easy_thumbnails_thumbnail
    ADD CONSTRAINT easy_thumbnails_thumbnail_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.easy_thumbnails_thumbnaildimensions
    ADD CONSTRAINT easy_thumbnails_thumbnaildimensions_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.filer_clipboard
    ADD CONSTRAINT filer_clipboard_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.filer_clipboarditem
    ADD CONSTRAINT filer_clipboarditem_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.filer_file
    ADD CONSTRAINT filer_file_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.filer_folder
    ADD CONSTRAINT filer_folder_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.filer_folderpermission
    ADD CONSTRAINT filer_folderpermission_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.filer_image
    ADD CONSTRAINT filer_image_pkey PRIMARY KEY (file_ptr_id);

ALTER TABLE ONLY public.filer_thumbnailoption
    ADD CONSTRAINT filer_thumbnailoption_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.menus_cachekey
    ADD CONSTRAINT menus_cachekey_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.taggit_tag
    ADD CONSTRAINT taggit_tag_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.taggit_taggeditem
    ADD CONSTRAINT taggit_taggeditem_pkey PRIMARY KEY (id);

CREATE INDEX auth_group_name_a6ea08ec_like ON public.auth_group USING btree (name);

CREATE UNIQUE INDEX auth_group_name_key ON public.auth_group USING btree (name);

CREATE INDEX auth_group_permissions_group_id_b120cbf9 ON public.auth_group_permissions USING btree (group_id);

CREATE UNIQUE INDEX auth_group_permissions_group_id_permission_id_0cd325b0_uniq ON public.auth_group_permissions USING btree (group_id, permission_id);

CREATE INDEX auth_group_permissions_permission_id_84c5c92e ON public.auth_group_permissions USING btree (permission_id);

CREATE INDEX auth_permission_content_type_id_2f476e4b ON public.auth_permission USING btree (content_type_id);

CREATE UNIQUE INDEX auth_permission_content_type_id_codename_01ab375a_uniq ON public.auth_permission USING btree (content_type_id, codename);

CREATE INDEX auth_user_groups_group_id_97559544 ON public.auth_user_groups USING btree (group_id);

CREATE INDEX auth_user_groups_user_id_6a12ed8b ON public.auth_user_groups USING btree (user_id);

CREATE UNIQUE INDEX auth_user_groups_user_id_group_id_94350c0c_uniq ON public.auth_user_groups USING btree (user_id, group_id);

CREATE INDEX auth_user_user_permissions_permission_id_1fbb5f2c ON public.auth_user_user_permissions USING btree (permission_id);

CREATE INDEX auth_user_user_permissions_user_id_a95ead1b ON public.auth_user_user_permissions USING btree (user_id);

CREATE UNIQUE INDEX auth_user_user_permissions_user_id_permission_id_14a6b632_uniq ON public.auth_user_user_permissions USING btree (user_id, permission_id);

CREATE INDEX auth_user_username_6821ab7c_like ON public.auth_user USING btree (username);

CREATE UNIQUE INDEX auth_user_username_key ON public.auth_user USING btree (username);

CREATE INDEX cms_aliaspluginmodel_alias_placeholder_id_6d6e0c8a ON public.cms_aliaspluginmodel USING btree (alias_placeholder_id);

CREATE INDEX cms_aliaspluginmodel_plugin_id_9867676e ON public.cms_aliaspluginmodel USING btree (plugin_id);

CREATE INDEX cms_cmsplug_placeho_3f2b0f_idx ON public.cms_cmsplugin USING btree (placeholder_id, language, "position");

CREATE INDEX cms_cmsplugin_language_bbea8a48 ON public.cms_cmsplugin USING btree (language);

CREATE INDEX cms_cmsplugin_language_bbea8a48_like ON public.cms_cmsplugin USING btree (language);

CREATE INDEX cms_cmsplugin_parent_id_fd3bd9dd ON public.cms_cmsplugin USING btree (parent_id);

CREATE INDEX cms_cmsplugin_placeholder_id_0bfa3b26 ON public.cms_cmsplugin USING btree (placeholder_id);

CREATE UNIQUE INDEX cms_cmsplugin_placeholder_id_language_position_bad60ebe_uniq ON public.cms_cmsplugin USING btree (placeholder_id, language, "position");

CREATE INDEX cms_cmsplugin_plugin_type_94e96ebf ON public.cms_cmsplugin USING btree (plugin_type);

CREATE INDEX cms_cmsplugin_plugin_type_94e96ebf_like ON public.cms_cmsplugin USING btree (plugin_type);

CREATE UNIQUE INDEX cms_globalpagepermission_globalpagepermission_id__db684f41_uniq ON public.cms_globalpagepermission_sites USING btree (globalpagepermission_id, site_id);

CREATE INDEX cms_globalpagepermission_group_id_991b4733 ON public.cms_globalpagepermission USING btree (group_id);

CREATE INDEX cms_globalpagepermission_sites_globalpagepermission_id_46bd2681 ON public.cms_globalpagepermission_sites USING btree (globalpagepermission_id);

CREATE INDEX cms_globalpagepermission_sites_site_id_00460b53 ON public.cms_globalpagepermission_sites USING btree (site_id);

CREATE INDEX cms_globalpagepermission_user_id_a227cee1 ON public.cms_globalpagepermission USING btree (user_id);

CREATE INDEX cms_page_application_urls_9ef47497 ON public.cms_page USING btree (application_urls);

CREATE INDEX cms_page_application_urls_9ef47497_like ON public.cms_page USING btree (application_urls);

CREATE INDEX cms_page_is_home_edadca07 ON public.cms_page USING btree (is_home);

CREATE INDEX cms_page_navigation_extenders_c24af8dd ON public.cms_page USING btree (navigation_extenders);

CREATE INDEX cms_page_navigation_extenders_c24af8dd_like ON public.cms_page USING btree (navigation_extenders);

CREATE INDEX cms_page_parent_id_f89b72e4 ON public.cms_page USING btree (parent_id);

CREATE INDEX cms_page_path_d3a06f3d_like ON public.cms_page USING btree (path);

CREATE UNIQUE INDEX cms_page_path_key ON public.cms_page USING btree (path);

CREATE INDEX cms_page_reverse_id_ffc9ede2 ON public.cms_page USING btree (reverse_id);

CREATE INDEX cms_page_reverse_id_ffc9ede2_like ON public.cms_page USING btree (reverse_id);

CREATE INDEX cms_page_site_id_4323d3ff ON public.cms_page USING btree (site_id);

CREATE INDEX cms_pagecontent_in_navigation_c35c26ba ON public.cms_pagecontent USING btree (in_navigation);

CREATE INDEX cms_pagecontent_language_0b8ccf12 ON public.cms_pagecontent USING btree (language);

CREATE INDEX cms_pagecontent_language_0b8ccf12_like ON public.cms_pagecontent USING btree (language);

CREATE UNIQUE INDEX cms_pagecontent_language_page_id_fbc0b2cf_uniq ON public.cms_pagecontent USING btree (language, page_id);

CREATE INDEX cms_pagecontent_limit_visibility_in_menu_e1d68dcf ON public.cms_pagecontent USING btree (limit_visibility_in_menu);

CREATE INDEX cms_pagecontent_page_id_b958451e ON public.cms_pagecontent USING btree (page_id);

CREATE INDEX cms_pagecontent_slug_23c7b868 ON public.cms_pagecontent USING btree (slug);

CREATE INDEX cms_pagecontent_slug_23c7b868_like ON public.cms_pagecontent USING btree (slug);

CREATE INDEX cms_pagecontent_soft_root_ea2486e9 ON public.cms_pagecontent USING btree (soft_root);

CREATE INDEX cms_pagepermission_group_id_af5af193 ON public.cms_pagepermission USING btree (group_id);

CREATE INDEX cms_pagepermission_page_id_0ae9a163 ON public.cms_pagepermission USING btree (page_id);

CREATE INDEX cms_pagepermission_user_id_0c7d2b3c ON public.cms_pagepermission USING btree (user_id);

CREATE INDEX cms_pageurl_language_a10302dc ON public.cms_pageurl USING btree (language);

CREATE INDEX cms_pageurl_language_a10302dc_like ON public.cms_pageurl USING btree (language);

CREATE INDEX cms_pageurl_page_id_dbf4793a ON public.cms_pageurl USING btree (page_id);

CREATE INDEX cms_pageurl_path_9f26e673 ON public.cms_pageurl USING btree (path);

CREATE INDEX cms_pageurl_path_9f26e673_like ON public.cms_pageurl USING btree (path);

CREATE INDEX cms_pageurl_site_id_7d6fd976 ON public.cms_pageurl USING btree (site_id);

CREATE INDEX cms_pageurl_slug_f8d42287 ON public.cms_pageurl USING btree (slug);

CREATE INDEX cms_pageurl_slug_f8d42287_like ON public.cms_pageurl USING btree (slug);

CREATE INDEX cms_pageuser_created_by_id_8e9fbf83 ON public.cms_pageuser USING btree (created_by_id);

CREATE INDEX cms_pageusergroup_created_by_id_7d57fa39 ON public.cms_pageusergroup USING btree (created_by_id);

CREATE INDEX cms_placeholder_content_type_id_a7659d9c ON public.cms_placeholder USING btree (content_type_id);

CREATE INDEX cms_placeholder_slot_0bc04d21 ON public.cms_placeholder USING btree (slot);

CREATE INDEX cms_placeholder_slot_0bc04d21_like ON public.cms_placeholder USING btree (slot);

CREATE INDEX cms_usersettings_clipboard_id_3ae17c19 ON public.cms_usersettings USING btree (clipboard_id);

CREATE UNIQUE INDEX cms_usersettings_user_id_key ON public.cms_usersettings USING btree (user_id);

CREATE INDEX django_admin_log_content_type_id_c4bce8eb ON public.django_admin_log USING btree (content_type_id);

CREATE INDEX django_admin_log_user_id_c564eba6 ON public.django_admin_log USING btree (user_id);

CREATE UNIQUE INDEX django_content_type_app_label_model_76bd3d3b_uniq ON public.django_content_type USING btree (app_label, model);

CREATE INDEX django_session_expire_date_a5c62663 ON public.django_session USING btree (expire_date);

CREATE INDEX django_session_session_key_c0390e0f_like ON public.django_session USING btree (session_key);

CREATE INDEX django_site_domain_a2e37b91_like ON public.django_site USING btree (domain);

CREATE UNIQUE INDEX django_site_domain_key ON public.django_site USING btree (domain);

CREATE UNIQUE INDEX djangocms_stories_author_authorentriesplugin_id_u_2d9b195d_uniq ON public.djangocms_stories_authorentriesplugin_authors USING btree (authorentriesplugin_id, user_id);

CREATE INDEX djangocms_stories_authoren_authorentriesplugin_id_c658e493 ON public.djangocms_stories_authorentriesplugin_authors USING btree (authorentriesplugin_id);

CREATE INDEX djangocms_stories_authorentriesplugin_app_config_id_294d05dd ON public.djangocms_stories_authorentriesplugin USING btree (app_config_id);

CREATE INDEX djangocms_stories_authorentriesplugin_authors_user_id_7a9ab3fb ON public.djangocms_stories_authorentriesplugin_authors USING btree (user_id);

CREATE UNIQUE INDEX djangocms_stories_featur_featuredpostsplugin_id_p_53314211_uniq ON public.djangocms_stories_featuredpostsplugin_posts USING btree (featuredpostsplugin_id, post_id);

CREATE INDEX djangocms_stories_featured_featuredpostsplugin_id_93dc0e6a ON public.djangocms_stories_featuredpostsplugin_posts USING btree (featuredpostsplugin_id);

CREATE INDEX djangocms_stories_featuredpostsplugin_app_config_id_56b763cf ON public.djangocms_stories_featuredpostsplugin USING btree (app_config_id);

CREATE INDEX djangocms_stories_featuredpostsplugin_posts_post_id_79a5b1ed ON public.djangocms_stories_featuredpostsplugin_posts USING btree (post_id);

CREATE INDEX djangocms_stories_genericblogplugin_app_config_id_8634394b ON public.djangocms_stories_genericblogplugin USING btree (app_config_id);

CREATE UNIQUE INDEX djangocms_stories_latest_latestpostsplugin_id_pos_224c3c7f_uniq ON public.djangocms_stories_latestpostsplugin_categories USING btree (latestpostsplugin_id, postcategory_id);

CREATE INDEX djangocms_stories_latestpo_latestpostsplugin_id_ded02ed9 ON public.djangocms_stories_latestpostsplugin_categories USING btree (latestpostsplugin_id);

CREATE INDEX djangocms_stories_latestpo_postcategory_id_bb3ca4d6 ON public.djangocms_stories_latestpostsplugin_categories USING btree (postcategory_id);

CREATE INDEX djangocms_stories_latestpostsplugin_app_config_id_6a5c2121 ON public.djangocms_stories_latestpostsplugin USING btree (app_config_id);

CREATE INDEX djangocms_stories_post_app_config_id_079a5426 ON public.djangocms_stories_post USING btree (app_config_id);

CREATE INDEX djangocms_stories_post_author_id_6036105b ON public.djangocms_stories_post USING btree (author_id);

CREATE UNIQUE INDEX djangocms_stories_post_c_post_id_postcategory_id_27533c8d_uniq ON public.djangocms_stories_post_categories USING btree (post_id, postcategory_id);

CREATE INDEX djangocms_stories_post_categories_post_id_9b4fc451 ON public.djangocms_stories_post_categories USING btree (post_id);

CREATE INDEX djangocms_stories_post_categories_postcategory_id_0b14b3bd ON public.djangocms_stories_post_categories USING btree (postcategory_id);

CREATE INDEX djangocms_stories_post_main_image_full_id_03c6ec6c ON public.djangocms_stories_post USING btree (main_image_full_id);

CREATE INDEX djangocms_stories_post_main_image_id_67803bda ON public.djangocms_stories_post USING btree (main_image_id);

CREATE INDEX djangocms_stories_post_main_image_thumbnail_id_4b7a78cd ON public.djangocms_stories_post USING btree (main_image_thumbnail_id);

CREATE UNIQUE INDEX djangocms_stories_post_r_from_post_id_to_post_id_b556c7a2_uniq ON public.djangocms_stories_post_related USING btree (from_post_id, to_post_id);

CREATE INDEX djangocms_stories_post_related_from_post_id_4de090d2 ON public.djangocms_stories_post_related USING btree (from_post_id);

CREATE INDEX djangocms_stories_post_related_to_post_id_586ffd5e ON public.djangocms_stories_post_related USING btree (to_post_id);

CREATE INDEX djangocms_stories_post_sites_post_id_ff73a8e0 ON public.djangocms_stories_post_sites USING btree (post_id);

CREATE UNIQUE INDEX djangocms_stories_post_sites_post_id_site_id_d9e8ef97_uniq ON public.djangocms_stories_post_sites USING btree (post_id, site_id);

CREATE INDEX djangocms_stories_post_sites_site_id_cb8fc4ea ON public.djangocms_stories_post_sites USING btree (site_id);

CREATE INDEX djangocms_stories_postca_language_code_05aeadc6_like ON public.djangocms_stories_postcategory_translation USING btree (language_code);

CREATE UNIQUE INDEX djangocms_stories_postca_language_code_slug_6690704b_uniq ON public.djangocms_stories_postcategory_translation USING btree (language_code, slug);

CREATE UNIQUE INDEX djangocms_stories_postcate81fa ON public.djangocms_stories_postcategory_translation USING btree (language_code, master_id);

CREATE INDEX djangocms_stories_postcate_language_code_05aeadc6 ON public.djangocms_stories_postcategory_translation USING btree (language_code);

CREATE INDEX djangocms_stories_postcategory_app_config_id_9a18161e ON public.djangocms_stories_postcategory USING btree (app_config_id);

CREATE INDEX djangocms_stories_postcategory_main_image_full_id_6d97b292 ON public.djangocms_stories_postcategory USING btree (main_image_full_id);

CREATE INDEX djangocms_stories_postcategory_main_image_id_a48ad63a ON public.djangocms_stories_postcategory USING btree (main_image_id);

CREATE INDEX djangocms_stories_postcategory_main_image_thumbnail_id_bc1e4b19 ON public.djangocms_stories_postcategory USING btree (main_image_thumbnail_id);

CREATE INDEX djangocms_stories_postcategory_parent_id_a6fdc19d ON public.djangocms_stories_postcategory USING btree (parent_id);

CREATE INDEX djangocms_stories_postcategory_translation_master_id_920bc899 ON public.djangocms_stories_postcategory_translation USING btree (master_id);

CREATE INDEX djangocms_stories_postcategory_translation_slug_aa73b4f6 ON public.djangocms_stories_postcategory_translation USING btree (slug);

CREATE INDEX djangocms_stories_postcategory_translation_slug_aa73b4f6_like ON public.djangocms_stories_postcategory_translation USING btree (slug);

CREATE INDEX djangocms_stories_postcontent_language_780f2d2a ON public.djangocms_stories_postcontent USING btree (language);

CREATE INDEX djangocms_stories_postcontent_language_780f2d2a_like ON public.djangocms_stories_postcontent USING btree (language);

CREATE INDEX djangocms_stories_postcontent_post_id_f335a3f1 ON public.djangocms_stories_postcontent USING btree (post_id);

CREATE INDEX djangocms_stories_postcontent_slug_c3594184 ON public.djangocms_stories_postcontent USING btree (slug);

CREATE INDEX djangocms_stories_postcontent_slug_c3594184_like ON public.djangocms_stories_postcontent USING btree (slug);

CREATE INDEX djangocms_stories_storie_language_code_bb06c9ed_like ON public.djangocms_stories_storiesconfig_translation USING btree (language_code);

CREATE UNIQUE INDEX djangocms_stories_storiesc6510 ON public.djangocms_stories_storiesconfig_translation USING btree (language_code, master_id);

CREATE INDEX djangocms_stories_storiesc_default_image_thumbnail_id_385281b3 ON public.djangocms_stories_storiesconfig USING btree (default_image_thumbnail_id);

CREATE INDEX djangocms_stories_storiesc_language_code_bb06c9ed ON public.djangocms_stories_storiesconfig_translation USING btree (language_code);

CREATE INDEX djangocms_stories_storiesconfig_default_image_full_id_ea7695a2 ON public.djangocms_stories_storiesconfig USING btree (default_image_full_id);

CREATE INDEX djangocms_stories_storiesconfig_namespace_acceefa4_like ON public.djangocms_stories_storiesconfig USING btree (namespace);

CREATE UNIQUE INDEX djangocms_stories_storiesconfig_namespace_key ON public.djangocms_stories_storiesconfig USING btree (namespace);

CREATE INDEX djangocms_stories_storiesconfig_translation_master_id_a155f9ca ON public.djangocms_stories_storiesconfig_translation USING btree (master_id);

CREATE INDEX easy_thumbnails_source_name_5fe0edc6 ON public.easy_thumbnails_source USING btree (name);

CREATE INDEX easy_thumbnails_source_name_5fe0edc6_like ON public.easy_thumbnails_source USING btree (name);

CREATE INDEX easy_thumbnails_source_storage_hash_946cbcc9 ON public.easy_thumbnails_source USING btree (storage_hash);

CREATE INDEX easy_thumbnails_source_storage_hash_946cbcc9_like ON public.easy_thumbnails_source USING btree (storage_hash);

CREATE UNIQUE INDEX easy_thumbnails_source_storage_hash_name_481ce32d_uniq ON public.easy_thumbnails_source USING btree (storage_hash, name);

CREATE UNIQUE INDEX easy_thumbnails_thumbnai_storage_hash_name_source_fb375270_uniq ON public.easy_thumbnails_thumbnail USING btree (storage_hash, name, source_id);

CREATE INDEX easy_thumbnails_thumbnail_name_b5882c31 ON public.easy_thumbnails_thumbnail USING btree (name);

CREATE INDEX easy_thumbnails_thumbnail_name_b5882c31_like ON public.easy_thumbnails_thumbnail USING btree (name);

CREATE INDEX easy_thumbnails_thumbnail_source_id_5b57bc77 ON public.easy_thumbnails_thumbnail USING btree (source_id);

CREATE INDEX easy_thumbnails_thumbnail_storage_hash_f1435f49 ON public.easy_thumbnails_thumbnail USING btree (storage_hash);

CREATE INDEX easy_thumbnails_thumbnail_storage_hash_f1435f49_like ON public.easy_thumbnails_thumbnail USING btree (storage_hash);

CREATE UNIQUE INDEX easy_thumbnails_thumbnaildimensions_thumbnail_id_key ON public.easy_thumbnails_thumbnaildimensions USING btree (thumbnail_id);

CREATE INDEX filer_clipboard_user_id_b52ff0bc ON public.filer_clipboard USING btree (user_id);

CREATE INDEX filer_clipboarditem_clipboard_id_7a76518b ON public.filer_clipboarditem USING btree (clipboard_id);

CREATE INDEX filer_clipboarditem_file_id_06196f80 ON public.filer_clipboarditem USING btree (file_id);

CREATE INDEX filer_file_folder_id_af803bbb ON public.filer_file USING btree (folder_id);

CREATE INDEX filer_file_owner_id_b9e32671 ON public.filer_file USING btree (owner_id);

CREATE INDEX filer_file_polymorphic_ctype_id_f44903c1 ON public.filer_file USING btree (polymorphic_ctype_id);

CREATE INDEX filer_folder_owner_id_be530fb4 ON public.filer_folder USING btree (owner_id);

CREATE INDEX filer_folder_parent_id_308aecda ON public.filer_folder USING btree (parent_id);

CREATE UNIQUE INDEX filer_folder_parent_id_name_bc773258_uniq ON public.filer_folder USING btree (parent_id, name);

CREATE INDEX filer_folderpermission_folder_id_5d02f1da ON public.filer_folderpermission USING btree (folder_id);

CREATE INDEX filer_folderpermission_group_id_8901bafa ON public.filer_folderpermission USING btree (group_id);

CREATE INDEX filer_folderpermission_user_id_7673d4b6 ON public.filer_folderpermission USING btree (user_id);

CREATE INDEX taggit_tag_name_58eb2ed9_like ON public.taggit_tag USING btree (name);

CREATE UNIQUE INDEX taggit_tag_name_key ON public.taggit_tag USING btree (name);

CREATE INDEX taggit_tag_slug_6be58b2c_like ON public.taggit_tag USING btree (slug);

CREATE UNIQUE INDEX taggit_tag_slug_key ON public.taggit_tag USING btree (slug);

CREATE INDEX taggit_tagg_content_8fc721_idx ON public.taggit_taggeditem USING btree (content_type_id, object_id);

CREATE INDEX taggit_taggeditem_content_type_id_9957a03c ON public.taggit_taggeditem USING btree (content_type_id);

CREATE UNIQUE INDEX taggit_taggeditem_content_type_id_object_id_tag_id_4bb97a8e_uni ON public.taggit_taggeditem USING btree (content_type_id, object_id, tag_id);

CREATE INDEX taggit_taggeditem_object_id_e2d7d1df ON public.taggit_taggeditem USING btree (object_id);

CREATE INDEX taggit_taggeditem_tag_id_f4f5b767 ON public.taggit_taggeditem USING btree (tag_id);

CREATE UNIQUE INDEX unique_site_language_path ON public.cms_pageurl USING btree (site_id, language, path);

CREATE UNIQUE INDEX unique_together_page_language ON public.cms_pageurl USING btree (page_id, language);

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

ALTER TABLE ONLY public.cms_aliaspluginmodel
    ADD CONSTRAINT cms_aliaspluginmodel_alias_placeholder_id_6d6e0c8a_fk_cms_place FOREIGN KEY (alias_placeholder_id) REFERENCES public.cms_placeholder(id);

ALTER TABLE ONLY public.cms_aliaspluginmodel
    ADD CONSTRAINT cms_aliaspluginmodel_cmsplugin_ptr_id_f71dfd31_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.cms_aliaspluginmodel
    ADD CONSTRAINT cms_aliaspluginmodel_plugin_id_9867676e_fk_cms_cmsplugin_id FOREIGN KEY (plugin_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.cms_cmsplugin
    ADD CONSTRAINT cms_cmsplugin_parent_id_fd3bd9dd_fk_cms_cmsplugin_id FOREIGN KEY (parent_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.cms_cmsplugin
    ADD CONSTRAINT cms_cmsplugin_placeholder_id_0bfa3b26_fk_cms_placeholder_id FOREIGN KEY (placeholder_id) REFERENCES public.cms_placeholder(id);

ALTER TABLE ONLY public.cms_globalpagepermission_sites
    ADD CONSTRAINT cms_globalpagepermis_globalpagepermission_46bd2681_fk_cms_globa FOREIGN KEY (globalpagepermission_id) REFERENCES public.cms_globalpagepermission(id);

ALTER TABLE ONLY public.cms_globalpagepermission_sites
    ADD CONSTRAINT cms_globalpagepermis_site_id_00460b53_fk_django_si FOREIGN KEY (site_id) REFERENCES public.django_site(id);

ALTER TABLE ONLY public.cms_globalpagepermission
    ADD CONSTRAINT cms_globalpagepermission_group_id_991b4733_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id);

ALTER TABLE ONLY public.cms_globalpagepermission
    ADD CONSTRAINT cms_globalpagepermission_user_id_a227cee1_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.cms_page
    ADD CONSTRAINT cms_page_parent_id_f89b72e4_fk_cms_page_id FOREIGN KEY (parent_id) REFERENCES public.cms_page(id);

ALTER TABLE ONLY public.cms_page
    ADD CONSTRAINT cms_page_site_id_4323d3ff_fk_django_site_id FOREIGN KEY (site_id) REFERENCES public.django_site(id);

ALTER TABLE ONLY public.cms_pagecontent
    ADD CONSTRAINT cms_pagecontent_page_id_b958451e_fk_cms_page_id FOREIGN KEY (page_id) REFERENCES public.cms_page(id);

ALTER TABLE ONLY public.cms_pagepermission
    ADD CONSTRAINT cms_pagepermission_group_id_af5af193_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id);

ALTER TABLE ONLY public.cms_pagepermission
    ADD CONSTRAINT cms_pagepermission_page_id_0ae9a163_fk_cms_page_id FOREIGN KEY (page_id) REFERENCES public.cms_page(id);

ALTER TABLE ONLY public.cms_pagepermission
    ADD CONSTRAINT cms_pagepermission_user_id_0c7d2b3c_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.cms_pageurl
    ADD CONSTRAINT cms_pageurl_page_id_dbf4793a_fk_cms_page_id FOREIGN KEY (page_id) REFERENCES public.cms_page(id);

ALTER TABLE ONLY public.cms_pageurl
    ADD CONSTRAINT cms_pageurl_site_id_7d6fd976_fk_django_site_id FOREIGN KEY (site_id) REFERENCES public.django_site(id);

ALTER TABLE ONLY public.cms_pageuser
    ADD CONSTRAINT cms_pageuser_created_by_id_8e9fbf83_fk_auth_user_id FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.cms_pageuser
    ADD CONSTRAINT cms_pageuser_user_ptr_id_b3d65592_fk_auth_user_id FOREIGN KEY (user_ptr_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.cms_pageusergroup
    ADD CONSTRAINT cms_pageusergroup_created_by_id_7d57fa39_fk_auth_user_id FOREIGN KEY (created_by_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.cms_pageusergroup
    ADD CONSTRAINT cms_pageusergroup_group_ptr_id_34578d93_fk_auth_group_id FOREIGN KEY (group_ptr_id) REFERENCES public.auth_group(id);

ALTER TABLE ONLY public.cms_placeholder
    ADD CONSTRAINT cms_placeholder_content_type_id_a7659d9c_fk_django_co FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id);

ALTER TABLE ONLY public.cms_placeholderreference
    ADD CONSTRAINT cms_placeholderrefer_cmsplugin_ptr_id_6977ec85_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.cms_usersettings
    ADD CONSTRAINT cms_usersettings_clipboard_id_3ae17c19_fk_cms_placeholder_id FOREIGN KEY (clipboard_id) REFERENCES public.cms_placeholder(id);

ALTER TABLE ONLY public.cms_usersettings
    ADD CONSTRAINT cms_usersettings_user_id_09633b2d_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_content_type_id_c4bce8eb_fk_django_co FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id);

ALTER TABLE ONLY public.django_admin_log
    ADD CONSTRAINT django_admin_log_user_id_c564eba6_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin
    ADD CONSTRAINT djangocms_stories_au_app_config_id_294d05dd_fk_djangocms FOREIGN KEY (app_config_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin_authors
    ADD CONSTRAINT djangocms_stories_au_authorentriesplugin__c658e493_fk_djangocms FOREIGN KEY (authorentriesplugin_id) REFERENCES public.djangocms_stories_authorentriesplugin(cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin
    ADD CONSTRAINT djangocms_stories_au_cmsplugin_ptr_id_706d1e46_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.djangocms_stories_authorentriesplugin_authors
    ADD CONSTRAINT djangocms_stories_au_user_id_7a9ab3fb_fk_auth_user FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin
    ADD CONSTRAINT djangocms_stories_fe_app_config_id_56b763cf_fk_djangocms FOREIGN KEY (app_config_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin
    ADD CONSTRAINT djangocms_stories_fe_cmsplugin_ptr_id_46b7e91c_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin_posts
    ADD CONSTRAINT djangocms_stories_fe_featuredpostsplugin__93dc0e6a_fk_djangocms FOREIGN KEY (featuredpostsplugin_id) REFERENCES public.djangocms_stories_featuredpostsplugin(cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_featuredpostsplugin_posts
    ADD CONSTRAINT djangocms_stories_fe_post_id_79a5b1ed_fk_djangocms FOREIGN KEY (post_id) REFERENCES public.djangocms_stories_post(id);

ALTER TABLE ONLY public.djangocms_stories_genericblogplugin
    ADD CONSTRAINT djangocms_stories_ge_app_config_id_8634394b_fk_djangocms FOREIGN KEY (app_config_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_stories_genericblogplugin
    ADD CONSTRAINT djangocms_stories_ge_cmsplugin_ptr_id_774900c8_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin
    ADD CONSTRAINT djangocms_stories_la_app_config_id_6a5c2121_fk_djangocms FOREIGN KEY (app_config_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin
    ADD CONSTRAINT djangocms_stories_la_cmsplugin_ptr_id_4c37c8dc_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin_categories
    ADD CONSTRAINT djangocms_stories_la_latestpostsplugin_id_ded02ed9_fk_djangocms FOREIGN KEY (latestpostsplugin_id) REFERENCES public.djangocms_stories_latestpostsplugin(cmsplugin_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_latestpostsplugin_categories
    ADD CONSTRAINT djangocms_stories_la_postcategory_id_bb3ca4d6_fk_djangocms FOREIGN KEY (postcategory_id) REFERENCES public.djangocms_stories_postcategory(id);

ALTER TABLE ONLY public.djangocms_stories_post
    ADD CONSTRAINT djangocms_stories_po_app_config_id_079a5426_fk_djangocms FOREIGN KEY (app_config_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_stories_postcategory
    ADD CONSTRAINT djangocms_stories_po_app_config_id_9a18161e_fk_djangocms FOREIGN KEY (app_config_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_stories_post_related
    ADD CONSTRAINT djangocms_stories_po_from_post_id_4de090d2_fk_djangocms FOREIGN KEY (from_post_id) REFERENCES public.djangocms_stories_post(id);

ALTER TABLE ONLY public.djangocms_stories_post
    ADD CONSTRAINT djangocms_stories_po_main_image_full_id_03c6ec6c_fk_filer_thu FOREIGN KEY (main_image_full_id) REFERENCES public.filer_thumbnailoption(id);

ALTER TABLE ONLY public.djangocms_stories_postcategory
    ADD CONSTRAINT djangocms_stories_po_main_image_full_id_6d97b292_fk_filer_thu FOREIGN KEY (main_image_full_id) REFERENCES public.filer_thumbnailoption(id);

ALTER TABLE ONLY public.djangocms_stories_post
    ADD CONSTRAINT djangocms_stories_po_main_image_id_67803bda_fk_filer_ima FOREIGN KEY (main_image_id) REFERENCES public.filer_image(file_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_postcategory
    ADD CONSTRAINT djangocms_stories_po_main_image_id_a48ad63a_fk_filer_ima FOREIGN KEY (main_image_id) REFERENCES public.filer_image(file_ptr_id);

ALTER TABLE ONLY public.djangocms_stories_post
    ADD CONSTRAINT djangocms_stories_po_main_image_thumbnail_4b7a78cd_fk_filer_thu FOREIGN KEY (main_image_thumbnail_id) REFERENCES public.filer_thumbnailoption(id);

ALTER TABLE ONLY public.djangocms_stories_postcategory
    ADD CONSTRAINT djangocms_stories_po_main_image_thumbnail_bc1e4b19_fk_filer_thu FOREIGN KEY (main_image_thumbnail_id) REFERENCES public.filer_thumbnailoption(id);

ALTER TABLE ONLY public.djangocms_stories_postcategory_translation
    ADD CONSTRAINT djangocms_stories_po_master_id_920bc899_fk_djangocms FOREIGN KEY (master_id) REFERENCES public.djangocms_stories_postcategory(id);

ALTER TABLE ONLY public.djangocms_stories_postcategory
    ADD CONSTRAINT djangocms_stories_po_parent_id_a6fdc19d_fk_djangocms FOREIGN KEY (parent_id) REFERENCES public.djangocms_stories_postcategory(id);

ALTER TABLE ONLY public.djangocms_stories_post_categories
    ADD CONSTRAINT djangocms_stories_po_post_id_9b4fc451_fk_djangocms FOREIGN KEY (post_id) REFERENCES public.djangocms_stories_post(id);

ALTER TABLE ONLY public.djangocms_stories_postcontent
    ADD CONSTRAINT djangocms_stories_po_post_id_f335a3f1_fk_djangocms FOREIGN KEY (post_id) REFERENCES public.djangocms_stories_post(id);

ALTER TABLE ONLY public.djangocms_stories_post_sites
    ADD CONSTRAINT djangocms_stories_po_post_id_ff73a8e0_fk_djangocms FOREIGN KEY (post_id) REFERENCES public.djangocms_stories_post(id);

ALTER TABLE ONLY public.djangocms_stories_post_categories
    ADD CONSTRAINT djangocms_stories_po_postcategory_id_0b14b3bd_fk_djangocms FOREIGN KEY (postcategory_id) REFERENCES public.djangocms_stories_postcategory(id);

ALTER TABLE ONLY public.djangocms_stories_post_related
    ADD CONSTRAINT djangocms_stories_po_to_post_id_586ffd5e_fk_djangocms FOREIGN KEY (to_post_id) REFERENCES public.djangocms_stories_post(id);

ALTER TABLE ONLY public.djangocms_stories_post
    ADD CONSTRAINT djangocms_stories_post_author_id_6036105b_fk_auth_user_id FOREIGN KEY (author_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.djangocms_stories_post_sites
    ADD CONSTRAINT djangocms_stories_post_sites_site_id_cb8fc4ea_fk_django_site_id FOREIGN KEY (site_id) REFERENCES public.django_site(id);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig
    ADD CONSTRAINT djangocms_stories_st_default_image_full_i_ea7695a2_fk_filer_thu FOREIGN KEY (default_image_full_id) REFERENCES public.filer_thumbnailoption(id);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig
    ADD CONSTRAINT djangocms_stories_st_default_image_thumbn_385281b3_fk_filer_thu FOREIGN KEY (default_image_thumbnail_id) REFERENCES public.filer_thumbnailoption(id);

ALTER TABLE ONLY public.djangocms_stories_storiesconfig_translation
    ADD CONSTRAINT djangocms_stories_st_master_id_a155f9ca_fk_djangocms FOREIGN KEY (master_id) REFERENCES public.djangocms_stories_storiesconfig(id);

ALTER TABLE ONLY public.djangocms_text_text
    ADD CONSTRAINT djangocms_text_text_cmsplugin_ptr_id_254a48ef_fk_cms_cmspl FOREIGN KEY (cmsplugin_ptr_id) REFERENCES public.cms_cmsplugin(id);

ALTER TABLE ONLY public.easy_thumbnails_thumbnail
    ADD CONSTRAINT easy_thumbnails_thum_source_id_5b57bc77_fk_easy_thum FOREIGN KEY (source_id) REFERENCES public.easy_thumbnails_source(id);

ALTER TABLE ONLY public.easy_thumbnails_thumbnaildimensions
    ADD CONSTRAINT easy_thumbnails_thum_thumbnail_id_c3a0c549_fk_easy_thum FOREIGN KEY (thumbnail_id) REFERENCES public.easy_thumbnails_thumbnail(id);

ALTER TABLE ONLY public.filer_clipboard
    ADD CONSTRAINT filer_clipboard_user_id_b52ff0bc_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.filer_clipboarditem
    ADD CONSTRAINT filer_clipboarditem_clipboard_id_7a76518b_fk_filer_clipboard_id FOREIGN KEY (clipboard_id) REFERENCES public.filer_clipboard(id);

ALTER TABLE ONLY public.filer_clipboarditem
    ADD CONSTRAINT filer_clipboarditem_file_id_06196f80_fk_filer_file_id FOREIGN KEY (file_id) REFERENCES public.filer_file(id);

ALTER TABLE ONLY public.filer_file
    ADD CONSTRAINT filer_file_folder_id_af803bbb_fk_filer_folder_id FOREIGN KEY (folder_id) REFERENCES public.filer_folder(id);

ALTER TABLE ONLY public.filer_file
    ADD CONSTRAINT filer_file_owner_id_b9e32671_fk_auth_user_id FOREIGN KEY (owner_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.filer_file
    ADD CONSTRAINT filer_file_polymorphic_ctype_id_f44903c1_fk_django_co FOREIGN KEY (polymorphic_ctype_id) REFERENCES public.django_content_type(id);

ALTER TABLE ONLY public.filer_folder
    ADD CONSTRAINT filer_folder_owner_id_be530fb4_fk_auth_user_id FOREIGN KEY (owner_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.filer_folder
    ADD CONSTRAINT filer_folder_parent_id_308aecda_fk_filer_folder_id FOREIGN KEY (parent_id) REFERENCES public.filer_folder(id);

ALTER TABLE ONLY public.filer_folderpermission
    ADD CONSTRAINT filer_folderpermission_folder_id_5d02f1da_fk_filer_folder_id FOREIGN KEY (folder_id) REFERENCES public.filer_folder(id);

ALTER TABLE ONLY public.filer_folderpermission
    ADD CONSTRAINT filer_folderpermission_group_id_8901bafa_fk_auth_group_id FOREIGN KEY (group_id) REFERENCES public.auth_group(id);

ALTER TABLE ONLY public.filer_folderpermission
    ADD CONSTRAINT filer_folderpermission_user_id_7673d4b6_fk_auth_user_id FOREIGN KEY (user_id) REFERENCES public.auth_user(id);

ALTER TABLE ONLY public.filer_image
    ADD CONSTRAINT filer_image_file_ptr_id_3e21d4f0_fk_filer_file_id FOREIGN KEY (file_ptr_id) REFERENCES public.filer_file(id);

ALTER TABLE ONLY public.taggit_taggeditem
    ADD CONSTRAINT taggit_taggeditem_content_type_id_9957a03c_fk_django_co FOREIGN KEY (content_type_id) REFERENCES public.django_content_type(id);

ALTER TABLE ONLY public.taggit_taggeditem
    ADD CONSTRAINT taggit_taggeditem_tag_id_f4f5b767_fk_taggit_tag_id FOREIGN KEY (tag_id) REFERENCES public.taggit_tag(id);

