--
-- PostgreSQL database dump
--

\restrict Cor2eikUSIvaEUkChrIYnBTZEFYB989isrtJKmqcckkxi76TuZX53lIW0BH30yZ

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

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

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activity_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.activity_logs (
    id integer NOT NULL,
    actor_id integer,
    action character varying(50) NOT NULL,
    entity_id integer,
    detail text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.activity_logs OWNER TO postgres;

--
-- Name: activity_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.activity_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.activity_logs_id_seq OWNER TO postgres;

--
-- Name: activity_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.activity_logs_id_seq OWNED BY public.activity_logs.id;


--
-- Name: app_companies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.app_companies (
    app_id integer NOT NULL,
    company_id integer NOT NULL,
    started_at date,
    expires_at date,
    expiry_status character varying(16) DEFAULT 'none'::character varying NOT NULL,
    expiry_notified character varying(16) DEFAULT 'none'::character varying NOT NULL,
    ma_hours integer,
    id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    kind character varying(8) DEFAULT 'renew'::character varying NOT NULL,
    ma_notified_at timestamp without time zone,
    carried_hours integer,
    cancelled_at timestamp with time zone
);


ALTER TABLE public.app_companies OWNER TO postgres;

--
-- Name: app_companies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.app_companies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.app_companies_id_seq OWNER TO postgres;

--
-- Name: app_companies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.app_companies_id_seq OWNED BY public.app_companies.id;


--
-- Name: apps; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.apps (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_visible boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.apps OWNER TO postgres;

--
-- Name: apps_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.apps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.apps_id_seq OWNER TO postgres;

--
-- Name: apps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.apps_id_seq OWNED BY public.apps.id;


--
-- Name: attachments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.attachments (
    id integer NOT NULL,
    issue_id integer,
    uploaded_by integer,
    file_name character varying(255) NOT NULL,
    file_path character varying(500) NOT NULL,
    file_type character varying(255),
    file_size integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.attachments OWNER TO postgres;

--
-- Name: attachments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.attachments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.attachments_id_seq OWNER TO postgres;

--
-- Name: attachments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.attachments_id_seq OWNED BY public.attachments.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_visible boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.categories ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: comments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.comments (
    id integer NOT NULL,
    issue_id integer NOT NULL,
    user_id integer NOT NULL,
    comment text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.comments OWNER TO postgres;

--
-- Name: comments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.comments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.comments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: companies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.companies (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_visible boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.companies OWNER TO postgres;

--
-- Name: companies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.companies_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.companies_id_seq OWNER TO postgres;

--
-- Name: companies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.companies_id_seq OWNED BY public.companies.id;


--
-- Name: help_center_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.help_center_settings (
    id integer DEFAULT 1 NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    contact_users_by_company jsonb DEFAULT '{}'::jsonb NOT NULL,
    contact_users_by_app jsonb DEFAULT '{}'::jsonb NOT NULL,
    CONSTRAINT help_center_settings_id_check CHECK ((id = 1))
);


ALTER TABLE public.help_center_settings OWNER TO postgres;

--
-- Name: issue_labels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.issue_labels (
    issue_id integer NOT NULL,
    label_id integer NOT NULL
);


ALTER TABLE public.issue_labels OWNER TO postgres;

--
-- Name: issue_priorities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.issue_priorities (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    sort_order integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    color character varying(50) DEFAULT 'default'::character varying
);


ALTER TABLE public.issue_priorities OWNER TO postgres;

--
-- Name: issue_priorities_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.issue_priorities_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.issue_priorities_id_seq OWNER TO postgres;

--
-- Name: issue_priorities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.issue_priorities_id_seq OWNED BY public.issue_priorities.id;


--
-- Name: issue_statuses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.issue_statuses (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "position" integer DEFAULT 0,
    color character varying(50) DEFAULT 'default'::character varying
);


ALTER TABLE public.issue_statuses OWNER TO postgres;

--
-- Name: issue_statuses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.issue_statuses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.issue_statuses_id_seq OWNER TO postgres;

--
-- Name: issue_statuses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.issue_statuses_id_seq OWNED BY public.issue_statuses.id;


--
-- Name: issues; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.issues (
    id integer NOT NULL,
    programmer_id integer,
    category_id integer,
    title character varying(255) NOT NULL,
    description text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    tracked_duration integer DEFAULT 0 NOT NULL,
    actual_fix_duration integer,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    customer_id integer,
    status_id integer NOT NULL,
    priority_id integer,
    label_id integer,
    custom_category character varying(500),
    is_locked boolean DEFAULT false,
    deleted_at timestamp with time zone,
    deleted_by integer,
    issue_number character varying(12) DEFAULT NULL::character varying,
    app_id integer,
    analysis_cause text,
    resolution text,
    is_analysis_open boolean DEFAULT false NOT NULL,
    is_resolution_open boolean DEFAULT false NOT NULL,
    time_entry_unlocked boolean DEFAULT false NOT NULL,
    time_entry_ever_granted boolean DEFAULT false NOT NULL,
    lock_exempted boolean DEFAULT false NOT NULL,
    received_at timestamp with time zone,
    status_changed_at timestamp with time zone,
    stale_notified_at timestamp with time zone,
    task_type character varying(16),
    actual_fix_at timestamp with time zone
);


ALTER TABLE public.issues OWNER TO postgres;

--
-- Name: issues_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.issues ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.issues_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: labels; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.labels (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    color character varying(50) DEFAULT 'default'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.labels OWNER TO postgres;

--
-- Name: labels_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.labels_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.labels_id_seq OWNER TO postgres;

--
-- Name: labels_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.labels_id_seq OWNED BY public.labels.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    "timestamp" bigint NOT NULL,
    name character varying NOT NULL
);


ALTER TABLE public.migrations OWNER TO postgres;

--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.migrations_id_seq OWNER TO postgres;

--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: notification_repeats; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification_repeats (
    id integer NOT NULL,
    user_id integer NOT NULL,
    source_notification_id integer NOT NULL,
    type character varying(50) NOT NULL,
    title character varying(255) NOT NULL,
    context character varying(100),
    link character varying(255),
    issue_id integer,
    app_id integer,
    company_id integer,
    actor_id integer,
    priority character varying(10) DEFAULT 'medium'::character varying NOT NULL,
    sent_count integer DEFAULT 0 NOT NULL,
    next_notify_at timestamp with time zone NOT NULL,
    resolved_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT notification_repeats_priority_check CHECK (((priority)::text = ANY ((ARRAY['high'::character varying, 'medium'::character varying, 'low'::character varying])::text[])))
);


ALTER TABLE public.notification_repeats OWNER TO postgres;

--
-- Name: notification_repeats_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notification_repeats_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notification_repeats_id_seq OWNER TO postgres;

--
-- Name: notification_repeats_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notification_repeats_id_seq OWNED BY public.notification_repeats.id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id integer NOT NULL,
    user_id integer NOT NULL,
    issue_id integer,
    title character varying(255) NOT NULL,
    type character varying(20) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    actor_id integer,
    context character varying(100),
    link character varying(255),
    priority character varying(10) DEFAULT 'medium'::character varying NOT NULL,
    app_id integer,
    company_id integer,
    is_read boolean DEFAULT false NOT NULL,
    read_at timestamp with time zone,
    CONSTRAINT notifications_priority_check CHECK (((priority)::text = ANY ((ARRAY['high'::character varying, 'medium'::character varying, 'low'::character varying])::text[])))
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.notifications ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_reset_tokens (
    id integer NOT NULL,
    user_id integer NOT NULL,
    token_hash character varying(64) NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.password_reset_tokens OWNER TO postgres;

--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_reset_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.password_reset_tokens_id_seq OWNER TO postgres;

--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_reset_tokens_id_seq OWNED BY public.password_reset_tokens.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permissions (
    id integer NOT NULL,
    category character varying(100) NOT NULL,
    action character varying(255) NOT NULL,
    code character varying(100) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.permissions OWNER TO postgres;

--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.permissions ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: position_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.position_permissions (
    id integer NOT NULL,
    position_id integer NOT NULL,
    permission character varying(100) NOT NULL,
    denied boolean DEFAULT false NOT NULL
);


ALTER TABLE public.position_permissions OWNER TO postgres;

--
-- Name: position_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.position_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.position_permissions_id_seq OWNER TO postgres;

--
-- Name: position_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.position_permissions_id_seq OWNED BY public.position_permissions.id;


--
-- Name: positions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.positions (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    role_id integer
);


ALTER TABLE public.positions OWNER TO postgres;

--
-- Name: positions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.positions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.positions_id_seq OWNER TO postgres;

--
-- Name: positions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.positions_id_seq OWNED BY public.positions.id;


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_permissions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    permission character varying(100) NOT NULL,
    role_id integer
);


ALTER TABLE public.role_permissions OWNER TO postgres;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rules (
    id integer NOT NULL,
    name character varying(150) NOT NULL,
    trigger_key character varying(64) NOT NULL,
    template_key character varying(64),
    category character varying(64),
    action_key character varying(64) NOT NULL,
    action_config jsonb DEFAULT '{}'::jsonb NOT NULL,
    is_active boolean DEFAULT false,
    stop_on_error boolean DEFAULT false,
    created_by integer,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    conditions jsonb DEFAULT '[]'::jsonb NOT NULL
);


ALTER TABLE public.rules OWNER TO postgres;

--
-- Name: rules_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.rules_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.rules_id_seq OWNER TO postgres;

--
-- Name: rules_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.rules_id_seq OWNED BY public.rules.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password character varying(255) NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    position_id integer,
    role_id integer,
    avatar_data bytea,
    avatar_mime character varying(50),
    company_id integer,
    phone character varying(30)
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.users ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: work_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.work_sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.work_sessions_id_seq OWNER TO postgres;

--
-- Name: work_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.work_sessions (
    id integer DEFAULT nextval('public.work_sessions_id_seq'::regclass) NOT NULL,
    issue_id integer NOT NULL,
    programmer_id integer NOT NULL,
    duration integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    started_at timestamp with time zone,
    ended_at timestamp with time zone
);


ALTER TABLE public.work_sessions OWNER TO postgres;

--
-- Name: activity_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.activity_logs ALTER COLUMN id SET DEFAULT nextval('public.activity_logs_id_seq'::regclass);


--
-- Name: app_companies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.app_companies ALTER COLUMN id SET DEFAULT nextval('public.app_companies_id_seq'::regclass);


--
-- Name: apps id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.apps ALTER COLUMN id SET DEFAULT nextval('public.apps_id_seq'::regclass);


--
-- Name: attachments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attachments ALTER COLUMN id SET DEFAULT nextval('public.attachments_id_seq'::regclass);


--
-- Name: companies id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies ALTER COLUMN id SET DEFAULT nextval('public.companies_id_seq'::regclass);


--
-- Name: issue_priorities id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_priorities ALTER COLUMN id SET DEFAULT nextval('public.issue_priorities_id_seq'::regclass);


--
-- Name: issue_statuses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_statuses ALTER COLUMN id SET DEFAULT nextval('public.issue_statuses_id_seq'::regclass);


--
-- Name: labels id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.labels ALTER COLUMN id SET DEFAULT nextval('public.labels_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: notification_repeats id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_repeats ALTER COLUMN id SET DEFAULT nextval('public.notification_repeats_id_seq'::regclass);


--
-- Name: password_reset_tokens id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens ALTER COLUMN id SET DEFAULT nextval('public.password_reset_tokens_id_seq'::regclass);


--
-- Name: position_permissions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.position_permissions ALTER COLUMN id SET DEFAULT nextval('public.position_permissions_id_seq'::regclass);


--
-- Name: positions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.positions ALTER COLUMN id SET DEFAULT nextval('public.positions_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: rules id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rules ALTER COLUMN id SET DEFAULT nextval('public.rules_id_seq'::regclass);


--
-- Data for Name: activity_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.activity_logs (id, actor_id, action, entity_id, detail, created_at) FROM stdin;
2814	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 16:47:02.147379+07
2815	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-18 16:47:02.450863+07
2816	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:02.505117+07
2817	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:02.534274+07
1266	2	card.created	233	{"title":"a"}	2026-10-27 16:36:38.471475+07
1272	1	card.moved	235	{"from":"Doing","to":"Review"}	2026-10-28 08:37:00.249775+07
2818	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:02.565423+07
1349	1	card.moved	83	{"from":"Todo","to":"Doing"}	2026-10-28 13:52:03.390434+07
1374	1	card.moved	29	{"from":"Doing","to":"Backlog"}	2026-10-28 13:54:00.194908+07
2819	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-18 16:47:02.596233+07
2820	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-18 16:47:02.632881+07
2821	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-18 16:47:02.65921+07
1384	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก Doing → หยุดจับเวลา"}	2026-10-28 14:17:03.327597+07
1385	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-10-28 14:17:03.368656+07
2822	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-18 16:47:02.688958+07
1386	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Doing → เริ่มจับเวลา"}	2026-10-28 14:17:03.397459+07
1387	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-10-28 14:17:03.42714+07
1388	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-10-28 14:17:03.445681+07
1389	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-10-28 14:17:03.472923+07
2823	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-18 16:47:02.711596+07
2824	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-18 16:47:02.74889+07
2825	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-18 16:47:02.782166+07
1447	1	card.moved	29	{"from":"Doing","to":"Todo"}	2026-10-28 14:27:36.838679+07
1485	1	rule.created	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Doing → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-10-28 15:11:47.687991+07
1498	1	card.moved	82	{"from":"Done","to":"Doing"}	2026-10-28 15:47:08.937311+07
1505	1	card.moved	234	{"from":"Review","to":"Done"}	2026-10-28 15:55:28.903718+07
2826	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-18 16:47:02.811951+07
2827	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-18 16:47:02.841386+07
1511	1	card.moved	234	{"from":"Done","to":"Review"}	2026-10-28 15:57:36.714497+07
2828	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-18 16:47:02.873619+07
2829	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-18 16:47:02.903029+07
1519	1	card.moved	235	{"from":"Todo","to":"Doing"}	2026-10-28 16:43:36.148163+07
1525	1	card.moved	235	{"from":"Review","to":"Doing"}	2026-10-28 16:46:00.142882+07
1533	1	card.moved	234	{"from":"เสร็จสิ้น","to":"กำลังดำเนินการ"}	2026-10-29 11:14:53.957493+07
1535	1	card.moved	234	{"from":"Review","to":"เสร็จสิ้น"}	2026-10-29 11:14:59.790715+07
1542	1	card.moved	82	{"from":"Review","to":"g"}	2026-10-29 11:52:10.302959+07
1550	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-10-29 14:38:50.572262+07
2997	1	card.moved	235	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-20 09:31:31.085783+07
3057	1	card.unlocked	364	{"status":"เสร็จสิ้น"}	2026-11-23 09:15:45.005582+07
3103	1	contract.updated	4	{"companyId":5,"startedAt":"2026-11-20","expiresAt":"2026-11-23","maHours":10}	2026-11-23 14:24:09.918166+07
3179	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[13,23]}}	2026-11-24 16:44:22.309212+07
3216	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-25 15:51:33.557204+07
3258	1	card.edited	281	{"fields":["description"]}	2026-11-30 15:31:47.869365+07
3261	1	card.edited	91	{"fields":["labels"]}	2026-11-30 15:32:36.004675+07
3301	1	card.edited	22	{"fields":["priority"]}	2026-11-30 16:46:14.437011+07
2830	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 16:47:03.494501+07
2831	1	rule.created	293	{"ruleName":"เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ"}	2026-11-18 16:47:03.594707+07
2832	1	rule.updated	293	{"ruleName":"กฎทดสอบ (แก้ไขแล้ว)"}	2026-11-18 16:47:03.675746+07
2833	1	rule.updated	293	{"ruleName":"กฎทดสอบ (แก้ไขแล้ว)"}	2026-11-18 16:47:03.714947+07
2834	1	rule.updated	293	{"ruleName":"กฎทดสอบ (แก้ไขแล้ว)"}	2026-11-18 16:47:03.741792+07
2836	1	rule.created	294	{"ruleName":"เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่"}	2026-11-18 16:47:03.852988+07
2838	1	rule.deleted	294	{"ruleName":"เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่"}	2026-11-18 16:47:03.959961+07
2839	1	rule.deleted	293	{"ruleName":"กฎทดสอบ (แก้ไขแล้ว)"}	2026-11-18 16:47:03.989829+07
2840	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-18 16:47:04.067309+07
2841	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:04.096794+07
2842	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:04.131682+07
2843	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:04.160585+07
2844	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-18 16:47:04.193042+07
2845	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-18 16:47:04.225531+07
76	\N	card.moved	43	{"from":null}	2026-10-11 20:45:13.720931+07
77	\N	card.moved	43	{"from":null}	2026-10-11 20:45:19.971712+07
78	\N	card.moved	43	{"from":null}	2026-10-11 20:45:22.849873+07
79	\N	card.moved	43	{"from":null}	2026-10-11 21:42:45.058698+07
80	\N	card.moved	43	{"from":null}	2026-10-11 21:42:50.419126+07
81	\N	card.moved	43	{"from":null}	2026-10-11 22:04:48.833119+07
82	\N	card.moved	9	{"from":null}	2026-10-11 22:05:01.229575+07
83	\N	card.moved	9	{"from":null}	2026-10-11 22:05:09.298482+07
84	\N	card.moved	43	{"from":null}	2026-10-11 22:05:13.041412+07
85	\N	card.moved	9	{"from":null}	2026-10-11 22:13:01.508631+07
86	1	card.moved	9	{"from":null}	2026-10-12 08:43:05.237124+07
87	1	card.moved	9	{"from":null}	2026-10-12 08:43:11.968621+07
88	1	card.moved	42	{"from":null}	2026-10-12 08:43:15.111404+07
89	1	card.moved	42	{"from":null}	2026-10-12 08:43:28.725211+07
91	1	card.moved	43	{"from":null}	2026-10-12 08:43:35.58809+07
93	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:47:54.955049+07
94	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:47:58.47936+07
95	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:48:00.913877+07
96	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:48:03.24131+07
97	1	card.edited	41	{"fields":["priority"]}	2026-10-12 08:48:06.033073+07
98	1	card.assigned	41	{"from":null,"to":8}	2026-10-12 08:48:20.472794+07
99	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:48:27.102404+07
100	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:48:30.684088+07
101	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:48:38.5913+07
103	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:51:43.235694+07
104	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:52:37.598253+07
105	1	card.edited	41	{"fields":["labels"]}	2026-10-12 08:52:45.541534+07
106	1	card.assigned	41	{"from":8,"to":null}	2026-10-12 08:52:49.178984+07
107	1	card.edited	43	{"fields":["priority"]}	2026-10-12 09:09:10.976687+07
108	1	card.edited	43	{"fields":["labels"]}	2026-10-12 09:09:15.766552+07
109	1	card.edited	43	{"fields":["labels"]}	2026-10-12 09:09:19.180677+07
110	1	card.moved	43	{"from":null}	2026-10-12 09:34:37.224743+07
111	1	comment.created	16	{"commentId":4}	2026-10-12 09:39:53.373955+07
112	1	card.moved	43	{"from":null}	2026-10-12 09:40:22.242113+07
113	1	card.moved	43	{"from":null}	2026-10-12 09:42:47.591187+07
115	1	card.moved	43	{"from":null}	2026-10-12 09:42:52.003711+07
116	1	card.moved	43	{"from":null}	2026-10-12 09:42:54.163684+07
117	1	card.moved	43	{"from":null}	2026-10-12 09:43:05.679634+07
118	1	card.moved	43	{"from":null}	2026-10-12 09:43:08.485468+07
119	1	card.moved	43	{"from":null}	2026-10-12 09:43:14.374503+07
120	1	card.moved	43	{"from":null}	2026-10-12 09:43:28.782396+07
121	1	card.moved	43	{"from":null}	2026-10-12 09:43:31.792145+07
122	1	card.moved	43	{"from":null}	2026-10-12 09:43:40.086241+07
123	1	card.moved	43	{"from":null}	2026-10-12 09:43:45.306537+07
124	1	card.moved	43	{"from":null}	2026-10-12 09:43:53.794584+07
125	1	card.edited	43	{"fields":["priority"]}	2026-10-12 09:44:02.312499+07
126	1	card.edited	43	{"fields":["labels"]}	2026-10-12 09:44:11.342848+07
127	1	card.moved	43	{"from":null}	2026-10-12 09:44:42.076912+07
128	1	card.moved	43	{"from":null}	2026-10-12 09:44:49.661872+07
129	1	card.moved	43	{"from":null}	2026-10-12 09:44:53.954065+07
130	1	card.moved	43	{"from":null}	2026-10-12 09:45:10.003171+07
131	1	card.moved	41	{"from":null}	2026-10-12 09:45:37.95347+07
132	1	card.moved	43	{"from":null}	2026-10-12 10:02:42.487151+07
133	1	card.moved	43	{"from":null}	2026-10-12 10:02:45.478358+07
2846	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-18 16:47:04.242687+07
135	1	card.moved	43	{"from":null}	2026-10-12 10:03:02.676484+07
136	1	card.moved	43	{"from":null}	2026-10-12 10:03:08.906435+07
137	1	card.moved	43	{"from":null}	2026-10-12 10:03:14.899495+07
138	1	card.moved	43	{"from":null}	2026-10-12 10:03:18.341328+07
139	1	card.moved	40	{"from":null}	2026-10-12 10:11:49.058159+07
140	1	card.moved	16	{"from":null}	2026-10-12 10:14:35.566358+07
141	1	card.edited	42	{"fields":["priority"]}	2026-10-12 10:15:52.79882+07
142	1	card.moved	39	{"from":null}	2026-10-12 10:33:02.546703+07
143	1	card.moved	39	{"from":null}	2026-10-12 10:33:08.747347+07
144	1	card.moved	43	{"from":null}	2026-10-12 10:33:12.699864+07
145	1	card.moved	42	{"from":null}	2026-10-12 10:34:50.420031+07
146	1	card.moved	40	{"from":null}	2026-10-12 10:34:59.886989+07
147	1	card.moved	43	{"from":null}	2026-10-12 11:08:21.223567+07
148	1	card.moved	43	{"from":null}	2026-10-12 11:08:23.546256+07
149	1	card.moved	42	{"from":null}	2026-10-12 11:12:14.67638+07
150	1	card.moved	42	{"from":null}	2026-10-12 11:12:17.430825+07
151	1	card.moved	42	{"from":null}	2026-10-12 11:12:21.600722+07
152	1	card.moved	40	{"from":null}	2026-10-12 11:21:39.250089+07
153	1	card.moved	41	{"from":null}	2026-10-12 11:21:48.640901+07
154	1	card.moved	40	{"from":null}	2026-10-12 11:42:46.70332+07
155	1	card.moved	40	{"from":null}	2026-10-12 11:53:11.131597+07
156	1	card.moved	40	{"from":null}	2026-10-12 12:44:26.646521+07
157	1	card.edited	41	{"fields":["labels"]}	2026-10-12 13:49:51.427152+07
158	1	card.edited	41	{"fields":["labels"]}	2026-10-12 13:49:55.662834+07
159	2	card.created	78	{"title":"ฟๆหไกำพดะัีร"}	2026-10-12 14:29:24.763086+07
160	1	card.moved	78	{"from":null}	2026-10-12 14:29:54.58496+07
161	1	card.moved	40	{"from":null}	2026-10-12 15:37:00.800322+07
162	1	card.moved	41	{"from":null}	2026-10-12 15:49:01.307862+07
163	1	card.moved	78	{"from":null}	2026-10-12 15:49:58.960609+07
164	1	card.moved	78	{"from":null}	2026-10-12 16:16:10.394724+07
165	1	card.moved	78	{"from":null}	2026-10-12 16:16:12.843272+07
166	1	card.moved	78	{"from":null}	2026-10-12 16:16:16.771772+07
167	1	card.moved	78	{"from":null}	2026-10-12 16:16:20.658313+07
168	1	card.moved	40	{"from":null}	2026-10-12 16:16:26.695224+07
169	1	card.moved	38	{"from":null}	2026-10-12 16:16:46.746016+07
170	1	card.moved	38	{"from":null}	2026-10-12 16:16:51.95272+07
171	1	card.moved	37	{"from":null}	2026-10-12 16:16:58.544428+07
172	1	card.deleted	5	{"title":"fffff"}	2026-10-12 16:41:08.551909+07
173	1	card.deleted	6	{"title":"error"}	2026-10-12 16:46:37.303058+07
174	1	card.restored	5	{"title":"fffff"}	2026-10-12 16:56:29.786405+07
175	1	card.restored	6	{"title":"error"}	2026-10-12 16:56:31.845954+07
176	1	card.deleted	5	{"title":"fffff"}	2026-10-13 09:50:54.853817+07
177	1	card.moved	40	{"from":null}	2026-10-13 15:44:32.451665+07
178	1	card.moved	40	{"from":null}	2026-10-13 15:44:34.466018+07
179	1	card.edited	38	{"fields":["labels"]}	2026-10-13 17:17:16.657896+07
180	1	card.edited	38	{"fields":["labels"]}	2026-10-13 17:17:21.34352+07
181	1	card.edited	38	{"fields":["labels"]}	2026-10-13 17:17:24.640474+07
182	1	card.edited	38	{"fields":["labels"]}	2026-10-13 17:17:26.988492+07
183	1	card.edited	37	{"fields":["priority"]}	2026-10-13 17:38:07.590355+07
184	1	card.edited	4	{"fields":["priority"]}	2026-10-13 17:58:57.585735+07
185	1	card.edited	4	{"fields":["labels"]}	2026-10-13 18:03:46.844767+07
186	1	card.edited	4	{"fields":["labels"]}	2026-10-13 18:03:54.379656+07
187	1	card.edited	4	{"fields":["labels"]}	2026-10-13 18:03:58.356313+07
188	1	card.edited	4	{"fields":["labels"]}	2026-10-13 18:04:02.723619+07
189	1	card.edited	38	{"fields":["description"]}	2026-10-13 19:09:18.220542+07
190	1	card.edited	6	{"fields":["priority"]}	2026-10-13 20:20:13.291419+07
191	1	card.edited	37	{"fields":["description"]}	2026-10-13 20:33:59.000981+07
192	1	card.moved	4	{"from":null}	2026-10-13 20:36:22.004681+07
193	1	card.moved	40	{"from":null}	2026-10-13 21:18:28.215688+07
194	1	card.moved	10	{"from":null}	2026-10-13 22:06:05.294727+07
195	1	card.moved	10	{"from":null}	2026-10-13 22:06:08.754344+07
196	1	card.moved	10	{"from":null}	2026-10-13 22:06:15.538068+07
2847	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-18 16:47:04.271409+07
2998	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 09:54:27.561098+07
199	1	card.moved	10	{"from":null}	2026-10-13 22:16:48.867766+07
200	1	card.moved	10	{"from":null}	2026-10-13 22:16:54.616996+07
201	1	card.edited	40	{"fields":["priority"]}	2026-10-13 22:39:36.823375+07
202	1	card.edited	40	{"fields":["labels"]}	2026-10-13 22:40:39.869093+07
203	1	card.edited	38	{"fields":["priority"]}	2026-10-13 23:05:39.449648+07
204	1	card.moved	10	{"from":null}	2026-10-13 23:34:39.973132+07
205	1	card.moved	10	{"from":null}	2026-10-13 23:34:46.207348+07
3259	1	card.edited	91	{"fields":["priority"]}	2026-11-30 15:32:20.873481+07
209	1	card.moved	10	{"from":null}	2026-10-13 23:34:54.589853+07
210	1	card.moved	10	{"from":null}	2026-10-13 23:34:57.25992+07
211	2	card.created	79	{"title":"เทส"}	2026-10-13 23:48:43.398945+07
212	2	card.created	80	{"title":"ทดสอบ1234567899"}	2026-10-13 23:58:09.60629+07
213	1	card.edited	80	{"fields":["priority"]}	2026-10-14 00:02:27.648061+07
214	1	card.edited	4	{"fields":["priority"]}	2026-10-14 00:02:32.454125+07
215	2	card.created	81	{"title":"123456"}	2026-10-14 05:59:54.976067+07
216	1	card.assigned	81	{"from":null,"to":8}	2026-10-14 06:07:29.655287+07
217	1	card.moved	37	{"from":null}	2026-10-14 06:47:06.668884+07
218	1	card.moved	37	{"from":null}	2026-10-14 08:02:44.485246+07
219	1	card.moved	37	{"from":null}	2026-10-14 08:03:04.245954+07
220	1	card.moved	40	{"from":null}	2026-10-14 08:06:29.826744+07
221	1	card.moved	81	{"from":null}	2026-10-14 08:06:54.324014+07
2848	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-18 16:47:04.299385+07
2849	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-18 16:47:04.332371+07
2850	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-18 16:47:04.364172+07
225	1	card.moved	10	{"from":null}	2026-10-14 08:07:49.431446+07
2851	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-18 16:47:04.394159+07
228	1	card.moved	10	{"from":null}	2026-10-14 08:07:54.620046+07
229	1	card.moved	10	{"from":null}	2026-10-14 08:07:56.72452+07
234	1	card.moved	10	{"from":null}	2026-10-14 08:08:08.63022+07
235	1	card.restored	5	{"title":"fffff"}	2026-10-14 08:08:19.528248+07
236	1	card.deleted	81	{"title":"123456"}	2026-10-14 08:08:34.736149+07
237	1	card.restored	81	{"title":"123456"}	2026-10-14 08:08:38.846106+07
238	1	card.moved	40	{"from":null}	2026-10-14 08:09:56.643779+07
239	1	card.moved	37	{"from":null}	2026-10-14 08:32:27.039453+07
240	1	card.moved	10	{"from":null}	2026-10-14 08:33:23.489615+07
241	1	card.moved	10	{"from":null}	2026-10-14 08:33:34.877544+07
242	1	card.moved	10	{"from":null}	2026-10-14 08:33:39.974548+07
243	1	card.moved	10	{"from":null}	2026-10-14 08:33:52.903946+07
244	1	card.moved	10	{"from":null}	2026-10-14 08:34:14.721242+07
245	1	card.moved	41	{"from":null}	2026-10-14 08:35:09.769465+07
246	1	card.moved	10	{"from":null}	2026-10-14 08:41:49.313336+07
247	1	card.moved	10	{"from":null}	2026-10-14 08:41:55.078984+07
248	1	card.moved	4	{"from":null}	2026-10-14 08:41:57.39214+07
249	1	card.moved	10	{"from":null}	2026-10-14 08:41:59.837005+07
250	1	card.moved	4	{"from":null}	2026-10-14 08:42:02.667219+07
251	1	card.moved	10	{"from":null}	2026-10-14 08:42:04.5071+07
253	1	card.moved	10	{"from":null}	2026-10-14 08:42:08.137332+07
254	1	card.moved	4	{"from":null}	2026-10-14 08:42:11.930607+07
255	1	card.moved	4	{"from":null}	2026-10-14 08:42:15.451688+07
256	1	card.moved	10	{"from":null}	2026-10-14 08:46:05.943462+07
257	1	card.moved	10	{"from":null}	2026-10-14 08:49:18.26541+07
258	1	card.moved	10	{"from":null}	2026-10-14 08:49:58.551779+07
259	1	card.moved	10	{"from":null}	2026-10-14 08:50:03.05829+07
260	1	card.moved	10	{"from":null}	2026-10-14 08:50:27.462834+07
261	1	card.moved	10	{"from":null}	2026-10-14 08:50:32.948135+07
262	1	card.moved	10	{"from":null}	2026-10-14 08:50:48.808894+07
263	1	card.moved	10	{"from":null}	2026-10-14 08:50:56.046304+07
264	1	card.moved	39	{"from":null}	2026-10-14 08:51:30.619603+07
265	1	card.moved	10	{"from":null}	2026-10-14 08:51:41.63542+07
266	1	card.moved	41	{"from":null}	2026-10-14 08:53:58.51382+07
267	1	card.moved	39	{"from":null}	2026-10-14 08:59:26.471429+07
268	1	card.moved	39	{"from":null}	2026-10-14 08:59:39.27092+07
269	1	card.moved	37	{"from":null}	2026-10-14 09:02:59.696426+07
270	1	card.moved	40	{"from":null}	2026-10-14 09:03:05.077702+07
271	1	card.moved	42	{"from":null}	2026-10-14 09:03:08.489241+07
272	1	card.moved	37	{"from":null}	2026-10-14 09:03:13.88085+07
273	1	card.moved	16	{"from":null}	2026-10-14 09:03:24.422759+07
274	1	card.moved	42	{"from":null}	2026-10-14 09:03:48.351542+07
275	1	card.moved	37	{"from":null}	2026-10-14 09:05:32.25153+07
276	1	card.moved	81	{"from":null}	2026-10-14 09:05:34.40559+07
277	1	card.moved	81	{"from":null}	2026-10-14 09:05:39.717282+07
278	1	card.moved	39	{"from":null}	2026-10-14 09:05:49.997488+07
279	1	card.moved	78	{"from":null}	2026-10-14 09:05:59.866434+07
280	1	card.moved	79	{"from":null}	2026-10-14 09:06:08.300395+07
281	1	card.moved	81	{"from":null}	2026-10-14 09:09:31.719311+07
282	1	card.moved	43	{"from":null}	2026-10-14 09:09:35.6701+07
283	1	card.moved	41	{"from":null}	2026-10-14 09:09:40.963559+07
284	1	card.moved	41	{"from":null}	2026-10-14 09:12:41.733813+07
285	1	card.moved	10	{"from":null}	2026-10-14 09:12:56.448856+07
286	1	card.moved	41	{"from":null}	2026-10-14 09:14:58.472093+07
287	1	card.moved	41	{"from":null}	2026-10-14 09:15:05.000845+07
288	1	card.moved	78	{"from":null}	2026-10-14 09:15:12.75931+07
289	1	card.moved	40	{"from":null}	2026-10-14 09:15:19.647038+07
290	1	card.moved	43	{"from":null}	2026-10-14 09:21:26.508313+07
2852	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-18 16:47:04.416718+07
2853	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-18 16:47:04.440075+07
293	1	card.moved	81	{"from":null}	2026-10-14 09:28:22.329658+07
294	1	card.moved	4	{"from":null}	2026-10-14 09:28:56.270539+07
295	1	card.moved	42	{"from":null}	2026-10-14 09:29:04.727404+07
296	1	card.moved	41	{"from":null}	2026-10-14 09:29:12.726406+07
297	1	card.moved	41	{"from":null}	2026-10-14 09:29:19.030666+07
299	1	card.moved	40	{"from":null}	2026-10-14 09:30:52.156719+07
300	1	card.moved	80	{"from":null}	2026-10-14 09:31:17.979761+07
301	1	card.moved	79	{"from":null}	2026-10-14 09:31:28.322874+07
302	1	card.moved	78	{"from":null}	2026-10-14 09:36:48.507515+07
303	1	card.moved	42	{"from":null}	2026-10-14 09:36:53.329709+07
304	1	card.moved	42	{"from":null}	2026-10-14 09:37:08.365754+07
305	1	card.moved	42	{"from":null}	2026-10-14 09:37:11.775738+07
306	1	card.moved	42	{"from":null}	2026-10-14 09:37:18.680773+07
307	1	card.assigned	43	{"from":null,"to":8}	2026-10-14 09:39:36.806046+07
308	1	card.assigned	80	{"from":null,"to":8}	2026-10-14 09:39:40.451163+07
309	1	card.assigned	4	{"from":null,"to":8}	2026-10-14 09:39:43.348575+07
310	1	card.assigned	35	{"from":null,"to":8}	2026-10-14 09:39:46.58999+07
311	1	card.assigned	33	{"from":null,"to":8}	2026-10-14 09:39:50.635278+07
312	1	card.assigned	32	{"from":null,"to":8}	2026-10-14 09:39:53.501646+07
313	1	card.assigned	31	{"from":null,"to":8}	2026-10-14 09:39:56.060428+07
314	1	card.assigned	5	{"from":null,"to":8}	2026-10-14 09:40:01.045525+07
315	1	card.assigned	10	{"from":null,"to":8}	2026-10-14 09:40:08.124458+07
316	1	card.assigned	29	{"from":null,"to":8}	2026-10-14 09:40:12.382+07
317	1	card.assigned	13	{"from":null,"to":8}	2026-10-14 09:40:17.43995+07
318	1	card.moved	4	{"from":null}	2026-10-14 09:42:20.124232+07
319	1	card.moved	4	{"from":null}	2026-10-14 09:42:24.509242+07
320	1	card.moved	42	{"from":null}	2026-10-14 09:44:20.053656+07
321	1	card.moved	39	{"from":null}	2026-10-14 09:46:31.649013+07
322	1	card.moved	39	{"from":null}	2026-10-14 09:46:41.501378+07
324	1	card.moved	79	{"from":null}	2026-10-14 09:56:55.822691+07
325	1	card.moved	78	{"from":null}	2026-10-14 09:56:57.535357+07
326	1	card.moved	38	{"from":null}	2026-10-14 10:35:09.088304+07
327	1	card.moved	78	{"from":null}	2026-10-14 10:36:35.763121+07
328	1	card.moved	78	{"from":null}	2026-10-14 10:36:41.09905+07
329	1	card.moved	4	{"from":null}	2026-10-14 10:36:42.462248+07
330	1	card.moved	78	{"from":null}	2026-10-14 10:37:09.005671+07
331	1	card.moved	78	{"from":null}	2026-10-14 10:37:17.087037+07
332	1	card.moved	39	{"from":null}	2026-10-14 10:44:12.925592+07
333	1	card.created	82	{"title":"asdfghjkl;"}	2026-10-14 10:50:50.859557+07
334	1	card.moved	37	{"from":null}	2026-10-14 10:59:04.813516+07
335	1	card.moved	37	{"from":null}	2026-10-14 10:59:08.443572+07
336	1	card.created	83	{"title":"ดเะั้ี่รานสยว"}	2026-10-14 11:00:18.156979+07
337	1	card.moved	41	{"from":null}	2026-10-14 11:10:17.663262+07
338	1	card.moved	41	{"from":null}	2026-10-14 11:10:20.221987+07
339	1	card.moved	41	{"from":null}	2026-10-14 11:10:24.198302+07
340	1	card.moved	37	{"from":null}	2026-10-14 11:10:28.779896+07
341	1	card.moved	80	{"from":null}	2026-10-14 11:10:31.05724+07
342	1	card.moved	80	{"from":null}	2026-10-14 11:10:33.420609+07
343	1	card.moved	79	{"from":null}	2026-10-14 11:10:35.294212+07
344	1	card.moved	37	{"from":null}	2026-10-14 11:10:37.762747+07
345	1	card.moved	81	{"from":null}	2026-10-14 11:10:51.163823+07
346	1	card.moved	81	{"from":null}	2026-10-14 11:10:53.451587+07
347	1	card.moved	81	{"from":null}	2026-10-14 11:10:56.846902+07
348	1	card.moved	34	{"from":null}	2026-10-14 11:11:06.354642+07
349	1	card.moved	34	{"from":null}	2026-10-14 11:11:09.69198+07
350	1	card.moved	41	{"from":null}	2026-10-14 11:11:23.94976+07
351	1	card.moved	80	{"from":null}	2026-10-14 11:33:01.771345+07
353	1	card.moved	41	{"from":null}	2026-10-14 11:33:14.252054+07
354	1	card.moved	39	{"from":null}	2026-10-14 11:33:17.994561+07
355	1	card.moved	37	{"from":null}	2026-10-14 11:34:11.410161+07
356	1	card.moved	39	{"from":null}	2026-10-14 11:34:12.936354+07
357	1	card.moved	41	{"from":null}	2026-10-14 11:34:14.546556+07
358	1	card.moved	37	{"from":null}	2026-10-14 11:34:16.293127+07
359	1	card.moved	79	{"from":null}	2026-10-14 11:34:20.537893+07
360	1	card.moved	36	{"from":null}	2026-10-14 11:34:23.935972+07
361	1	card.moved	79	{"from":null}	2026-10-14 11:56:47.425445+07
362	1	card.moved	79	{"from":null}	2026-10-14 11:56:50.659076+07
363	1	card.moved	38	{"from":null}	2026-10-14 11:56:57.55047+07
364	1	card.moved	80	{"from":null}	2026-10-14 13:00:52.10358+07
365	1	card.moved	79	{"from":null}	2026-10-14 13:00:57.857747+07
366	1	card.moved	38	{"from":null}	2026-10-14 13:00:59.214102+07
367	1	card.moved	36	{"from":null}	2026-10-14 13:01:00.384443+07
368	1	card.moved	36	{"from":null}	2026-10-14 13:01:09.829549+07
369	1	card.moved	34	{"from":null}	2026-10-14 13:01:14.110555+07
1787	13	card.edited	235	{"fields":["taskType"]}	2026-11-09 10:25:35.303577+07
370	1	card.moved	40	{"from":null}	2026-10-14 13:01:17.116442+07
371	1	card.moved	40	{"from":null}	2026-10-14 15:13:30.185282+07
372	1	card.moved	34	{"from":null}	2026-10-14 15:13:31.740605+07
373	1	card.moved	36	{"from":null}	2026-10-14 15:13:33.374381+07
374	1	card.moved	40	{"from":null}	2026-10-14 15:13:34.865052+07
375	1	card.moved	34	{"from":null}	2026-10-14 15:13:51.916751+07
376	1	card.moved	39	{"from":null}	2026-10-14 15:13:59.108164+07
377	1	card.moved	83	{"from":null}	2026-10-14 16:17:37.244908+07
2854	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-18 16:47:04.470437+07
2855	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 16:47:05.129239+07
2856	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-18 16:47:05.189745+07
2857	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:05.219379+07
2858	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:05.253448+07
2999	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 09:54:37.177175+07
3058	1	card.moved	364	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-23 09:15:46.363611+07
389	1	card.moved	83	{"from":null}	2026-10-14 16:17:55.371407+07
391	1	card.moved	34	{"from":null}	2026-10-15 08:05:18.05847+07
392	1	card.moved	39	{"from":null}	2026-10-15 08:05:22.03634+07
393	1	card.moved	40	{"from":null}	2026-10-15 08:05:26.320843+07
394	1	card.moved	41	{"from":null}	2026-10-15 08:05:34.38561+07
395	1	card.moved	80	{"from":null}	2026-10-15 08:09:14.579216+07
396	1	card.moved	40	{"from":null}	2026-10-15 09:06:50.34795+07
397	1	card.moved	36	{"from":null}	2026-10-15 09:06:51.621798+07
398	1	card.deleted	4	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-15 09:25:30.930814+07
399	1	card.moved	43	{"from":null}	2026-10-15 11:24:34.133092+07
400	1	card.moved	79	{"from":null}	2026-10-15 11:25:12.816674+07
401	1	card.moved	79	{"from":null}	2026-10-15 11:25:20.768987+07
402	1	card.moved	41	{"from":null}	2026-10-15 11:25:22.596992+07
403	1	card.moved	43	{"from":null}	2026-10-15 11:27:00.232958+07
404	1	card.moved	40	{"from":null}	2026-10-15 11:28:10.357669+07
405	1	card.moved	34	{"from":null}	2026-10-15 11:28:23.019553+07
406	1	card.moved	39	{"from":null}	2026-10-15 11:28:24.556798+07
407	1	card.moved	39	{"from":null}	2026-10-15 11:32:12.704588+07
408	1	card.moved	79	{"from":null}	2026-10-15 11:32:15.151767+07
410	1	card.moved	78	{"from":null}	2026-10-15 11:32:57.225065+07
411	1	card.moved	78	{"from":null}	2026-10-15 11:33:07.686631+07
412	1	card.moved	41	{"from":null}	2026-10-15 12:49:15.864927+07
413	1	card.moved	41	{"from":null}	2026-10-15 12:49:18.152052+07
414	1	card.moved	41	{"from":null}	2026-10-15 12:49:20.172553+07
415	1	card.edited	80	{"fields":["description"]}	2026-10-15 13:03:40.309081+07
416	1	card.edited	80	{"fields":["description"]}	2026-10-15 13:05:00.017681+07
417	1	card.edited	80	{"fields":["title"]}	2026-10-15 13:06:03.549232+07
418	1	card.edited	80	{"fields":["title"]}	2026-10-15 13:06:08.571299+07
419	1	card.edited	80	{"fields":["priority"]}	2026-10-15 13:06:39.843263+07
420	1	card.edited	80	{"fields":["priority"]}	2026-10-15 13:06:43.551197+07
421	1	card.moved	78	{"from":null}	2026-10-15 13:13:34.722932+07
422	1	card.edited	80	{"fields":["title"]}	2026-10-15 13:14:13.071615+07
423	1	card.edited	83	{"fields":["title"]}	2026-10-15 13:30:26.709173+07
424	1	card.edited	83	{"fields":["description"]}	2026-10-15 13:30:34.225615+07
425	1	card.edited	83	{"fields":["priority"]}	2026-10-15 13:30:45.584718+07
426	1	card.edited	83	{"fields":["priority"]}	2026-10-15 13:30:51.602766+07
427	1	card.assigned	83	{"from":null,"to":11}	2026-10-15 13:31:02.621258+07
428	1	card.edited	83	{"fields":["priority"]}	2026-10-15 13:31:05.839713+07
429	1	card.moved	81	{"from":null}	2026-10-15 13:57:22.694291+07
430	1	card.moved	81	{"from":null}	2026-10-15 13:57:37.867501+07
432	1	card.moved	81	{"from":null}	2026-10-15 13:57:57.576817+07
433	1	card.moved	81	{"from":null}	2026-10-15 13:58:53.895522+07
434	1	card.moved	79	{"from":null}	2026-10-15 14:30:20.101452+07
435	1	card.moved	78	{"from":null}	2026-10-15 14:30:38.918916+07
436	1	card.moved	80	{"from":null}	2026-10-15 14:30:44.374924+07
437	1	card.moved	81	{"from":null}	2026-10-15 14:33:48.510693+07
438	1	card.moved	42	{"from":null}	2026-10-15 14:44:07.330709+07
439	1	card.moved	81	{"from":null}	2026-10-15 14:45:17.584427+07
440	1	card.moved	81	{"from":null}	2026-10-15 14:45:20.743211+07
441	1	card.moved	38	{"from":null}	2026-10-15 14:55:39.757336+07
442	1	card.moved	81	{"from":null}	2026-10-15 15:01:19.311171+07
443	2	card.created	84	{"title":"test"}	2026-10-15 15:10:31.410846+07
444	1	card.assigned	84	{"from":11,"to":null}	2026-10-15 15:12:43.767586+07
445	1	card.assigned	84	{"from":null,"to":8}	2026-10-15 15:12:46.720427+07
446	1	card.edited	84	{"fields":["priority"]}	2026-10-15 15:13:10.848093+07
447	1	card.edited	84	{"fields":["priority"]}	2026-10-15 15:14:09.300782+07
448	1	card.assigned	84	{"from":8,"to":null}	2026-10-15 15:14:58.429952+07
1867	1	app.period	4	\N	2026-11-12 14:06:27.801039+07
449	1	card.assigned	84	{"from":null,"to":8}	2026-10-15 15:15:01.067941+07
450	1	card.assigned	84	{"from":8,"to":null}	2026-10-15 15:15:08.570757+07
451	1	card.assigned	84	{"from":null,"to":8}	2026-10-15 15:15:11.117255+07
452	1	card.assigned	84	{"from":8,"to":null}	2026-10-15 15:15:20.055276+07
453	1	card.assigned	84	{"from":null,"to":8}	2026-10-15 15:15:23.150232+07
454	1	card.assigned	79	{"from":null,"to":8}	2026-10-15 15:15:34.224715+07
455	1	card.edited	79	{"fields":["priority"]}	2026-10-15 15:16:11.988471+07
456	1	card.assigned	79	{"from":8,"to":null}	2026-10-15 15:16:15.673711+07
457	1	card.edited	79	{"fields":["priority"]}	2026-10-15 15:16:18.679257+07
458	1	card.edited	79	{"fields":["priority"]}	2026-10-15 15:16:22.189517+07
459	1	card.assigned	79	{"from":null,"to":8}	2026-10-15 15:16:25.053597+07
460	1	card.edited	5	{"fields":["priority"]}	2026-10-15 15:29:33.416995+07
461	1	card.edited	5	{"fields":["priority"]}	2026-10-15 15:29:41.809636+07
462	1	card.edited	7	{"fields":["priority"]}	2026-10-15 15:29:57.48708+07
463	1	card.edited	12	{"fields":["priority"]}	2026-10-15 15:30:38.634341+07
464	1	card.assigned	12	{"from":null,"to":8}	2026-10-15 15:30:42.324835+07
465	1	card.edited	11	{"fields":["priority"]}	2026-10-15 15:31:07.916118+07
466	1	card.edited	5	{"fields":["priority"]}	2026-10-15 15:53:41.788375+07
467	1	card.assigned	6	{"from":null,"to":8}	2026-10-15 15:53:53.198422+07
468	1	card.moved	42	{"from":null}	2026-10-15 15:59:09.198521+07
469	1	card.moved	39	{"from":null}	2026-10-15 15:59:13.587322+07
470	1	card.moved	38	{"from":null}	2026-10-15 15:59:27.539125+07
471	1	card.moved	84	{"from":null}	2026-10-15 16:00:42.632355+07
472	1	card.edited	80	{"fields":["priority"]}	2026-10-15 16:01:43.57511+07
473	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:01:49.507044+07
474	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:02:04.892284+07
475	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:02:23.737097+07
476	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:02:47.522847+07
477	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:03:05.221236+07
478	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:03:10.136774+07
479	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:03:15.684667+07
480	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:03:20.156243+07
481	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:04:00.467681+07
482	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:04:42.075497+07
483	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:04:47.579015+07
484	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:04:53.604219+07
485	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:04:57.815772+07
486	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:05:02.398519+07
487	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:05:07.385436+07
488	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:07:15.127209+07
489	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:07:51.673337+07
490	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:07:55.843865+07
491	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:08:52.517824+07
492	1	card.edited	84	{"fields":["priority"]}	2026-10-15 16:11:27.763885+07
493	1	card.moved	42	{"from":null}	2026-10-15 16:11:40.109632+07
494	1	card.moved	39	{"from":null}	2026-10-15 16:13:48.054998+07
495	1	card.moved	42	{"from":null}	2026-10-15 16:13:50.013017+07
496	1	card.moved	81	{"from":null}	2026-10-15 16:13:52.762035+07
497	1	card.assigned	42	{"from":null,"to":8}	2026-10-15 16:13:54.714188+07
498	1	card.moved	42	{"from":null}	2026-10-15 16:13:54.787768+07
2859	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:05.291253+07
500	1	card.moved	80	{"from":null}	2026-10-15 16:14:00.225397+07
501	1	card.moved	39	{"from":null}	2026-10-15 16:14:13.441+07
502	1	card.moved	42	{"from":null}	2026-10-15 16:15:50.588274+07
504	1	card.moved	82	{"from":null}	2026-10-15 16:19:32.761475+07
505	1	card.moved	80	{"from":null}	2026-10-15 16:19:44.598398+07
506	1	card.moved	81	{"from":null}	2026-10-15 16:21:08.505604+07
507	1	card.moved	81	{"from":null}	2026-10-15 16:21:12.167023+07
508	1	card.moved	81	{"from":null}	2026-10-15 16:21:31.819383+07
509	1	card.moved	80	{"from":null}	2026-10-15 16:21:56.177618+07
510	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:22:10.804032+07
511	1	card.edited	83	{"fields":["priority"]}	2026-10-15 16:22:36.189191+07
512	1	card.edited	81	{"fields":["priority"]}	2026-10-15 16:23:15.100646+07
513	1	card.edited	81	{"fields":["priority"]}	2026-10-15 16:23:35.220028+07
514	1	card.moved	83	{"from":null}	2026-10-15 16:25:29.762242+07
515	1	card.moved	83	{"from":null}	2026-10-15 16:25:32.245827+07
517	1	card.moved	83	{"from":null}	2026-10-15 16:25:36.345048+07
519	1	card.moved	82	{"from":null}	2026-10-15 16:25:44.91348+07
520	1	card.moved	84	{"from":null}	2026-10-15 16:25:46.744235+07
521	1	card.edited	35	{"fields":["description"]}	2026-10-15 16:32:20.037578+07
522	1	card.moved	42	{"from":null}	2026-10-15 16:36:01.054242+07
523	1	card.moved	84	{"from":null}	2026-10-15 16:36:03.072783+07
524	1	card.moved	38	{"from":null}	2026-10-15 16:36:21.195193+07
525	1	card.moved	42	{"from":null}	2026-10-15 16:36:23.801941+07
526	1	card.moved	83	{"from":null}	2026-10-15 16:36:30.151853+07
527	1	card.moved	42	{"from":null}	2026-10-15 16:37:03.10251+07
528	1	card.moved	37	{"from":null}	2026-10-15 16:37:14.529599+07
529	1	card.moved	35	{"from":null}	2026-10-15 16:48:06.491322+07
530	1	card.moved	39	{"from":null}	2026-10-15 16:48:08.202787+07
531	1	card.moved	82	{"from":null}	2026-10-15 16:48:10.03906+07
532	1	card.moved	33	{"from":null}	2026-10-15 16:49:03.833606+07
533	1	card.moved	35	{"from":null}	2026-10-15 16:49:06.452862+07
534	1	card.moved	81	{"from":null}	2026-10-15 16:49:08.667086+07
535	1	card.moved	84	{"from":null}	2026-10-15 16:49:10.318407+07
536	1	card.deleted	32	{"title":"ทดสอบ"}	2026-10-15 16:51:33.556581+07
537	1	card.created	85	{"title":"aQSWDEFRGTYHJUKIOL;P0'[-"}	2026-10-15 16:52:03.511691+07
538	1	card.restored	32	{"title":"ทดสอบ"}	2026-10-15 16:52:12.085337+07
539	1	card.edited	85	{"fields":["labels"]}	2026-10-15 16:56:26.495983+07
540	1	card.edited	85	{"fields":["labels"]}	2026-10-15 16:56:29.794825+07
541	1	card.moved	85	{"from":null}	2026-10-15 16:58:40.677411+07
542	1	card.moved	82	{"from":null}	2026-10-15 20:18:28.086749+07
543	1	card.moved	85	{"from":null}	2026-10-15 20:28:42.543646+07
544	1	card.moved	85	{"from":null}	2026-10-15 20:29:43.587374+07
545	1	card.moved	85	{"from":null}	2026-10-15 20:29:46.700523+07
546	1	card.moved	85	{"from":null}	2026-10-15 20:29:49.552636+07
547	1	card.moved	32	{"from":null}	2026-10-15 21:43:48.250411+07
548	1	card.edited	85	{"fields":["title"]}	2026-10-15 21:52:25.186445+07
549	1	card.edited	85	{"fields":["title"]}	2026-10-15 21:52:39.395549+07
550	1	card.deleted	85	{"title":"สส"}	2026-10-15 21:52:56.588328+07
551	1	card.restored	85	{"title":"สส"}	2026-10-15 21:53:36.036992+07
552	1	card.restored	4	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-15 21:53:38.195656+07
553	1	card.moved	31	{"from":null}	2026-10-15 22:00:44.374197+07
554	1	card.moved	31	{"from":null}	2026-10-15 22:00:48.03137+07
555	1	card.moved	31	{"from":null}	2026-10-15 22:01:17.266251+07
556	1	card.moved	30	{"from":null}	2026-10-15 22:03:44.995219+07
557	1	card.moved	29	{"from":null}	2026-10-15 22:06:40.330156+07
558	1	card.moved	82	{"from":null}	2026-10-15 22:08:16.010459+07
2860	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-18 16:47:05.312305+07
560	1	card.moved	82	{"from":null}	2026-10-15 22:08:20.020632+07
561	1	card.deleted	4	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-15 22:40:44.678036+07
562	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:27:43.099308+07
563	1	card.assigned	85	{"from":8,"to":null}	2026-10-15 23:27:46.863165+07
564	1	card.assigned	85	{"from":null,"to":11}	2026-10-15 23:27:50.762775+07
565	1	card.edited	85	{"fields":["title"]}	2026-10-15 23:31:37.368007+07
566	1	card.moved	81	{"from":null}	2026-10-15 23:40:57.9054+07
567	1	card.edited	85	{"fields":["title"]}	2026-10-15 23:44:35.44637+07
568	1	card.edited	85	{"fields":["description"]}	2026-10-15 23:44:43.240482+07
569	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:46:17.67498+07
570	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:46:25.436937+07
571	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:46:30.38984+07
572	1	card.edited	84	{"fields":["priority"]}	2026-10-15 23:46:35.847784+07
573	1	card.assigned	85	{"from":11,"to":null}	2026-10-15 23:46:39.823771+07
574	1	card.assigned	85	{"from":null,"to":8}	2026-10-15 23:46:43.921085+07
575	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:48:52.534634+07
576	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:49:03.030865+07
577	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:50:58.306436+07
578	1	card.edited	85	{"fields":["labels"]}	2026-10-15 23:51:13.594481+07
579	1	card.edited	85	{"fields":["labels"]}	2026-10-15 23:51:16.458077+07
580	1	card.edited	85	{"fields":["priority"]}	2026-10-15 23:51:20.994572+07
581	1	card.assigned	85	{"from":8,"to":null}	2026-10-15 23:52:26.455597+07
582	1	card.assigned	85	{"from":null,"to":8}	2026-10-15 23:52:29.523747+07
583	1	card.assigned	85	{"from":8,"to":null}	2026-10-15 23:52:31.759276+07
584	1	card.assigned	85	{"from":null,"to":11}	2026-10-15 23:52:34.815316+07
585	1	card.edited	84	{"fields":["priority"]}	2026-10-16 00:13:06.251488+07
586	1	card.edited	84	{"fields":["priority"]}	2026-10-16 00:13:13.089967+07
587	1	card.assigned	84	{"from":8,"to":null}	2026-10-16 00:13:15.563501+07
588	1	card.assigned	84	{"from":null,"to":11}	2026-10-16 00:13:18.671079+07
589	1	card.moved	81	{"from":null}	2026-10-16 00:22:55.330455+07
590	1	card.moved	80	{"from":null}	2026-10-16 00:22:58.997172+07
591	1	card.moved	78	{"from":null}	2026-10-16 00:23:05.657122+07
592	1	card.moved	43	{"from":null}	2026-10-16 00:23:14.257911+07
593	1	card.moved	41	{"from":null}	2026-10-16 00:23:18.469274+07
594	1	card.moved	42	{"from":"Todo","to":"Doing"}	2026-10-16 01:14:53.977619+07
2861	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-18 16:47:05.3488+07
598	1	card.moved	85	{"from":"Backlog","to":"Todo"}	2026-10-16 07:58:22.627897+07
599	1	card.moved	85	{"from":"Backlog","to":"Doing"}	2026-10-16 07:58:24.437014+07
600	1	card.edited	84	{"fields":["priority"]}	2026-10-16 07:58:26.968712+07
601	1	card.edited	84	{"fields":["priority"]}	2026-10-16 07:58:32.850002+07
602	1	card.edited	84	{"fields":["priority"]}	2026-10-16 07:58:35.041641+07
603	1	card.edited	84	{"fields":["priority"]}	2026-10-16 07:58:44.965171+07
604	2	card.created	86	{"title":"ทดสอบ"}	2026-10-16 08:03:05.89963+07
605	1	card.edited	86	{"fields":["priority"]}	2026-10-16 08:03:23.897666+07
606	1	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:03:32.288789+07
607	1	card.moved	86	{"from":"Backlog","to":"Doing"}	2026-10-16 08:03:46.36592+07
608	1	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:03:49.567279+07
609	1	card.moved	79	{"from":"Review","to":"Done"}	2026-10-16 08:03:52.122919+07
2862	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-18 16:47:05.38186+07
2863	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-18 16:47:05.400171+07
2864	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-18 16:47:05.428273+07
2865	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-18 16:47:05.456006+07
2866	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-18 16:47:05.486094+07
2867	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-18 16:47:05.519643+07
2868	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-18 16:47:05.55024+07
2869	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-18 16:47:05.581674+07
1350	1	card.moved	235	{"from":"Review","to":"Todo"}	2026-10-28 13:52:36.998339+07
1376	1	card.moved	35	{"from":"Backlog","to":"Doing"}	2026-10-28 13:54:07.311318+07
2870	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-18 16:47:05.59889+07
3000	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 09:55:43.654492+07
3059	1	card.timeLogged	364	{"actualFixDuration":36000}	2026-11-23 09:15:51.714303+07
3105	1	card.unlocked	364	{"status":"เสร็จสิ้น"}	2026-11-23 14:25:08.361967+07
3180	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 16:57:33.751042+07
3217	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-25 15:52:15.016002+07
3260	1	card.edited	91	{"fields":["labels"]}	2026-11-30 15:32:30.073893+07
627	1	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:06:05.109245+07
3304	1	card.moved	24	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:46:44.308126+07
3305	1	card.edited	24	{"fields":["priority"]}	2026-11-30 16:46:44.352047+07
3307	1	card.edited	32	{"fields":["priority"]}	2026-11-30 16:46:50.135063+07
634	1	card.moved	80	{"from":"Review","to":"Done"}	2026-10-16 08:10:58.493551+07
635	1	card.moved	78	{"from":"Review","to":"Done"}	2026-10-16 08:11:00.13823+07
636	1	card.moved	43	{"from":"Review","to":"Done"}	2026-10-16 08:11:01.990862+07
637	1	card.edited	82	{"fields":["title"]}	2026-10-16 08:11:16.771869+07
638	1	card.edited	82	{"fields":["description"]}	2026-10-16 08:11:20.902466+07
639	1	card.assigned	82	{"from":null,"to":8}	2026-10-16 08:11:26.601452+07
640	1	card.moved	84	{"from":"Todo","to":"Doing"}	2026-10-16 08:17:53.182456+07
641	1	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:17:55.089842+07
642	1	card.moved	79	{"from":"Review","to":"fghj"}	2026-10-16 08:17:57.553489+07
643	1	card.moved	78	{"from":"Review","to":"Done"}	2026-10-16 08:17:59.508582+07
644	1	card.moved	40	{"from":"Review","to":"fghj"}	2026-10-16 08:18:04.960386+07
645	1	card.moved	33	{"from":"Backlog","to":"Doing"}	2026-10-16 08:18:09.082722+07
655	1	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:28:27.653156+07
656	1	card.moved	79	{"from":"Review","to":"Done"}	2026-10-16 08:28:36.799696+07
657	1	card.moved	43	{"from":"Review","to":"Done"}	2026-10-16 08:28:59.379699+07
660	1	card.moved	80	{"from":"Review","to":"Done"}	2026-10-16 08:38:09.957231+07
661	1	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:38:12.327995+07
662	1	card.moved	80	{"from":"Review","to":"Done"}	2026-10-16 08:38:19.16298+07
663	1	card.moved	78	{"from":"Review","to":"Done"}	2026-10-16 08:38:21.497481+07
664	1	card.moved	40	{"from":"Review","to":"Done"}	2026-10-16 08:38:24.419749+07
665	1	card.moved	79	{"from":"Review","to":"Done"}	2026-10-16 08:39:29.345903+07
666	1	card.moved	4	{"from":"Doing","to":"Done"}	2026-10-16 08:40:16.561972+07
667	1	card.moved	78	{"from":"Review","to":"Done"}	2026-10-16 08:41:10.850347+07
668	1	card.moved	81	{"from":"Review","to":"fghj"}	2026-10-16 08:42:32.512589+07
669	1	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:42:50.058809+07
670	1	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:43:18.089311+07
671	1	card.moved	79	{"from":"Review","to":"Done"}	2026-10-16 08:48:50.164534+07
672	1	card.moved	80	{"from":"Review","to":"Done"}	2026-10-16 08:48:58.362175+07
2871	1	rule.created	295	{"ruleName":"E2E R1: comment -> priority"}	2026-11-18 16:47:05.726788+07
1351	1	card.moved	92	{"from":"Review","to":"Backlog"}	2026-10-28 13:52:40.161775+07
1353	1	card.moved	81	{"from":"Review","to":"Todo"}	2026-10-28 13:52:46.668424+07
1355	1	card.moved	42	{"from":"Review","to":"Todo"}	2026-10-28 13:52:53.188515+07
679	1	card.moved	84	{"from":"Todo","to":"Doing"}	2026-10-16 08:51:14.079793+07
680	1	card.moved	82	{"from":"Todo","to":"Done"}	2026-10-16 08:51:18.773488+07
681	1	card.moved	4	{"from":"Doing","to":"Done"}	2026-10-16 08:51:39.346206+07
682	1	card.moved	37	{"from":"Todo","to":"Review"}	2026-10-16 08:51:57.08795+07
1357	1	card.moved	41	{"from":"Review","to":"Backlog"}	2026-10-28 13:52:59.629367+07
1377	1	card.moved	29	{"from":"Backlog","to":"Doing"}	2026-10-28 13:54:11.484317+07
2874	1	rule.created	296	{"ruleName":"E2E R2: created -> add label"}	2026-11-18 16:47:05.843332+07
687	1	card.moved	81	{"from":"Doing","to":"Done"}	2026-10-16 08:55:02.972225+07
688	1	card.moved	38	{"from":"Doing","to":"Done"}	2026-10-16 08:55:06.170967+07
689	1	card.moved	4	{"from":"Done","to":"Doing"}	2026-10-16 08:55:44.462942+07
690	1	card.moved	43	{"from":"Review","to":"Done"}	2026-10-16 08:55:47.169186+07
691	1	card.moved	32	{"from":"Todo","to":"Doing"}	2026-10-16 08:56:09.824164+07
692	1	card.moved	86	{"from":"Todo","to":"Done"}	2026-10-16 08:56:22.587903+07
2876	1	rule.created	297	{"ruleName":"E2E R3: created -> comment with tokens"}	2026-11-18 16:47:05.924894+07
695	2	card.created	87	{"title":"login ไม่ได้"}	2026-10-16 09:34:38.344768+07
697	1	card.edited	83	{"fields":["priority"]}	2026-10-16 09:42:36.132994+07
698	1	card.edited	30	{"fields":["priority"]}	2026-10-16 09:42:42.230632+07
1486	1	card.moved	91	{"from":"Todo","to":"Doing"}	2026-10-28 15:12:11.574948+07
1499	1	card.moved	82	{"from":"Doing","to":"g"}	2026-10-28 15:47:11.975094+07
701	1	card.moved	85	{"from":"Backlog","to":"Todo"}	2026-10-16 10:42:12.068825+07
702	1	card.assigned	85	{"from":11,"to":null}	2026-10-16 10:42:16.075199+07
703	1	card.assigned	85	{"from":null,"to":8}	2026-10-16 10:42:18.645655+07
704	1	card.deleted	84	{"title":"test"}	2026-10-16 10:43:02.148579+07
705	1	card.moved	87	{"from":"Todo","to":"Doing"}	2026-10-16 10:59:30.522091+07
706	1	card.edited	87	{"fields":["priority"]}	2026-10-16 13:04:57.074345+07
707	1	card.edited	87	{"fields":["priority"]}	2026-10-16 13:05:03.661924+07
2879	1	rule.created	298	{"ruleName":"E2E R4: moved to st1 -> move to st2"}	2026-11-18 16:47:06.015346+07
709	1	card.edited	42	{"fields":["priority"]}	2026-10-16 13:05:12.334495+07
710	1	card.edited	42	{"fields":["priority"]}	2026-10-16 13:27:47.122444+07
711	1	card.edited	42	{"fields":["priority"]}	2026-10-16 13:28:36.200719+07
712	1	card.edited	30	{"fields":["priority"]}	2026-10-16 13:29:27.212933+07
713	1	card.edited	30	{"fields":["priority"]}	2026-10-16 13:29:30.090573+07
714	1	card.edited	30	{"fields":["priority"]}	2026-10-16 13:29:32.302364+07
716	1	card.edited	30	{"fields":["priority"]}	2026-10-16 13:29:39.056296+07
717	1	card.edited	29	{"fields":["priority"]}	2026-10-16 13:29:44.855971+07
718	1	card.edited	30	{"fields":["priority"]}	2026-10-16 13:29:49.382583+07
719	1	card.edited	42	{"fields":["priority"]}	2026-10-16 13:31:06.657794+07
720	1	card.edited	39	{"fields":["priority"]}	2026-10-16 13:31:23.09382+07
721	1	card.edited	39	{"fields":["priority"]}	2026-10-16 13:31:35.792779+07
291	\N	card.moved	81	{"from":null}	2026-10-14 09:27:19.342496+07
292	\N	card.moved	81	{"from":null}	2026-10-14 09:27:21.842855+07
298	\N	card.moved	81	{"from":null}	2026-10-14 09:29:59.480546+07
323	\N	card.moved	81	{"from":null}	2026-10-14 09:53:10.834049+07
595	\N	card.moved	35	{"from":"Backlog","to":"Todo"}	2026-10-16 01:15:53.564501+07
596	\N	card.moved	35	{"from":"Backlog","to":"Doing"}	2026-10-16 01:15:55.599179+07
597	\N	card.moved	33	{"from":"Backlog","to":"Todo"}	2026-10-16 01:15:57.608611+07
610	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:02.372909+07
611	\N	card.moved	35	{"from":"Backlog","to":"Doing"}	2026-10-16 08:04:04.321366+07
612	\N	card.restored	4	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-16 08:04:15.799261+07
613	\N	card.moved	35	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:19.639999+07
614	\N	card.moved	32	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:21.223125+07
615	\N	card.moved	31	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:22.882526+07
616	\N	card.deleted	35	{"title":"ทดสอบ"}	2026-10-16 08:04:28.08572+07
617	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:31.546869+07
618	\N	card.moved	33	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:32.821845+07
619	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:39.415779+07
620	\N	card.moved	32	{"from":"Backlog","to":"Todo"}	2026-10-16 08:04:40.817013+07
621	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:05:00.266262+07
1512	1	card.moved	234	{"from":"Review","to":"Done"}	2026-10-28 15:57:39.18733+07
622	\N	card.moved	32	{"from":"Backlog","to":"Todo"}	2026-10-16 08:05:03.715798+07
623	\N	card.moved	86	{"from":"Backlog","to":"Doing"}	2026-10-16 08:05:06.253806+07
624	\N	card.moved	31	{"from":"Backlog","to":"Todo"}	2026-10-16 08:05:10.584613+07
625	\N	card.moved	13	{"from":"Backlog","to":"Todo"}	2026-10-16 08:05:18.06229+07
626	\N	card.moved	12	{"from":"Backlog","to":"Todo"}	2026-10-16 08:05:48.254891+07
628	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:09:55.977143+07
629	\N	card.moved	32	{"from":"Backlog","to":"Todo"}	2026-10-16 08:09:58.869744+07
630	\N	card.moved	13	{"from":"Backlog","to":"Todo"}	2026-10-16 08:10:01.248375+07
631	\N	card.moved	86	{"from":"Backlog","to":"Doing"}	2026-10-16 08:10:30.827628+07
632	\N	card.moved	4	{"from":"Doing","to":"Done"}	2026-10-16 08:10:40.347044+07
633	\N	card.moved	29	{"from":"Backlog","to":"Doing"}	2026-10-16 08:10:48.332062+07
646	\N	card.moved	82	{"from":"Backlog","to":"Todo"}	2026-10-16 08:19:42.799005+07
647	\N	card.moved	33	{"from":"Backlog","to":"Todo"}	2026-10-16 08:19:45.525492+07
648	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:27:27.741499+07
649	\N	card.moved	33	{"from":"Backlog","to":"Todo"}	2026-10-16 08:27:31.553727+07
650	\N	card.moved	31	{"from":"Backlog","to":"Doing"}	2026-10-16 08:27:33.529815+07
651	\N	card.moved	32	{"from":"Backlog","to":"Todo"}	2026-10-16 08:27:56.257643+07
652	\N	card.moved	81	{"from":"Review","to":"fghj"}	2026-10-16 08:28:08.719083+07
653	\N	card.moved	79	{"from":"Review","to":"Done"}	2026-10-16 08:28:10.428844+07
654	\N	card.moved	81	{"from":"Review","to":"Done"}	2026-10-16 08:28:11.828806+07
658	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:37:56.403835+07
659	\N	card.moved	33	{"from":"Backlog","to":"Todo"}	2026-10-16 08:37:58.294958+07
673	\N	card.moved	86	{"from":"Backlog","to":"Todo"}	2026-10-16 08:50:31.63934+07
674	\N	card.moved	33	{"from":"Backlog","to":"Todo"}	2026-10-16 08:50:36.733226+07
675	\N	card.moved	32	{"from":"Backlog","to":"Todo"}	2026-10-16 08:50:40.657895+07
676	\N	card.moved	31	{"from":"Backlog","to":"Doing"}	2026-10-16 08:50:47.863031+07
677	\N	card.moved	31	{"from":"Doing","to":"Todo"}	2026-10-16 08:50:49.864511+07
678	\N	card.moved	82	{"from":"Backlog","to":"Todo"}	2026-10-16 08:50:52.653254+07
683	\N	card.moved	81	{"from":"Review","to":"Doing"}	2026-10-16 08:52:31.720867+07
684	\N	card.moved	6	{"from":"Backlog","to":"Todo"}	2026-10-16 08:52:50.51312+07
685	\N	card.moved	6	{"from":"Todo","to":"Review"}	2026-10-16 08:53:03.674333+07
686	\N	card.moved	33	{"from":"Todo","to":"Doing"}	2026-10-16 08:53:18.335695+07
693	\N	card.moved	13	{"from":"Backlog","to":"Todo"}	2026-10-16 08:56:44.410262+07
694	\N	card.edited	13	{"fields":["title"]}	2026-10-16 08:57:04.247762+07
696	\N	card.moved	87	{"from":"Backlog","to":"Todo"}	2026-10-16 09:41:52.529582+07
699	\N	card.edited	13	{"fields":["description"]}	2026-10-16 09:55:10.570436+07
700	\N	card.edited	87	{"fields":["priority"]}	2026-10-16 10:11:40.111623+07
722	1	card.deleted	33	{"title":"ทดสอบ"}	2026-10-16 13:55:34.968253+07
723	1	card.deleted	80	{"title":"ทดสอบ1234567899"}	2026-10-16 14:12:59.832643+07
724	1	card.assigned	83	{"from":null,"to":13}	2026-10-16 14:40:24.659168+07
725	1	card.assigned	30	{"from":null,"to":13}	2026-10-16 15:23:34.192297+07
726	1	card.assigned	30	{"from":13,"to":null}	2026-10-16 15:23:54.685544+07
727	1	card.edited	87	{"fields":["priority"]}	2026-10-16 15:24:32.034204+07
728	1	card.moved	83	{"from":"Backlog","to":"Todo"}	2026-10-16 15:25:27.308981+07
729	1	card.moved	30	{"from":"Backlog","to":"Todo"}	2026-10-16 15:28:37.177197+07
730	1	card.moved	85	{"from":"Todo","to":"Review"}	2026-10-16 15:28:39.903747+07
731	1	card.moved	86	{"from":"Done","to":"Doing"}	2026-10-16 15:28:43.699342+07
732	1	card.moved	87	{"from":"Doing","to":"Todo"}	2026-10-16 15:28:51.00269+07
733	1	card.edited	87	{"fields":["title"]}	2026-10-16 15:30:57.393814+07
734	1	card.edited	87	{"fields":["description"]}	2026-10-16 15:31:05.481577+07
735	1	card.restored	80	{"title":"ทดสอบ1234567899"}	2026-10-16 15:32:25.77989+07
736	1	card.moved	29	{"from":"Backlog","to":"Todo"}	2026-10-16 20:38:34.702458+07
737	1	card.moved	30	{"from":"Todo","to":"Doing"}	2026-10-16 20:38:38.019846+07
738	1	card.edited	85	{"fields":["priority"]}	2026-10-19 08:05:08.107969+07
739	1	card.assigned	26	{"from":null,"to":13}	2026-10-19 08:44:46.75451+07
740	1	card.assigned	26	{"from":13,"to":null}	2026-10-19 08:45:23.147452+07
741	1	card.deleted	87	{"title":"login ไม่ได้."}	2026-10-19 08:47:21.412096+07
742	1	card.created	88	{"title":"123"}	2026-10-19 11:00:26.337197+07
743	1	card.assigned	88	{"from":13,"to":null}	2026-10-19 11:00:30.241805+07
744	1	card.assigned	88	{"from":null,"to":13}	2026-10-19 11:00:34.827114+07
745	1	card.deleted	88	{"title":"123"}	2026-10-19 11:00:37.522224+07
746	1	card.moved	28	{"from":"Backlog","to":"Todo"}	2026-10-19 11:00:42.125125+07
747	1	card.edited	83	{"fields":["labels"]}	2026-10-19 11:15:58.212393+07
748	1	card.assigned	86	{"from":null,"to":13}	2026-10-19 11:16:07.946397+07
749	1	card.edited	86	{"fields":["labels"]}	2026-10-19 11:16:10.872766+07
750	1	card.created	89	{"title":"ทดสอบ"}	2026-10-19 11:18:19.502458+07
751	1	card.deleted	89	{"title":"ทดสอบ"}	2026-10-19 11:18:48.523528+07
752	1	card.deleted	8	{"title":"kkkk"}	2026-10-19 11:19:22.888041+07
753	1	card.restored	8	{"title":"kkkk"}	2026-10-19 11:19:27.342671+07
1869	1	app.period	4	\N	2026-11-12 14:19:39.979363+07
754	1	card.edited	27	{"fields":["labels"]}	2026-10-19 11:27:38.008213+07
755	1	card.edited	27	{"fields":["labels"]}	2026-10-19 11:27:41.826018+07
756	1	card.edited	34	{"fields":["priority"]}	2026-10-19 11:27:56.188781+07
757	1	card.edited	34	{"fields":["priority"]}	2026-10-19 11:28:03.089079+07
758	1	card.edited	34	{"fields":["priority"]}	2026-10-19 11:28:05.744484+07
759	1	card.moved	42	{"from":"Todo","to":"Doing"}	2026-10-19 11:36:34.291122+07
760	1	card.moved	26	{"from":"Backlog","to":"Todo"}	2026-10-19 11:36:37.059311+07
761	1	card.moved	39	{"from":"Todo","to":"Doing"}	2026-10-19 11:36:38.995785+07
762	1	card.moved	39	{"from":"Doing","to":"Review"}	2026-10-19 11:36:41.230684+07
763	1	card.moved	39	{"from":"Review","to":"Done"}	2026-10-19 11:36:44.281665+07
764	1	card.moved	42	{"from":"Doing","to":"Review"}	2026-10-19 11:36:48.132097+07
765	1	card.moved	82	{"from":"Done","to":"g"}	2026-10-19 12:00:56.911853+07
766	1	card.moved	83	{"from":"Todo","to":"Doing"}	2026-10-19 13:14:51.863822+07
767	1	card.moved	86	{"from":"Doing","to":"Review"}	2026-10-19 13:19:24.304786+07
768	1	card.moved	34	{"from":"Todo","to":"Backlog"}	2026-10-19 13:19:30.10083+07
769	1	card.edited	34	{"fields":["priority"]}	2026-10-19 13:19:35.56296+07
770	1	card.edited	34	{"fields":["priority"]}	2026-10-19 13:19:39.053463+07
771	1	card.edited	86	{"fields":["priority"]}	2026-10-19 15:52:06.293472+07
772	1	card.edited	86	{"fields":["labels"]}	2026-10-19 16:08:19.9347+07
773	1	card.edited	86	{"fields":["labels"]}	2026-10-19 16:22:32.514681+07
774	1	card.edited	86	{"fields":["priority"]}	2026-10-19 16:47:22.205651+07
775	1	card.edited	31	{"fields":["priority"]}	2026-10-19 16:54:49.464069+07
776	1	card.edited	31	{"fields":["priority"]}	2026-10-19 16:54:52.36276+07
777	1	card.edited	31	{"fields":["priority"]}	2026-10-19 16:54:55.238513+07
778	1	card.edited	4	{"fields":["priority"]}	2026-10-19 16:55:15.692476+07
779	1	card.assigned	4	{"from":null,"to":13}	2026-10-19 16:55:23.808799+07
780	1	card.assigned	4	{"from":13,"to":null}	2026-10-19 16:55:37.343602+07
781	1	card.edited	83	{"fields":["priority"]}	2026-10-19 19:59:12.253326+07
782	1	card.edited	83	{"fields":["priority"]}	2026-10-19 19:59:17.217053+07
783	1	card.edited	31	{"fields":["priority"]}	2026-10-19 20:41:27.505003+07
784	1	card.edited	31	{"fields":["priority"]}	2026-10-19 20:41:29.732633+07
785	1	card.edited	83	{"fields":["priority"]}	2026-10-19 23:20:14.087188+07
786	2	card.created	90	{"title":"จำรหัสไม่ได้"}	2026-10-20 00:51:06.429509+07
787	2	comment.created	90	{"commentId":5}	2026-10-20 00:51:35.500712+07
788	13	card.edited	90	{"fields":["priority"]}	2026-10-20 00:54:47.346074+07
789	13	card.edited	90	{"fields":["priority"]}	2026-10-20 00:54:49.581319+07
790	13	card.edited	90	{"fields":["priority"]}	2026-10-20 00:54:52.185461+07
791	13	card.moved	90	{"from":"ชิแดิ","to":"Todo"}	2026-10-20 00:54:56.881402+07
792	1	card.created	91	{"title":"ทดสอบ"}	2026-10-20 08:02:39.072993+07
793	1	card.edited	27	{"fields":["labels"]}	2026-10-20 08:06:35.669383+07
2883	1	rule.created	299	{"ruleName":"E2E R5: created -> lock"}	2026-11-18 16:47:06.154376+07
799	1	card.moved	90	{"from":"Todo","to":"Doing"}	2026-10-20 08:25:29.509329+07
800	1	card.moved	31	{"from":"Todo","to":"Doing"}	2026-10-20 08:32:26.751906+07
801	1	card.assigned	32	{"from":null,"to":13}	2026-10-20 08:32:38.98354+07
802	1	card.assigned	32	{"from":13,"to":null}	2026-10-20 08:32:45.944288+07
803	1	card.assigned	32	{"from":null,"to":13}	2026-10-20 08:32:48.377068+07
804	1	card.edited	32	{"fields":["labels"]}	2026-10-20 08:33:11.819813+07
2886	1	rule.created	300	{"ruleName":"E2E R6: attachment -> category"}	2026-11-18 16:47:06.250016+07
806	1	card.edited	32	{"fields":["labels"]}	2026-10-20 08:33:15.64048+07
807	1	card.edited	32	{"fields":["labels"]}	2026-10-20 08:33:17.988298+07
2890	1	rule.deleted	295	{"ruleName":"E2E R1: comment -> priority"}	2026-11-18 16:47:06.420646+07
812	1	card.edited	32	{"fields":["labels"]}	2026-10-20 08:33:24.264524+07
2891	1	rule.deleted	296	{"ruleName":"E2E R2: created -> add label"}	2026-11-18 16:47:06.45283+07
2892	1	rule.deleted	297	{"ruleName":"E2E R3: created -> comment with tokens"}	2026-11-18 16:47:06.488695+07
816	1	card.edited	32	{"fields":["description"]}	2026-10-20 08:34:08.65203+07
817	1	card.edited	85	{"fields":["labels"]}	2026-10-20 09:12:08.216576+07
818	1	card.edited	86	{"fields":["priority"]}	2026-10-20 09:14:02.28418+07
819	1	comment.created	91	{"commentId":6}	2026-10-20 09:36:46.363125+07
820	1	card.edited	90	{"fields":["labels"]}	2026-10-20 09:47:51.426452+07
821	1	card.edited	90	{"fields":["labels"]}	2026-10-20 09:47:53.939623+07
822	1	card.edited	85	{"fields":["labels"]}	2026-10-20 09:56:45.097626+07
823	1	card.edited	85	{"fields":["labels"]}	2026-10-20 09:56:47.914648+07
824	2	card.created	92	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-20 10:08:32.792571+07
825	1	card.moved	92	{"from":"Backlog","to":"Todo"}	2026-10-20 10:08:48.388549+07
826	1	card.moved	92	{"from":"Todo","to":"Doing"}	2026-10-20 10:08:53.30618+07
827	1	card.edited	92	{"fields":["labels"]}	2026-10-20 10:11:08.940451+07
828	1	card.edited	92	{"fields":["labels"]}	2026-10-20 10:11:12.403924+07
829	1	card.edited	92	{"fields":["description"]}	2026-10-20 10:11:20.556538+07
830	1	comment.created	92	{"commentId":7}	2026-10-20 10:12:05.615338+07
831	1	card.deleted	92	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-20 10:12:21.813352+07
832	1	card.restored	92	{"title":"เข้าสู่ระบบไม่ได้"}	2026-10-20 10:12:29.321878+07
833	1	card.moved	29	{"from":"Todo","to":"Doing"}	2026-10-20 10:29:52.6819+07
834	1	card.moved	92	{"from":"Doing","to":"Review"}	2026-10-20 10:29:55.714083+07
835	1	card.moved	91	{"from":"Backlog","to":"Todo"}	2026-10-20 10:36:23.293759+07
836	1	card.moved	91	{"from":"Todo","to":"Doing"}	2026-10-20 10:36:24.652821+07
837	1	card.edited	27	{"fields":["labels"]}	2026-10-20 13:19:07.082033+07
838	1	card.edited	27	{"fields":["labels"]}	2026-10-20 13:19:10.682513+07
839	1	card.edited	85	{"fields":["priority"]}	2026-10-20 14:19:18.218239+07
840	1	card.edited	85	{"fields":["priority"]}	2026-10-20 14:19:22.20903+07
841	1	card.edited	90	{"fields":["labels"]}	2026-10-20 14:31:29.930044+07
842	1	card.edited	90	{"fields":["labels"]}	2026-10-20 14:31:32.433524+07
843	1	card.edited	34	{"fields":["priority"]}	2026-10-20 14:32:24.548128+07
844	1	card.edited	5	{"fields":["priority"]}	2026-10-20 15:30:48.327992+07
845	1	card.moved	34	{"from":"Backlog","to":"g"}	2026-10-20 16:06:17.52549+07
846	1	card.moved	34	{"from":"g","to":"Todo"}	2026-10-20 16:06:20.6706+07
847	1	card.edited	28	{"fields":["description"]}	2026-10-20 16:06:53.116299+07
848	1	card.edited	28	{"fields":["priority"]}	2026-10-20 16:06:55.611296+07
849	1	card.edited	28	{"fields":["priority"]}	2026-10-20 16:06:57.732821+07
2893	1	rule.deleted	298	{"ruleName":"E2E R4: moved to st1 -> move to st2"}	2026-11-18 16:47:06.531478+07
851	1	card.assigned	28	{"from":null,"to":13}	2026-10-20 16:07:02.227517+07
852	1	card.edited	28	{"fields":["labels"]}	2026-10-20 16:07:04.764891+07
2894	1	rule.deleted	299	{"ruleName":"E2E R5: created -> lock"}	2026-11-18 16:47:06.611568+07
854	1	comment.created	92	{"commentId":8}	2026-10-20 16:22:06.0326+07
855	1	comment.deleted	92	{"commentId":8}	2026-10-20 16:22:09.162253+07
856	1	comment.updated	92	{"commentId":7}	2026-10-20 16:22:14.434103+07
857	1	card.edited	82	{"fields":["priority"]}	2026-10-20 20:08:35.398874+07
858	1	card.edited	82	{"fields":["priority"]}	2026-10-20 20:08:37.636168+07
859	1	card.edited	7	{"fields":["priority"]}	2026-10-20 20:18:55.988346+07
860	1	card.edited	7	{"fields":["priority"]}	2026-10-20 21:45:22.062518+07
2895	1	rule.deleted	300	{"ruleName":"E2E R6: attachment -> category"}	2026-11-18 16:47:06.633653+07
862	1	card.edited	83	{"fields":["labels"]}	2026-10-21 08:13:27.049558+07
863	1	card.edited	86	{"fields":["priority"]}	2026-10-21 08:19:34.764554+07
864	1	card.edited	90	{"fields":["priority"]}	2026-10-21 08:19:40.30722+07
865	13	card.edited	28	{"fields":["priority"]}	2026-10-21 08:30:49.734301+07
866	1	card.assigned	4	{"from":null,"to":13}	2026-10-21 09:46:44.118897+07
867	1	card.edited	4	{"fields":["priority"]}	2026-10-21 10:36:11.721675+07
868	1	card.edited	4	{"fields":["labels"]}	2026-10-21 10:36:15.608634+07
869	1	card.restored	89	{"title":"ทดสอบ"}	2026-10-21 13:02:44.840964+07
870	1	card.restored	88	{"title":"123"}	2026-10-21 13:02:46.124441+07
871	1	card.restored	87	{"title":"login ไม่ได้."}	2026-10-21 13:02:47.042946+07
872	1	card.restored	33	{"title":"ทดสอบ"}	2026-10-21 13:02:48.324781+07
873	1	card.restored	84	{"title":"test"}	2026-10-21 13:02:49.455918+07
874	1	card.restored	35	{"title":"ทดสอบ"}	2026-10-21 13:02:50.540683+07
875	1	comment.created	81	{"commentId":9}	2026-10-21 13:03:24.237108+07
876	1	card.moved	81	{"from":"done","to":"Review"}	2026-10-21 13:05:41.806298+07
877	1	card.moved	84	{"from":"Doing","to":"Todo"}	2026-10-21 13:06:04.70262+07
878	2	comment.created	40	{"commentId":10}	2026-10-21 14:33:58.676492+07
879	1	comment.created	40	{"commentId":11}	2026-10-21 14:34:35.322378+07
880	1	card.assigned	40	{"from":null,"to":13}	2026-10-21 14:37:24.788595+07
881	13	comment.created	40	{"commentId":12}	2026-10-21 14:37:40.605455+07
882	13	comment.deleted	40	{"commentId":10}	2026-10-21 14:44:14.002337+07
883	13	comment.deleted	40	{"commentId":11}	2026-10-21 14:44:17.028091+07
884	13	comment.deleted	40	{"commentId":12}	2026-10-21 14:44:19.768367+07
885	1	card.edited	78	{"fields":["title"]}	2026-10-21 15:10:06.281215+07
886	1	card.edited	78	{"fields":["description"]}	2026-10-21 15:10:07.932018+07
887	1	comment.created	92	{"commentId":13}	2026-10-21 15:16:43.814292+07
888	1	comment.deleted	92	{"commentId":13}	2026-10-21 15:16:47.670654+07
889	1	card.deleted	27	{"title":"เทส"}	2026-10-26 08:30:02.822634+07
890	1	card.moved	85	{"from":"Review","to":"done"}	2026-10-26 09:29:17.253681+07
3181	24	app.cancel	4	\N	2026-11-24 16:57:33.929701+07
892	1	card.created	94	{"title":"ด"}	2026-10-26 14:13:58.593246+07
893	1	card.created	95	{"title":"ด"}	2026-10-26 14:14:00.559742+07
894	1	card.created	96	{"title":"ด"}	2026-10-26 14:14:01.397794+07
895	1	card.created	97	{"title":"ด"}	2026-10-26 14:14:01.548948+07
896	1	card.deleted	97	{"title":"ด"}	2026-10-26 14:16:14.040707+07
897	1	card.deleted	96	{"title":"ด"}	2026-10-26 14:16:17.906052+07
898	1	card.deleted	95	{"title":"ด"}	2026-10-26 14:16:20.942082+07
899	1	card.created	98	{"title":"ทดสอบ"}	2026-10-26 14:17:20.902699+07
900	1	card.created	99	{"title":"d"}	2026-10-26 14:28:23.669508+07
1872	1	app.period	4	\N	2026-11-12 16:24:52.18705+07
2896	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-18 16:47:06.732667+07
2897	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:06.761173+07
2898	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:06.79235+07
2899	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 16:47:06.825272+07
2900	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-18 16:47:06.852442+07
2901	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-18 16:47:06.883033+07
2902	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-18 16:47:06.899255+07
2903	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-18 16:47:06.934119+07
2904	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-18 16:47:06.962561+07
2905	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-18 16:47:06.997127+07
2906	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-18 16:47:07.026966+07
2907	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-18 16:47:07.057642+07
2908	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-18 16:47:07.080028+07
2909	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-18 16:47:07.10336+07
2910	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-18 16:47:07.134939+07
2911	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 16:47:07.630634+07
2912	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-18 16:47:07.955703+07
2913	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 16:47:08.34139+07
3001	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:01:14.851519+07
3060	1	card.moved	364	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-23 09:15:53.357621+07
3106	1	card.moved	364	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-23 14:25:10.029239+07
924	1	card.created	108	{"title":"debug upload"}	2026-10-27 10:02:56.022304+07
925	1	card.created	109	{"title":"debug R4"}	2026-10-27 10:02:56.130286+07
926	1	card.moved	109	{"from":"Todo","to":"Backlog"}	2026-10-27 10:02:56.178718+07
927	1	card.deleted	108	{"title":"debug upload"}	2026-10-27 10:02:56.233387+07
928	1	card.deleted	109	{"title":"debug R4"}	2026-10-27 10:02:56.270379+07
1352	1	card.moved	86	{"from":"Review","to":"Backlog"}	2026-10-28 13:52:42.91829+07
1354	1	card.moved	79	{"from":"Review","to":"Todo"}	2026-10-28 13:52:50.278818+07
1356	1	card.moved	40	{"from":"Review","to":"Todo"}	2026-10-28 13:52:56.278043+07
1358	1	card.moved	37	{"from":"Review","to":"Todo"}	2026-10-28 13:53:03.70848+07
1378	1	rule.created	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-10-28 13:54:45.141639+07
1451	1	card.moved	249	{"from":"Backlog","to":"Todo"}	2026-10-28 15:03:58.648936+07
1487	1	card.edited	91	{"fields":["analysisCause"]}	2026-10-28 15:21:10.692837+07
1500	1	card.moved	234	{"from":"Review","to":"g"}	2026-10-28 15:50:12.092073+07
1520	1	card.moved	235	{"from":"Doing","to":"Todo"}	2026-10-28 16:44:19.801419+07
1526	1	card.moved	235	{"from":"Doing","to":"Review"}	2026-10-28 16:46:12.460729+07
1534	1	card.moved	234	{"from":"กำลังดำเนินการ","to":"Review"}	2026-10-29 11:14:57.029315+07
1543	1	rule.created	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-10-29 14:34:59.807263+07
1551	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-10-29 14:39:11.122702+07
1634	1	card.moved	233	{"from":"รอดำเนินการ","to":"รอรับเรื่อง"}	2026-10-30 13:06:33.59392+07
1637	1	card.moved	83	{"from":"กำลังดำเนินการ","to":"Review"}	2026-10-30 14:26:04.687765+07
1640	1	card.moved	33	{"from":"กำลังดำเนินการ","to":"Review"}	2026-10-30 14:26:13.53136+07
1642	23	card.moved	203	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-02 09:58:41.473038+07
1647	1	card.moved	203	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 10:33:18.536335+07
1650	1	card.moved	203	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 10:34:06.171476+07
1653	1	card.moved	203	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-03 13:13:39.069366+07
1656	1	card.moved	139	{"from":"รอดำเนินการ","to":"รอรับเรื่อง"}	2026-11-03 13:14:41.810696+07
2920	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 16:50:50.153593+07
2921	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 16:50:50.573972+07
2922	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-18 16:50:50.929065+07
2927	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-19 10:28:25.801444+07
2951	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-20 08:07:15.491893+07
3002	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:01:30.44613+07
3061	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 09:32:38.648863+07
3063	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 09:32:55.379068+07
3107	1	card.moved	364	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-23 14:27:44.88655+07
3127	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 08:06:49.238859+07
3182	24	app.restore	4	\N	2026-11-24 16:57:33.969394+07
3218	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-25 15:52:58.38039+07
3262	1	card.edited	283	{"fields":["priority"]}	2026-11-30 15:34:37.921095+07
3310	1	card.moved	4	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:47:25.977467+07
1267	2	card.created	234	{"title":"404"}	2026-10-28 08:14:24.261646+07
1018	1	card.created	138	{"title":"a"}	2026-10-27 11:09:02.024512+07
1019	1	card.created	139	{"title":"f"}	2026-10-27 11:09:51.873554+07
1020	1	card.moved	139	{"from":"Todo","to":"Backlog"}	2026-10-27 11:10:00.098812+07
1359	1	card.moved	78	{"from":"Review","to":"Todo"}	2026-10-28 13:53:07.179237+07
1361	1	card.moved	43	{"from":"Done","to":"Todo"}	2026-10-28 13:53:16.341082+07
1366	1	card.moved	6	{"from":"Review","to":"Todo"}	2026-10-28 13:53:31.495686+07
1367	1	card.moved	33	{"from":"Doing","to":"Backlog"}	2026-10-28 13:53:35.379001+07
1379	1	card.moved	234	{"from":"Doing","to":"Review"}	2026-10-28 13:54:54.346715+07
2923	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 16:52:36.856526+07
2924	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 16:52:39.548661+07
2925	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-18 16:52:41.043599+07
2928	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-19 10:28:36.869033+07
1268	2	card.created	235	{"title":"เว็บเเสดง404"}	2026-10-28 08:15:50.705012+07
2952	1	contract.renewed	4	{"startedAt":"2026-11-20","expiresAt":"2027-11-20","maHours":10,"carriedHours":0}	2026-11-20 08:14:16.348421+07
3003	1	card.timeLogged	235	{"actualFixDuration":39600}	2026-11-20 10:13:17.342413+07
1329	1	card.edited	43	{"fields":["dueDate","dueTime"]}	2026-10-28 11:52:12.570695+07
1345	1	card.edited	32	{"fields":["labels"]}	2026-10-28 13:43:51.898141+07
1360	1	card.moved	39	{"from":"Done","to":"Backlog"}	2026-10-28 13:53:12.280032+07
1362	1	card.moved	85	{"from":"Done","to":"Todo"}	2026-10-28 13:53:18.927571+07
1364	1	card.moved	80	{"from":"Review","to":"Todo"}	2026-10-28 13:53:25.657721+07
1380	1	rule.created	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก Doing → หยุดจับเวลา"}	2026-10-28 13:55:32.945688+07
3062	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 09:32:46.836747+07
3108	1	card.edited	363	{"fields":["taskType"]}	2026-11-23 14:29:03.75753+07
3128	1	notification.read	1825	\N	2026-11-24 08:07:06.512413+07
3129	1	notification.read	1819	\N	2026-11-24 08:07:08.507718+07
3183	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-25 08:05:10.233583+07
3219	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-25 15:53:09.047532+07
3220	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-26 08:18:10.502707+07
3228	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-30 08:16:42.585118+07
3263	1	card.edited	99	{"fields":["priority"]}	2026-11-30 15:34:43.557413+07
3311	1	card.moved	87	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:47:29.246681+07
1455	1	card.moved	250	{"from":"Backlog","to":"Todo"}	2026-10-28 15:04:15.324641+07
1488	1	card.moved	91	{"from":"Doing","to":"Review"}	2026-10-28 15:21:15.947616+07
1501	1	card.moved	234	{"from":"g","to":"Done"}	2026-10-28 15:50:14.754465+07
1507	1	card.moved	234	{"from":"Done","to":"Review"}	2026-10-28 15:56:55.776902+07
1514	1	card.moved	234	{"from":"Done","to":"g"}	2026-10-28 16:11:11.179631+07
1521	1	card.moved	235	{"from":"Todo","to":"Doing"}	2026-10-28 16:44:28.22424+07
1528	1	rule.created	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-10-29 11:10:24.491054+07
1544	1	rule.created	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-10-29 14:35:23.409079+07
1546	1	card.moved	234	{"from":"Review","to":"เสร็จสิ้น"}	2026-10-29 14:35:40.953835+07
1552	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-10-29 14:39:17.409307+07
1553	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-10-29 14:39:23.926277+07
1554	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-10-30 09:42:20.569938+07
1555	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-10-30 09:42:20.627679+07
1556	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-10-30 09:42:20.665542+07
1557	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-10-30 09:42:20.694181+07
1558	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-10-30 09:42:20.73445+07
1559	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-10-30 09:42:20.773521+07
2926	1	role.permissionsChanged	2	{"permissions":["auth.login","auth.logout","dashboard.own.view","issue.own.view","issue.assigned.view","issue.detail.view","issue.own.update","issue.all.update","issue.status.update","issue.delete","issue.trash.view","issue.restore","issue.category.change","issue.priority.change","time.system.view","time.system.edit","time.actual.view","time.actual.edit","comment.view","comment.create","comment.own.update","comment.own.delete","board.view","board.column.create","board.column.update","board.column.delete","issue.lock","dashboard.overview.view","issue.create","issue.assign","issue.reassign","comment.all.delete","bogus.junk.code"]}	2026-11-18 16:52:43.447853+07
2929	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-19 10:32:29.331676+07
1269	2	comment.created	235	{"commentId":96}	2026-10-28 08:18:35.360569+07
1279	1	comment.created	235	{"commentId":98}	2026-10-28 09:22:18.436057+07
2953	2	card.created	359	{"title":"ทดสอบ"}	2026-11-20 08:29:15.976966+07
3004	1	card.moved	235	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 10:13:19.52544+07
3064	1	card.unlocked	364	{"status":"เสร็จสิ้น"}	2026-11-23 10:17:19.849131+07
3109	1	card.moved	363	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-23 14:29:05.671586+07
3130	1	notification.read	1822	\N	2026-11-24 08:07:10.126885+07
3131	1	notification.read	1825	\N	2026-11-24 08:07:11.861558+07
3184	1	app.cancel	4	\N	2026-11-25 08:16:07.457506+07
3185	1	app.restore	4	\N	2026-11-25 08:16:11.087481+07
3221	24	contract.hoursPurchased	4	{"hours":10,"carriedHours":0}	2026-11-26 08:23:32.794657+07
3222	24	notification.read	1876	\N	2026-11-26 08:23:35.775414+07
3229	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-30 08:21:19.154671+07
3264	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-29","maHours":40}	2026-11-30 15:41:50.839503+07
1346	1	rule.created	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Doing → เริ่มจับเวลา"}	2026-10-28 13:46:40.884382+07
1363	1	card.moved	38	{"from":"Done","to":"Todo"}	2026-10-28 13:53:22.194615+07
1365	1	card.moved	36	{"from":"Review","to":"Todo"}	2026-10-28 13:53:28.791687+07
1381	1	card.moved	234	{"from":"Review","to":"Doing"}	2026-10-28 13:55:42.098228+07
3312	1	card.moved	85	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:47:32.240333+07
1459	1	card.moved	251	{"from":"Backlog","to":"Todo"}	2026-10-28 15:05:11.40571+07
1460	1	card.moved	251	{"from":"Todo","to":"Done"}	2026-10-28 15:05:11.48857+07
1463	1	card.moved	252	{"from":"Backlog","to":"Todo"}	2026-10-28 15:05:11.602544+07
1489	1	card.created	256	{"title":"TEMP guard test (safe to delete)"}	2026-10-28 15:44:59.282068+07
1490	1	card.moved	256	{"from":"Backlog","to":"Todo"}	2026-10-28 15:44:59.539593+07
1491	1	card.moved	256	{"from":"Todo","to":"Backlog"}	2026-10-28 15:44:59.586753+07
1493	1	card.moved	256	{"from":"Backlog","to":"Doing"}	2026-10-28 15:44:59.691604+07
1495	1	card.deleted	256	{"title":"TEMP guard test (safe to delete)"}	2026-10-28 15:44:59.831251+07
1508	1	card.moved	234	{"from":"Review","to":"g"}	2026-10-28 15:56:58.687086+07
1094	1	card.created	165	{"title":"defghjk;"}	2026-10-27 11:20:58.656965+07
1515	1	card.moved	234	{"from":"g","to":"Done"}	2026-10-28 16:11:19.634735+07
1537	1	card.moved	234	{"from":"เสร็จสิ้น","to":"Review"}	2026-10-29 11:15:20.371014+07
1545	1	card.moved	234	{"from":"เสร็จสิ้น","to":"Review"}	2026-10-29 14:35:37.686237+07
1547	1	card.unlocked	234	{"status":"เสร็จสิ้น"}	2026-10-29 14:35:46.981406+07
1560	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-10-30 09:42:20.799964+07
1561	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-10-30 09:42:20.831211+07
1562	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-10-30 09:42:20.866365+07
1563	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-10-30 09:42:20.91128+07
1635	1	card.moved	233	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-10-30 13:06:42.256433+07
1638	1	card.moved	233	{"from":"กำลังดำเนินการ","to":"Review"}	2026-10-30 14:26:07.960567+07
1643	1	card.moved	165	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-02 13:07:25.396859+07
1644	1	card.moved	165	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-02 13:07:28.994612+07
1648	1	card.moved	203	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 10:33:51.851656+07
1651	1	card.moved	87	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 10:34:08.845454+07
1654	1	card.moved	235	{"from":"Review","to":"กำลังดำเนินการ"}	2026-11-03 13:13:43.785267+07
1657	1	card.moved	139	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-03 13:14:48.044777+07
1659	1	card.moved	90	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 13:15:13.94112+07
1660	1	card.moved	90	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 13:15:18.679302+07
1661	1	card.moved	90	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 13:15:23.562999+07
1662	1	card.moved	87	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 13:15:26.528454+07
1663	1	card.moved	85	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 13:15:29.448797+07
1664	1	card.moved	84	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 13:15:32.2722+07
1665	1	card.moved	235	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 13:15:38.95359+07
2930	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-19 10:35:07.605448+07
2954	2	card.created	360	{"title":"ทดสอบ"}	2026-11-20 08:34:00.440618+07
3005	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:37:45.519239+07
3065	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 10:38:39.407252+07
3110	2	card.created	365	{"title":"า"}	2026-11-23 14:29:22.975865+07
3113	1	card.moved	365	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-23 14:31:03.610133+07
1270	1	card.moved	235	{"from":"Todo","to":"Doing"}	2026-10-28 08:25:49.846228+07
1280	1	comment.deleted	235	{"commentId":98}	2026-10-28 09:22:18.49802+07
1347	1	card.moved	234	{"from":"Todo","to":"Doing"}	2026-10-28 13:46:59.395866+07
1368	1	card.moved	91	{"from":"Doing","to":"Todo"}	2026-10-28 13:53:39.814055+07
1370	1	card.moved	31	{"from":"Doing","to":"Todo"}	2026-10-28 13:53:47.96649+07
1372	1	card.moved	30	{"from":"Doing","to":"Todo"}	2026-10-28 13:53:54.40696+07
1382	1	card.moved	234	{"from":"Doing","to":"Review"}	2026-10-28 13:55:44.981543+07
1445	1	card.moved	29	{"from":"Doing","to":"Todo"}	2026-10-28 14:27:12.975708+07
3132	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 08:17:58.102182+07
3186	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[13,23]},"contactUsersByApp":{"4":[]}}	2026-11-25 10:16:48.472201+07
3223	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-26 08:59:31.7667+07
3230	1	rule.deleted	301	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → เพิ่มคอมเมนต์อัตโนมัติ"}	2026-11-30 08:41:47.560436+07
3265	2	card.created	373	{"title":"ทดสอบ"}	2026-11-30 15:49:26.357761+07
3313	1	card.moved	90	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:47:37.019819+07
1140	1	card.moved	165	{"from":"Todo","to":"Backlog"}	2026-10-27 11:28:24.369339+07
1496	1	card.moved	82	{"from":"g","to":"Done"}	2026-10-28 15:46:00.822326+07
1509	1	card.moved	234	{"from":"g","to":"Done"}	2026-10-28 15:57:01.135706+07
1523	1	card.moved	203	{"from":"Backlog","to":"Todo"}	2026-10-28 16:44:57.992951+07
1530	1	card.unlocked	234	{"status":"เสร็จสิ้น"}	2026-10-29 11:13:57.668474+07
1531	1	card.moved	234	{"from":"เสร็จสิ้น","to":"Review"}	2026-10-29 11:14:03.783957+07
1548	1	card.moved	234	{"from":"เสร็จสิ้น","to":"g"}	2026-10-29 14:35:49.276222+07
2931	1	card.edited	4	{"fields":["taskType"]}	2026-11-19 15:17:48.053101+07
2955	2	card.created	361	{"title":"ทดสอบ"}	2026-11-20 08:45:49.386431+07
3006	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:38:59.271+07
3066	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 10:38:52.117512+07
3067	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 10:39:01.206161+07
3068	1	help-center.email	\N	{"subject":"Smoke test - in-app composer","message":"Endpoint smoke test. Please ignore."}	2026-11-23 10:39:01.308573+07
1271	1	card.assigned	235	{"from":23,"to":13}	2026-10-28 08:26:44.812098+07
3111	1	card.edited	365	{"fields":["taskType"]}	2026-11-23 14:29:38.817103+07
3112	1	card.moved	365	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-23 14:29:40.556979+07
3133	1	notification.read	1635	\N	2026-11-24 08:23:39.780201+07
1348	1	card.moved	83	{"from":"Doing","to":"Todo"}	2026-10-28 13:51:59.671826+07
1369	1	card.moved	32	{"from":"Doing","to":"Todo"}	2026-10-28 13:53:43.926527+07
1371	1	card.moved	4	{"from":"Doing","to":"Backlog"}	2026-10-28 13:53:51.706963+07
1373	1	card.moved	90	{"from":"Doing","to":"Todo"}	2026-10-28 13:53:57.508579+07
1375	1	card.moved	33	{"from":"Backlog","to":"Doing"}	2026-10-28 13:54:04.316944+07
1204	2	card.created	203	{"title":"u"}	2026-10-27 14:06:46.209384+07
1383	1	card.edited	234	{"fields":["title"]}	2026-10-28 14:14:11.950909+07
1446	1	card.moved	29	{"from":"Todo","to":"Doing"}	2026-10-28 14:27:30.694385+07
3187	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[]},"contactUsersByApp":{"4":[13]}}	2026-11-25 10:32:15.29307+07
3224	13	notification.read	1986	\N	2026-11-26 09:00:02.69144+07
3231	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-12-02","maHours":40}	2026-11-30 08:51:00.585482+07
3234	1	card.moved	371	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-30 08:51:24.216583+07
3235	1	card.moved	371	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-30 08:51:31.928355+07
3266	1	card.edited	373	{"fields":["taskType"]}	2026-11-30 15:49:34.516596+07
3314	1	card.edited	16	{"fields":["priority"]}	2026-11-30 16:48:51.923379+07
1504	1	card.moved	234	{"from":"Done","to":"Review"}	2026-10-28 15:55:25.590389+07
1524	1	card.moved	235	{"from":"Doing","to":"Review"}	2026-10-28 16:45:52.59494+07
1532	1	card.moved	234	{"from":"Review","to":"เสร็จสิ้น"}	2026-10-29 11:14:06.372478+07
1538	1	card.moved	234	{"from":"Review","to":"เสร็จสิ้น"}	2026-10-29 11:15:22.837308+07
1541	1	card.moved	82	{"from":"g","to":"Review"}	2026-10-29 11:52:07.503996+07
1549	1	card.moved	234	{"from":"g","to":"เสร็จสิ้น"}	2026-10-29 14:35:52.930424+07
1633	1	card.moved	165	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-10-30 13:05:57.14368+07
1636	1	card.moved	233	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-10-30 13:06:46.12362+07
1639	1	card.moved	35	{"from":"กำลังดำเนินการ","to":"Review"}	2026-10-30 14:26:10.781476+07
1641	23	card.moved	203	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-02 09:37:51.304712+07
1645	1	card.moved	24	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-02 13:21:29.927705+07
1646	1	card.moved	203	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 10:33:03.354463+07
1649	1	card.moved	87	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 10:33:54.459131+07
1652	1	card.moved	203	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-03 13:13:15.299047+07
1655	1	card.moved	139	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-03 13:14:38.487194+07
1658	1	card.moved	139	{"from":"รอดำเนินการ","to":"รอรับเรื่อง"}	2026-11-03 13:14:57.342279+07
1666	1	card.moved	90	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 13:15:41.982111+07
1667	1	card.moved	87	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 13:15:44.111589+07
1668	1	card.moved	85	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 13:15:47.069163+07
2932	1	card.moved	4	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-19 15:18:17.089602+07
2956	2	card.created	362	{"title":"."}	2026-11-20 08:47:02.736456+07
3007	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:41:05.031759+07
3008	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-20 10:41:42.668108+07
3009	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:41:43.048139+07
3010	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-20 10:41:43.448924+07
3011	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-20 10:41:43.760679+07
3012	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-20 10:41:44.072378+07
3069	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 10:45:52.23583+07
3070	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 10:45:52.71746+07
3071	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-23 10:45:53.039088+07
3072	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-23 10:45:53.339468+07
3114	1	card.moved	365	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-23 14:31:07.980648+07
3134	1	notification.read	1834	\N	2026-11-24 09:00:22.082211+07
3188	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[]},"contactUsersByApp":{"4":[]}}	2026-11-25 10:42:38.836013+07
3189	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[]},"contactUsersByApp":{"4":[13]}}	2026-11-25 10:42:43.69883+07
3225	13	notification.read	1995	\N	2026-11-26 09:00:07.157479+07
3232	1	card.edited	371	{"fields":["taskType"]}	2026-11-30 08:51:18.654166+07
3267	1	card.edited	373	{"fields":["priority"]}	2026-11-30 15:49:44.142137+07
3268	1	card.assigned	373	{"from":null,"to":13}	2026-11-30 15:49:44.195612+07
3315	1	card.moved	29	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:49:01.566617+07
3316	1	card.edited	29	{"fields":["priority"]}	2026-11-30 16:49:01.626268+07
2933	1	comment.created	4	{"commentId":166}	2026-11-19 16:18:31.696558+07
1671	1	card.moved	139	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-03 15:26:29.212775+07
1672	1	card.moved	139	{"from":"รอดำเนินการ","to":"รอรับเรื่อง"}	2026-11-03 15:26:38.825416+07
1673	1	card.moved	139	{"from":"รอรับเรื่อง","to":"กำลังดำเนินการ"}	2026-11-03 15:26:49.145781+07
1674	1	card.moved	139	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-03 15:27:00.836161+07
1675	1	card.moved	138	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-03 15:28:24.162429+07
1676	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-04 09:07:20.897307+07
1677	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-04 09:07:20.959482+07
1678	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-04 09:07:20.986391+07
1679	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-04 09:07:21.019429+07
1680	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-04 09:07:21.048661+07
1681	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-04 09:07:21.079514+07
1682	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-04 09:07:21.115714+07
1683	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-04 09:07:21.149168+07
1684	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-04 09:07:21.180217+07
1685	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-04 09:07:21.216965+07
2957	1	card.edited	361	{"fields":["taskType"]}	2026-11-20 08:51:29.131996+07
3013	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:59:11.375801+07
3014	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 10:59:20.596872+07
3015	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-20 10:59:21.005769+07
3073	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 10:46:02.402405+07
3074	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 10:46:02.784083+07
3075	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-23 10:46:03.132134+07
3076	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-23 10:46:03.457858+07
3115	1	card.moved	365	{"from":"รอดำเนินการ","to":"เสร็จสิ้น","toStatusId":4}	2026-11-23 14:36:31.512953+07
1695	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-04 09:07:23.104097+07
1696	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-04 09:07:23.152314+07
1697	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-04 09:07:23.196779+07
1698	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-04 09:07:23.22761+07
1699	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-04 09:07:23.268244+07
1700	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-04 09:07:23.304127+07
1701	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-04 09:07:23.345675+07
1702	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-04 09:07:23.378023+07
1703	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-04 09:07:23.400924+07
1704	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-04 09:07:23.439745+07
3135	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-24 09:03:54.135519+07
3136	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-24 09:03:57.937246+07
3137	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-24 09:04:00.356513+07
3190	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[]},"contactUsersByApp":{"4":[]}}	2026-11-25 10:42:49.536095+07
3226	24	card.edited	281	{"fields":["labels"]}	2026-11-26 13:00:01.065432+07
3233	1	card.moved	371	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-30 08:51:22.907687+07
3269	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-30 15:50:52.529464+07
2934	1	comment.deleted	4	{"commentId":166}	2026-11-19 16:18:46.366243+07
2958	1	card.moved	361	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-20 08:51:37.303685+07
2959	1	card.moved	361	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-20 08:51:39.037982+07
2962	1	card.moved	361	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 08:51:49.719989+07
3016	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-20 11:10:59.045833+07
3017	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-20 11:10:59.484912+07
3077	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-23 10:49:28.254046+07
3116	1	notification.read	1789	\N	2026-11-23 16:19:39.015862+07
3138	1	card.moved	361	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-24 09:04:10.905481+07
3191	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[]},"contactUsersByApp":{"4":[13]}}	2026-11-25 10:46:22.152913+07
3227	24	card.edited	281	{"fields":["priority"]}	2026-11-26 13:00:28.869883+07
3236	1	card.moved	371	{"from":"Review","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-30 08:51:36.673568+07
3270	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-30 15:51:24.234686+07
3317	1	card.moved	43	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:49:07.493073+07
3318	1	card.edited	43	{"fields":["priority"]}	2026-11-30 16:49:07.537451+07
3319	1	card.moved	31	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:49:13.225709+07
3320	1	card.edited	31	{"fields":["priority"]}	2026-11-30 16:49:13.262117+07
2935	1	comment.created	4	{"commentId":167}	2026-11-19 16:20:23.647431+07
2960	1	card.moved	361	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-20 08:51:42.398213+07
1755	1	card.moved	82	{"from":"g","to":"กำลังดำเนินการ"}	2026-11-04 09:38:33.754144+07
3018	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-20 11:27:25.773272+07
3019	2	notification.contact	\N	{"message":"??????????????????????????","appId":4,"companyId":5,"appName":"POS","companyName":"???????????"}	2026-11-20 11:27:25.884216+07
3020	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-20 11:27:26.234667+07
3021	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-20 11:27:37.332538+07
1760	1	card.unlocked	234	{"status":"เสร็จสิ้น"}	2026-11-05 13:48:10.620391+07
3078	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-23 10:49:40.081541+07
3079	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-23 10:49:51.626621+07
3117	1	notification.read	1773	\N	2026-11-23 16:31:59.038767+07
3139	1	app.period	11	\N	2026-11-24 09:08:24.460308+07
3141	1	app.period	11	\N	2026-11-24 09:08:42.524287+07
3192	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[]},"contactUsersByApp":{"4:5":[13],"4:6":[23]}}	2026-11-25 10:57:28.020674+07
3237	1	card.moved	371	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-30 08:51:40.691431+07
1768	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-06 08:41:10.46988+07
1769	1	card.moved	138	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-06 08:41:22.415145+07
1770	1	card.moved	138	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-06 08:41:29.402589+07
1771	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-06 08:41:36.079962+07
1772	1	card.moved	138	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-06 08:41:42.847362+07
1773	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-06 08:41:55.065339+07
1774	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-06 14:57:22.607679+07
1775	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-06 14:59:33.855549+07
1776	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-06 15:00:30.656964+07
1777	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-06 15:00:47.085856+07
1778	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-06 15:01:00.836574+07
3271	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-30 16:16:22.286149+07
1780	1	card.moved	99	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-06 15:06:03.53358+07
3272	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-30 16:16:29.531207+07
1784	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-06 15:30:38.363621+07
2936	1	contract.renewed	4	{"startedAt":"2026-11-12","expiresAt":"2027-11-12","maHours":80,"carriedHours":40}	2026-11-19 16:28:29.065301+07
1790	1	card.edited	234	{"fields":["taskType"]}	2026-11-09 10:30:06.877629+07
1791	1	card.edited	16	{"fields":["taskType"]}	2026-11-09 10:30:06.97069+07
1792	1	card.edited	234	{"fields":["taskType"]}	2026-11-09 10:31:14.540143+07
1793	1	card.edited	16	{"fields":["taskType"]}	2026-11-09 10:31:14.687304+07
1794	1	card.edited	98	{"fields":["taskType"]}	2026-11-09 10:52:19.558008+07
1795	1	card.edited	234	{"fields":["taskType"]}	2026-11-09 11:01:35.57269+07
1796	1	card.edited	234	{"fields":["taskType"]}	2026-11-09 11:32:57.215647+07
1797	1	card.edited	234	{"fields":["taskType"]}	2026-11-09 11:55:31.668305+07
1798	1	card.edited	234	{"fields":["taskType"]}	2026-11-09 11:55:43.746967+07
1799	1	card.moved	82	{"from":"กำลังดำเนินการ","to":"เสร็จสิ้น"}	2026-11-09 11:56:44.405294+07
1800	1	card.moved	84	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-09 11:56:47.634127+07
1801	1	card.moved	138	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-09 13:46:11.024811+07
2961	1	card.timeLogged	361	{"actualFixDuration":36000}	2026-11-20 08:51:47.599454+07
1808	29	card.created	277	{"title":"อยากเเก้ ui ใหม่"}	2026-11-09 16:16:42.785359+07
1809	1	card.edited	277	{"fields":["taskType"]}	2026-11-09 16:17:04.201814+07
1810	1	card.moved	277	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-09 16:17:12.049555+07
1811	1	card.moved	277	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-09 16:17:29.258814+07
1812	1	card.moved	277	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-09 16:17:36.747238+07
1813	1	card.moved	277	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-09 16:17:59.361559+07
1822	29	card.created	281	{"title":"l"}	2026-11-10 08:27:55.85294+07
1823	1	card.moved	281	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-10 08:28:07.901001+07
1824	1	card.moved	281	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-10 08:33:50.728772+07
1825	1	card.moved	281	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-10 08:33:54.119789+07
1826	1	card.moved	281	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-10 08:34:16.861108+07
1827	1	card.unlocked	281	{"status":"เสร็จสิ้น"}	2026-11-10 08:34:48.711816+07
1828	1	card.moved	281	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-10 08:34:53.780463+07
1829	1	card.moved	281	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-10 08:35:02.15096+07
1830	1	card.unlocked	281	{"status":"เสร็จสิ้น"}	2026-11-10 08:36:27.56193+07
1832	1	card.moved	281	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-10 08:36:31.110153+07
1833	1	card.moved	281	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-10 08:36:39.524837+07
1834	1	card.unlocked	281	{"status":"เสร็จสิ้น"}	2026-11-10 08:39:08.01667+07
1835	1	card.unlocked	277	{"status":"เสร็จสิ้น"}	2026-11-10 08:39:23.322218+07
1836	1	card.moved	277	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-10 08:39:26.871234+07
1837	1	card.moved	281	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-10 08:39:28.310182+07
1838	1	card.moved	234	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-10 08:39:29.70547+07
1839	1	card.unlocked	82	{"status":"เสร็จสิ้น"}	2026-11-10 08:39:42.562844+07
1842	1	card.moved	281	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-10 09:07:48.396166+07
1843	1	card.unlocked	281	{"status":"เสร็จสิ้น"}	2026-11-10 09:42:11.227642+07
1844	1	rule.created	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-10 13:51:12.658756+07
1845	1	card.edited	281	{"fields":["taskType"]}	2026-11-10 14:08:33.740906+07
1846	1	card.moved	281	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-11 11:47:20.800012+07
1847	1	card.moved	281	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-11 11:47:26.662844+07
1848	1	card.moved	277	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-11 11:47:53.144276+07
1849	1	card.unlocked	281	{"status":"เสร็จสิ้น"}	2026-11-11 11:48:10.725704+07
1850	1	card.moved	281	{"from":"เสร็จสิ้น","to":"Review"}	2026-11-11 11:48:13.50504+07
1851	1	card.unlocked	277	{"status":"เสร็จสิ้น"}	2026-11-11 14:00:57.291589+07
1852	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 13:08:45.328365+07
1853	1	permission.refreshed	\N	\N	2026-11-12 13:08:45.467699+07
1854	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 13:09:26.525596+07
1855	1	auth.profileUpdated	\N	{"name":"aom"}	2026-11-12 13:09:26.602304+07
1856	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 13:10:48.703252+07
1857	1	user.updated	1	{"name":"aom"}	2026-11-12 13:10:48.776116+07
1858	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 13:14:37.13683+07
1859	2	auth.login	\N	{"email":"arthitaya@gmail.com","redacted":["password"]}	2026-11-12 13:21:35.014987+07
1860	2	auth.emailChanged	\N	{"email":"ranger34602@gmail.com","redacted":["currentPassword"]}	2026-11-12 13:22:48.316615+07
1861	2	card.created	283	{"title":"dfrtgyuiop"}	2026-11-12 13:23:11.707948+07
1862	1	card.moved	283	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-12 13:23:18.036882+07
1863	1	card.moved	283	{"from":"รอดำเนินการ","to":"เสร็จสิ้น"}	2026-11-12 13:23:32.694611+07
1864	2	auth.login	\N	{"email":"ranger34602@gmail.com","redacted":["password"]}	2026-11-12 13:24:40.318656+07
1865	2	auth.emailChanged	\N	{"email":"a@gmail.com","redacted":["currentPassword"]}	2026-11-12 13:25:05.381948+07
1866	1	contract.renewed	4	{"startedAt":"2026-11-12","expiresAt":"2027-11-12","maHours":80,"carriedHours":40}	2026-11-12 13:55:52.560468+07
1868	1	contract.renewed	4	{"startedAt":"2026-11-12","expiresAt":"2027-11-12","maHours":80,"carriedHours":40}	2026-11-12 14:07:16.183164+07
1870	1	contract.renewed	4	{"startedAt":"2026-11-12","expiresAt":"2027-11-12","maHours":80,"carriedHours":40}	2026-11-12 14:32:25.721937+07
1871	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:14:14.544066+07
1873	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:31:22.635+07
1874	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:31:38.204851+07
1875	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:32:29.064467+07
1876	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:32:45.774025+07
1877	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:33:03.002976+07
1878	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:33:26.974669+07
1879	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:33:46.540339+07
1880	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:34:30.126348+07
1881	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-12 16:34:51.69978+07
1882	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:11:26.19886+07
2937	1	contract.created	4	{"companyId":4,"startedAt":"2026-11-18","expiresAt":"2027-06-17","maHours":40}	2026-11-19 16:31:28.260646+07
1884	1	rule.created	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:39:38.738792+07
1885	1	rule.created	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:39:50.909339+07
1886	1	rule.created	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:40:01.664077+07
1887	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:47:01.823118+07
1888	1	card.edited	94	{"fields":["taskType"]}	2026-11-16 08:48:58.19209+07
1889	1	card.moved	94	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-16 08:48:58.238107+07
1890	1	card.moved	235	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-16 08:48:58.290549+07
1891	1	card.moved	235	{"from":"กำลังดำเนินการ","to":"รอดำเนินการ"}	2026-11-16 08:48:58.354437+07
1892	1	card.moved	94	{"from":"รอดำเนินการ","to":"รอรับเรื่อง"}	2026-11-16 08:48:58.431043+07
2963	1	card.edited	359	{"fields":["taskType"]}	2026-11-20 09:13:22.741884+07
1894	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 08:52:29.438427+07
1895	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:54:02.472244+07
1896	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 08:54:02.715337+07
1897	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:54:02.757904+07
1898	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:54:02.784635+07
1899	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:54:02.815997+07
1900	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 08:54:02.835105+07
1901	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 08:54:02.855103+07
1902	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 08:54:02.878262+07
1903	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 08:54:02.916545+07
1904	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 08:54:02.958321+07
1905	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 08:54:02.985985+07
1906	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 08:54:03.00713+07
1907	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 08:54:03.031934+07
1908	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 08:54:03.063312+07
1909	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 08:54:03.092124+07
1910	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 08:54:03.123134+07
3022	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-20 15:32:06.392044+07
3080	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 11:05:05.735409+07
3118	1	notification.read	1770	\N	2026-11-23 16:32:29.060814+07
3119	1	notification.read	1767	\N	2026-11-23 16:32:31.89129+07
3140	1	contract.renewed	11	{"startedAt":"2026-11-24","expiresAt":"2027-11-24","maHours":50,"carriedHours":40}	2026-11-24 09:08:34.772375+07
3193	1	card.moved	365	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-25 11:19:36.697613+07
3238	1	card.moved	371	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-30 08:51:54.94021+07
3273	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-30 16:16:37.282563+07
2938	1	app.period	4	\N	2026-11-19 16:32:45.631133+07
2964	1	card.moved	234	{"from":"Review","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:14:53.313371+07
2967	1	card.unlocked	361	{"status":"เสร็จสิ้น"}	2026-11-20 09:15:04.315457+07
3023	1	system-reports.created	\N	{"title":"SMOKE TEST - หน้าแจ้งปัญหาไม่ขึ้น","description":"ทดสอบส่งรายงานบั๊กพร้อมแนบภาพหน้าจอ","pageUrl":"/issues/new"}	2026-11-20 15:32:06.479671+07
3024	1	system-reports.status	1	{"status":"in_progress"}	2026-11-20 15:32:06.531616+07
3081	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 11:11:50.06795+07
3120	2	card.created	366	{"title":"q"}	2026-11-23 16:46:24.183882+07
3121	2	card.created	367	{"title":"ไ"}	2026-11-23 16:46:37.671501+07
3142	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 09:18:38.823341+07
3194	1	card.moved	364	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-25 11:19:55.833631+07
3239	1	card.edited	370	{"fields":["taskType"]}	2026-11-30 08:52:22.060339+07
3274	1	attachment.removed	13	\N	2026-11-30 16:27:59.093319+07
1935	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:54:05.066107+07
2939	1	contract.updated	11	{"companyId":6,"startedAt":"2026-10-01","expiresAt":"2026-11-19","maHours":40}	2026-11-19 16:33:27.999631+07
2965	1	card.moved	203	{"from":"Review","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:14:54.6303+07
2975	1	card.moved	283	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-20 09:15:20.800901+07
3025	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-20 15:42:00.17998+07
3027	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:38:41.922713+07
3082	2	system-reports.created	\N	{"title":"ทดสอบ","description":"ด","problemType":"other"}	2026-11-23 11:21:00.98824+07
3122	2	card.created	368	{"title":"v"}	2026-11-23 16:47:10.423436+07
3143	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 09:18:46.818696+07
3195	1	card.moved	364	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-25 11:19:56.09385+07
3240	1	card.moved	370	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-30 08:52:23.93347+07
3275	1	card.edited	14	{"fields":["priority"]}	2026-11-30 16:43:36.654753+07
1991	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:54:07.484308+07
1992	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 08:54:07.774987+07
1993	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:54:45.690757+07
1994	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 08:54:46.059412+07
1995	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 08:55:58.18738+07
1996	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:58:11.162888+07
1997	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 08:58:11.459455+07
1998	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:58:11.500538+07
1999	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:58:11.529608+07
2000	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 08:58:11.555022+07
2001	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 08:58:11.582331+07
2002	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 08:58:11.621705+07
2003	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 08:58:11.650662+07
2004	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 08:58:11.675655+07
2005	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 08:58:11.715665+07
2006	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 08:58:11.744022+07
2007	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 08:58:11.774369+07
2008	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 08:58:11.80462+07
2009	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 08:58:11.848984+07
2010	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 08:58:11.882819+07
2011	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 08:58:11.915694+07
2012	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 08:58:12.537137+07
2940	1	contract.renewed	11	{"startedAt":"2026-11-20","expiresAt":"2027-11-20","maHours":80,"carriedHours":40}	2026-11-19 16:33:41.704771+07
2966	1	card.moved	233	{"from":"Review","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:15:02.169243+07
2968	1	card.unlocked	358	{"status":"เสร็จสิ้น"}	2026-11-20 09:15:05.187316+07
2970	1	card.moved	361	{"from":"เสร็จสิ้น","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:15:08.089317+07
2972	1	card.moved	235	{"from":"เสร็จสิ้น","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:15:10.669342+07
2981	1	card.moved	361	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-20 09:15:48.506614+07
3026	2	card.created	363	{"title":"s"}	2026-11-20 16:35:17.677356+07
3028	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:38:53.182111+07
3083	1	card.unlocked	235	{"status":"เสร็จสิ้น"}	2026-11-23 11:42:34.158316+07
3123	2	card.created	369	{"title":"y"}	2026-11-23 16:48:20.006593+07
3124	2	card.created	370	{"title":"n"}	2026-11-23 16:48:24.727721+07
3125	2	card.created	371	{"title":"p"}	2026-11-23 16:48:41.351144+07
3126	2	card.created	372	{"title":"o"}	2026-11-23 16:49:02.524101+07
3144	1	contract.created	4	{"companyId":4,"startedAt":"2026-11-24","expiresAt":"2026-11-28","maHours":null}	2026-11-24 09:29:48.618907+07
3145	1	contract.deleted	4	\N	2026-11-24 09:30:00.67577+07
3196	1	card.moved	235	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-25 11:20:22.738616+07
3198	1	card.moved	365	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-25 11:20:25.783602+07
3241	1	card.moved	370	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-30 08:52:25.1711+07
3242	1	card.moved	370	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-30 08:52:26.890548+07
3276	1	card.edited	89	{"fields":["priority"]}	2026-11-30 16:43:41.93285+07
3278	1	card.edited	92	{"fields":["priority"]}	2026-11-30 16:43:50.786625+07
2037	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:58:14.119716+07
2941	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-19 16:36:21.931365+07
2969	1	card.unlocked	235	{"status":"เสร็จสิ้น"}	2026-11-20 09:15:06.22651+07
2971	1	card.moved	358	{"from":"เสร็จสิ้น","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:15:09.296542+07
2973	1	card.moved	283	{"from":"เสร็จสิ้น","to":"รอรับเรื่อง","toStatusId":1}	2026-11-20 09:15:12.101239+07
3029	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:39:05.323535+07
3030	24	help-center.contact	\N	{"supportEmail":"test@example.com"}	2026-11-23 08:39:05.422258+07
3031	24	help-center.contact	\N	{"supportEmail":"support@issuetrack.com"}	2026-11-23 08:39:05.484658+07
3084	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-23 12:03:37.159587+07
3146	1	contract.created	11	{"companyId":6,"startedAt":"2026-11-15","expiresAt":"2026-11-27","maHours":50}	2026-11-24 09:30:16.94191+07
3147	1	app.period	11	\N	2026-11-24 09:30:32.032209+07
3197	1	card.moved	235	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-25 11:20:24.337799+07
3199	1	card.moved	358	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-25 11:20:30.772464+07
3243	1	card.timeLogged	370	{"actualFixDuration":144000}	2026-11-30 08:52:33.213708+07
3277	1	card.edited	88	{"fields":["priority"]}	2026-11-30 16:43:46.086432+07
3279	1	card.edited	318	{"fields":["priority"]}	2026-11-30 16:43:56.530022+07
2222	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 09:10:15.867404+07
2942	2	card.created	358	{"title":"ก"}	2026-11-19 16:36:45.339121+07
2944	1	card.moved	358	{"from":"รอรับเรื่อง","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-19 16:36:58.816379+07
2974	1	card.edited	283	{"fields":["taskType"]}	2026-11-20 09:15:19.324412+07
2978	1	card.moved	358	{"from":"รอรับเรื่อง","to":"Review","toStatusId":7}	2026-11-20 09:15:33.057897+07
3032	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:39:19.099759+07
3085	2	system-reports.created	\N	{"title":"SMOKE merge attachments 1843","description":"smoke","problemType":"bug"}	2026-11-23 12:03:37.560299+07
3148	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-24 09:53:07.885909+07
2093	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 08:58:16.579028+07
2094	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 08:58:16.888267+07
2095	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 08:58:17.225424+07
3200	1	card.moved	358	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-25 11:20:32.417399+07
3244	1	card.moved	370	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-30 08:52:36.786897+07
3280	1	card.edited	319	{"fields":["priority"]}	2026-11-30 16:44:02.253839+07
2101	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:00:24.43657+07
2102	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 09:00:24.602737+07
2103	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:00:24.643937+07
2104	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:00:24.68695+07
2105	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:00:24.71211+07
2106	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 09:00:24.736061+07
2107	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 09:00:24.763936+07
2108	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 09:00:24.787672+07
2109	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 09:00:24.811523+07
2110	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 09:00:24.841362+07
2111	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 09:00:24.86937+07
2112	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 09:00:24.903723+07
2113	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 09:00:24.933366+07
2114	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 09:00:24.970783+07
2115	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 09:00:25.014202+07
2116	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 09:00:25.041593+07
2117	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:00:25.801137+07
2332	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:22:32.558311+07
2334	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:23:07.687043+07
2335	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:23:08.006969+07
2943	1	card.edited	358	{"fields":["taskType"]}	2026-11-19 16:36:55.877609+07
2976	1	card.edited	235	{"fields":["taskType"]}	2026-11-20 09:15:24.186426+07
2977	1	card.moved	235	{"from":"รอรับเรื่อง","to":"Review","toStatusId":7}	2026-11-20 09:15:26.103266+07
2980	1	card.moved	358	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 09:15:43.571545+07
2982	1	card.moved	233	{"from":"รอรับเรื่อง","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-20 09:15:50.156179+07
3033	24	system-reports.created	\N	{"title":"validation probe","description":"probe","problemType":"bug"}	2026-11-23 08:39:19.346213+07
3086	1	help-center.contact	\N	{"supportEmail":"arthitayakha@gmail.com","supportPhone":"02-123-4567","workingHours":"จันทร์ - ศุกร์ 09:00 - 18:00 น."}	2026-11-23 13:31:19.070938+07
3149	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 09:54:57.370053+07
3201	1	rule.created	301	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → เพิ่มคอมเมนต์อัตโนมัติ"}	2026-11-25 13:11:06.918056+07
3245	1	rule.created	302	{"ruleName":"เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ"}	2026-11-30 09:18:49.506835+07
3281	1	card.edited	360	{"fields":["priority"]}	2026-11-30 16:44:06.158289+07
2142	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:00:27.758133+07
2945	1	card.moved	358	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-19 16:37:00.525246+07
2979	1	card.edited	233	{"fields":["taskType"]}	2026-11-20 09:15:41.21732+07
3034	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:43:05.538514+07
3087	1	contract.hoursPurchased	4	{"hours":10,"carriedHours":0}	2026-11-23 13:31:42.385027+07
3150	1	app.period	4	\N	2026-11-24 09:57:47.425022+07
3202	1	card.moved	233	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-25 13:12:10.025898+07
3203	1	comment.created	233	{"commentId":169,"automated":true}	2026-11-25 13:12:10.121211+07
3246	1	status.updated	7	{"name":"กรอกเวลาจริง","description":"กรอกเวลา","color":"purple"}	2026-11-30 09:25:50.357046+07
3282	1	card.edited	6	{"fields":["priority"]}	2026-11-30 16:44:28.729375+07
3290	1	card.moved	37	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:57.175563+07
2198	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:00:30.528919+07
2199	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 09:00:30.829234+07
2200	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:00:31.132474+07
2207	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:10:14.719211+07
2208	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 09:10:15.143704+07
2209	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:10:15.217295+07
2210	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:10:15.279875+07
2211	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:10:15.340313+07
2212	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 09:10:15.384386+07
2213	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 09:10:15.434468+07
2214	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 09:10:15.482748+07
2215	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 09:10:15.549272+07
2216	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 09:10:15.606356+07
2217	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 09:10:15.652844+07
2218	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 09:10:15.698821+07
2219	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 09:10:15.743211+07
2220	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 09:10:15.789363+07
2221	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 09:10:15.826575+07
2223	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:10:16.942622+07
2946	1	card.timeLogged	358	{"actualFixDuration":288000}	2026-11-19 16:37:06.38135+07
2983	1	card.timeLogged	235	{"actualFixDuration":36000}	2026-11-20 09:16:46.055632+07
3035	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-23 08:43:46.503394+07
3036	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-23 08:43:46.885963+07
3037	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-23 08:43:47.186065+07
3038	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:43:47.499357+07
3088	1	app.period	4	\N	2026-11-23 13:32:20.115465+07
2233	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 09:10:17.707426+07
2234	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:10:17.754813+07
2235	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:10:17.790695+07
2236	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:10:17.830812+07
2237	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 09:10:17.861653+07
2238	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 09:10:17.913969+07
2239	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 09:10:17.951892+07
2240	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 09:10:17.988806+07
2241	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 09:10:18.034776+07
2242	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 09:10:18.079938+07
2243	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 09:10:18.113888+07
2244	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 09:10:18.156051+07
2245	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 09:10:18.184402+07
2246	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 09:10:18.216903+07
2247	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 09:10:18.246727+07
2248	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:10:19.331504+07
3091	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-23","maHours":40}	2026-11-23 13:37:45.301716+07
3151	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 10:47:18.894716+07
3204	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-25 13:28:49.213207+07
3205	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-25 13:28:51.566473+07
3247	1	rule.deleted	302	{"ruleName":"เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ"}	2026-11-30 09:36:33.188546+07
3283	1	card.moved	6	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:30.75762+07
2328	1	app.created	\N	{"name":"ZZ-VERIFY-TEMP"}	2026-11-16 09:21:16.925924+07
2329	1	app.deleted	19	\N	2026-11-16 09:21:16.962473+07
2330	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:21:23.246641+07
2947	1	card.moved	358	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-19 16:37:08.833012+07
2984	1	card.moved	235	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 09:17:04.923196+07
3039	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:44:50.219444+07
3040	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:44:50.598263+07
3089	1	contract.hoursPurchased	4	{"hours":10,"carriedHours":0}	2026-11-23 13:32:28.047273+07
3152	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 10:47:28.691004+07
3206	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-25 13:28:54.354894+07
3248	1	rule.created	303	{"ruleName":"เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ"}	2026-11-30 09:36:57.898578+07
3284	1	card.edited	36	{"fields":["priority"]}	2026-11-30 16:44:34.355206+07
3285	1	card.moved	36	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:38.22186+07
3289	1	card.moved	78	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:55.646813+07
2304	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:10:22.549734+07
2305	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 09:10:22.896268+07
2306	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:10:23.264648+07
2313	1	user.updated	2	{"email":"a@gmail.com","name":"arthitaya","roleId":3,"positionId":null,"companyId":5,"redacted":["password"]}	2026-11-16 09:11:43.964009+07
2314	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:12:08.953582+07
2316	2	card.created	318	{"title":"ฟ"}	2026-11-16 09:12:38.972002+07
2317	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:17:51.065466+07
2318	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:18:08.424526+07
2319	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:18:31.442531+07
2320	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 09:18:31.760143+07
2321	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:18:32.169366+07
2322	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 09:18:32.522476+07
2323	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-16 09:18:32.871563+07
2324	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:20:33.131596+07
2326	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:21:16.16768+07
2327	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:21:16.467459+07
2325	\N	auth.login	\N	{"email":"zz-verify-customer@example.com","redacted":["password"]}	2026-11-16 09:21:15.858762+07
2331	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:22:04.184494+07
2652	1	app.period	4	\N	2026-11-17 08:27:33.305792+07
2336	1	app.created	\N	{"name":"ZZ-VERIFY-TEMP"}	2026-11-16 09:23:08.471815+07
2337	1	app.deleted	20	\N	2026-11-16 09:23:08.504973+07
2333	\N	auth.login	\N	{"email":"zz-verify-customer@example.com","redacted":["password"]}	2026-11-16 09:23:07.3643+07
2340	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:24:44.889744+07
2341	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:24:45.266702+07
2342	1	app.created	\N	{"name":"ZZ-VERIFY-TEMP"}	2026-11-16 09:24:45.862529+07
2343	1	app.deleted	21	\N	2026-11-16 09:24:45.897543+07
2338	\N	auth.login	\N	{"email":"zz-verify-customer@example.com","redacted":["password"]}	2026-11-16 09:24:44.003421+07
2339	\N	auth.login	\N	{"email":"zz-verify-orphan@example.com","redacted":["password"]}	2026-11-16 09:24:44.446829+07
2344	1	card.moved	235	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ"}	2026-11-16 09:25:02.593708+07
2345	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:28:04.201092+07
2348	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:34:43.728204+07
2349	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:34:44.035436+07
2350	1	app.created	\N	{"name":"ZZ-VERIFY-TEMP"}	2026-11-16 09:34:44.590013+07
2351	1	app.deleted	22	\N	2026-11-16 09:34:44.620044+07
2346	\N	auth.login	\N	{"email":"zz-verify-customer@example.com","redacted":["password"]}	2026-11-16 09:34:42.970966+07
2347	\N	auth.login	\N	{"email":"zz-verify-orphan@example.com","redacted":["password"]}	2026-11-16 09:34:43.344729+07
2352	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:37:30.299964+07
2353	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 09:37:56.062138+07
2354	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 09:37:56.921947+07
2355	2	card.created	319	{"title":"เข้าไม่ได้"}	2026-11-16 09:40:16.179563+07
2356	1	card.moved	98	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-16 09:51:08.422926+07
2357	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:59:13.539997+07
2358	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 09:59:13.711771+07
2359	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:59:13.764828+07
2360	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:59:13.795327+07
2361	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 09:59:13.822821+07
2362	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 09:59:13.851691+07
2363	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 09:59:13.88274+07
2364	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 09:59:13.917004+07
2365	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 09:59:13.958715+07
2366	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 09:59:13.987442+07
2367	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 09:59:14.016869+07
2368	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 09:59:14.052345+07
2369	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 09:59:14.081646+07
2370	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 09:59:14.113285+07
2371	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 09:59:14.143285+07
2372	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 09:59:14.166298+07
2373	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:59:14.875157+07
2948	1	contract.hoursPurchased	4	{"hours":10,"carriedHours":0}	2026-11-19 16:37:32.105612+07
2985	1	card.moved	233	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-20 09:17:22.364486+07
2988	1	card.unlocked	233	{"status":"เสร็จสิ้น"}	2026-11-20 09:17:31.691325+07
3041	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:45:17.433767+07
3042	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:45:17.720312+07
3090	1	app.period	4	\N	2026-11-23 13:32:57.684546+07
3153	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-24 11:19:50.381152+07
3207	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-25 13:48:23.583332+07
3249	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-30 09:51:43.268262+07
3286	1	card.moved	80	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:39.348495+07
3291	1	card.moved	40	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:58.988034+07
2949	1	contract.created	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-19","maHours":40}	2026-11-19 16:40:05.250239+07
2986	1	card.timeLogged	233	{"actualFixDuration":36000}	2026-11-20 09:17:27.399144+07
3043	1	comment.created	361	{"commentId":168}	2026-11-23 08:45:18.546727+07
3092	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-23","maHours":40}	2026-11-23 13:38:09.14358+07
3094	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-23","maHours":40}	2026-11-23 13:38:24.23325+07
3154	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 13:31:06.293631+07
3155	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 13:31:14.98138+07
3156	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 13:31:26.691195+07
3157	24	help-center.contact	\N	{"contactUserIds":[13]}	2026-11-24 13:31:26.834966+07
3158	24	help-center.contact	\N	{"contactUserIds":[]}	2026-11-24 13:31:26.906128+07
3208	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-25 13:48:32.287018+07
3250	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-30 09:52:07.115717+07
3287	1	card.moved	38	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:44:40.558087+07
3292	1	card.moved	42	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:45:00.332991+07
2398	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:59:16.633814+07
2950	1	contract.updated	4	{"companyId":5,"startedAt":"2026-11-12","expiresAt":"2026-11-19","maHours":10}	2026-11-19 16:41:07.876465+07
2987	1	card.moved	233	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 09:17:30.178446+07
3044	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:45:33.3996+07
3045	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-23 08:45:33.741057+07
3046	1	comment.deleted	361	{"commentId":168}	2026-11-23 08:45:33.7658+07
3093	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-24","maHours":40}	2026-11-23 13:38:16.676127+07
3097	1	contract.renewed	11	{"startedAt":"2026-11-24","expiresAt":"2027-11-24","maHours":10,"carriedHours":0}	2026-11-23 13:39:37.798048+07
3159	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-24 13:48:34.66046+07
3209	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-25 13:48:43.774481+07
3251	24	status.updated	7	{"name":"CHECK_RENAME_TEMP"}	2026-11-30 09:52:07.434054+07
3288	1	card.edited	78	{"fields":["priority"]}	2026-11-30 16:44:45.332547+07
2454	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 09:59:19.261731+07
2455	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 09:59:19.634819+07
2456	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 09:59:20.037117+07
2463	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:01:17.902433+07
2464	1	card.edited	283	{"fields":["taskType"]}	2026-11-16 10:01:18.078031+07
2465	1	card.edited	319	{"fields":["taskType"]}	2026-11-16 10:01:18.386129+07
2468	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:05:03.912313+07
2469	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:09:32.536193+07
2470	1	card.moved	98	{"from":"รอดำเนินการ","to":"รอรับเรื่อง"}	2026-11-16 10:14:18.923362+07
2471	1	card.edited	98	{"fields":["taskType"]}	2026-11-16 10:14:34.235779+07
2472	1	card.moved	98	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-16 10:14:37.551236+07
2473	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:23:40.521119+07
2474	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 10:23:40.816432+07
2475	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 10:23:40.860019+07
2476	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 10:23:40.890972+07
2477	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-16 10:23:40.919449+07
2478	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-16 10:23:40.940811+07
2479	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-16 10:23:40.965012+07
2480	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-16 10:23:40.997392+07
2481	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-16 10:23:41.032333+07
2482	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-16 10:23:41.061386+07
2483	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-16 10:23:41.093682+07
2484	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-16 10:23:41.124857+07
2485	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-16 10:23:41.14279+07
2486	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-16 10:23:41.1716+07
2487	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-16 10:23:41.189557+07
2488	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-16 10:23:41.219516+07
2489	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 10:23:42.01133+07
2989	1	card.moved	233	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-20 09:17:32.641147+07
3047	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:53:03.347862+07
3048	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:53:07.775321+07
3049	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:53:08.861213+07
3050	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-23 08:53:09.632359+07
3095	1	contract.updated	11	{"companyId":5,"startedAt":"2026-09-01","expiresAt":"2026-11-23","maHours":40}	2026-11-23 13:38:43.781593+07
3160	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 14:26:21.68233+07
3164	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 14:26:48.311939+07
3165	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-24 14:26:48.69678+07
3166	1	help-center.contact	\N	{"contactUserIds":[13],"contactUsersByCompany":{"6":[23]}}	2026-11-24 14:26:48.780223+07
3167	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[],"6":[23]}}	2026-11-24 14:26:48.888367+07
3168	1	help-center.contact	\N	{"contactUserIds":[],"contactUsersByCompany":{}}	2026-11-24 14:26:48.996661+07
3210	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-25 13:54:08.809748+07
3252	24	status.updated	7	{"name":"????????????"}	2026-11-30 09:52:07.532915+07
3293	1	card.edited	26	{"fields":["priority"]}	2026-11-30 16:45:19.714021+07
2514	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:23:43.604619+07
2990	1	card.unlocked	358	{"status":"เสร็จสิ้น"}	2026-11-20 09:21:25.7221+07
3051	2	card.created	364	{"title":"ทดสอบ"}	2026-11-23 09:12:01.482678+07
3096	1	contract.renewed	11	{"startedAt":"2026-11-22","expiresAt":"2026-11-23","maHours":50,"carriedHours":40}	2026-11-23 13:39:11.810781+07
3099	1	contract.hoursPurchased	4	{"hours":10,"carriedHours":0}	2026-11-23 13:40:06.934014+07
3161	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 14:26:33.358629+07
3162	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[13],"6":[23]}}	2026-11-24 14:26:33.433484+07
3163	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-24 14:26:33.865178+07
3211	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-25 14:11:10.458831+07
3253	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-30 09:52:34.778365+07
3294	1	card.moved	26	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:45:21.781165+07
2991	1	card.unlocked	235	{"status":"เสร็จสิ้น"}	2026-11-20 09:21:31.85377+07
3052	1	card.edited	364	{"fields":["taskType"]}	2026-11-23 09:14:03.25174+07
3098	1	app.period	11	\N	2026-11-23 13:39:45.991785+07
3169	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 14:41:28.459777+07
3170	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-24 14:41:38.143201+07
3171	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-24 14:41:38.722937+07
2570	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:23:46.088199+07
2571	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 10:23:46.408398+07
2572	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 10:23:46.738734+07
3172	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[13]}}	2026-11-24 14:41:38.971228+07
3173	1	help-center.contact	\N	{"contactUsersByCompany":{}}	2026-11-24 14:41:39.092278+07
3212	1	label.created	\N	{"name":"MA หมดอายุ","color":"red"}	2026-11-25 14:36:59.884634+07
3254	24	status.updated	7	{"name":"กรอกเวลาจริง"}	2026-11-30 09:52:35.246029+07
3295	1	card.edited	34	{"fields":["priority"]}	2026-11-30 16:45:26.793466+07
3296	1	card.moved	34	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:45:28.66262+07
2579	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:24:53.443849+07
2580	1	card.edited	319	{"fields":["taskType"]}	2026-11-16 10:24:53.747378+07
2583	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 10:24:53.923002+07
2584	1	card.edited	283	{"fields":["taskType"]}	2026-11-16 10:24:53.984656+07
2587	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:25:24.914928+07
2588	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 10:25:24.959796+07
2589	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:26:23.723403+07
2590	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 10:26:23.762145+07
2591	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:28:07.830061+07
2592	1	card.edited	319	{"fields":["taskType"]}	2026-11-16 10:28:08.127959+07
2595	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-16 10:28:08.31372+07
2596	1	card.edited	283	{"fields":["taskType"]}	2026-11-16 10:28:08.419064+07
2599	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:29:00.054169+07
2600	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 10:48:34.209321+07
2601	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 11:21:45.026976+07
2602	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 11:22:33.155666+07
2603	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 11:22:33.654261+07
2604	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 11:23:25.912946+07
2605	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:29:28.008218+07
2606	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 13:29:28.357338+07
2607	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 13:29:28.699759+07
2608	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-16 13:29:29.047262+07
2609	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 13:29:47.741446+07
2610	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:29:58.17059+07
2613	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:30:21.878227+07
2614	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:45:19.244775+07
2617	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:47:19.835858+07
2618	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-16 13:47:20.149484+07
2619	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-16 13:47:20.465874+07
2626	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:54:01.840873+07
2627	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:54:14.150429+07
2628	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:54:27.299755+07
2631	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:54:32.593048+07
2632	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-16 13:54:50.840576+07
2633	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 16:21:22.015981+07
2634	24	card.edited	318	{"fields":["taskType"]}	2026-11-16 16:21:22.195884+07
2636	24	status.created	\N	{"name":"ยกเลิก","description":"งานที่ถูกตีกลับ (สัญญา MA หมดอายุ)"}	2026-11-16 16:21:22.4828+07
2637	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 16:22:54.173697+07
2638	24	comment.created	256	{"commentId":153}	2026-11-16 16:22:54.265484+07
2639	24	card.moved	256	{"from":"กำลังดำเนินการ","to":"ยกเลิก"}	2026-11-16 16:22:54.364315+07
2640	24	card.moved	256	{"from":"ยกเลิก","to":"กำลังดำเนินการ"}	2026-11-16 16:22:54.456404+07
2641	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 16:23:51.247593+07
2642	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-16 16:32:29.418357+07
2643	24	card.moved	256	{"from":"ยกเลิก","to":"รอรับเรื่อง"}	2026-11-16 16:32:29.498581+07
2644	24	card.moved	256	{"from":"รอรับเรื่อง","to":"ยกเลิก"}	2026-11-16 16:32:29.57035+07
2645	1	status.updated	62	{"name":"ยกเลิก","description":"งานที่ถูกตีกลับ (สัญญา MA หมดอายุ)","color":"red"}	2026-11-16 16:38:45.311965+07
2646	1	status.updated	2	{"name":"รอดำเนินการ","description":"งานที่พร้อมทำ","color":"pink"}	2026-11-16 16:38:58.47305+07
2647	1	status.updated	7	{"name":"Review","description":"กรอกเวลา","color":"blue"}	2026-11-16 16:39:07.069359+07
2648	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-17 08:22:03.791767+07
2649	24	card.edited	318	{"fields":["taskType"]}	2026-11-17 08:22:04.032132+07
2992	1	card.moved	358	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-20 09:22:30.523644+07
2651	1	contract.hoursPurchased	4	{"hours":10,"carriedHours":0}	2026-11-17 08:27:15.353887+07
2653	1	card.moved	235	{"from":"กำลังดำเนินการ","to":"Review"}	2026-11-17 08:28:24.187969+07
2654	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-17 08:58:54.598862+07
2655	24	status.created	\N	{"name":"ZZ-PIN-TEST-085854"}	2026-11-17 08:58:55.026476+07
2656	24	status.reordered	\N	{"items":[{"id":1,"sortOrder":1},{"id":62,"sortOrder":2},{"id":2,"sortOrder":3},{"id":3,"sortOrder":4},{"id":7,"sortOrder":5},{"id":4,"sortOrder":6},{"id":63,"sortOrder":7}]}	2026-11-17 08:58:55.587716+07
2657	24	status.deleted	63	\N	2026-11-17 08:58:55.781209+07
2658	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-17 08:59:47.828193+07
2659	24	status.created	\N	{"name":"ZZ-PIN-TEST-085948"}	2026-11-17 08:59:48.190761+07
2660	24	status.reordered	\N	{"items":[{"id":1,"sortOrder":1},{"id":62,"sortOrder":2},{"id":2,"sortOrder":3},{"id":3,"sortOrder":4},{"id":7,"sortOrder":5},{"id":4,"sortOrder":6},{"id":64,"sortOrder":7}]}	2026-11-17 08:59:48.785469+07
2661	24	status.deleted	64	\N	2026-11-17 08:59:48.952296+07
2662	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-17 09:00:37.09006+07
2663	24	status.created	\N	{"name":"ZZ-PIN-TEST-090039"}	2026-11-17 09:00:39.410363+07
2664	24	status.reordered	\N	{"items":[{"id":1,"sortOrder":1},{"id":62,"sortOrder":2},{"id":2,"sortOrder":3},{"id":3,"sortOrder":4},{"id":7,"sortOrder":5},{"id":4,"sortOrder":6},{"id":65,"sortOrder":7}]}	2026-11-17 09:00:41.109666+07
2665	24	status.deleted	65	\N	2026-11-17 09:00:42.652867+07
2666	1	status.reordered	\N	{"items":[{"id":1,"sortOrder":1},{"id":2,"sortOrder":2},{"id":3,"sortOrder":3},{"id":7,"sortOrder":4},{"id":4,"sortOrder":5},{"id":62,"sortOrder":6}]}	2026-11-17 09:02:39.770234+07
2667	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-17 09:03:26.267419+07
2668	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-17 09:03:55.65552+07
3053	1	card.moved	364	{"from":"รอรับเรื่อง","to":"รอดำเนินการ","toStatusId":2}	2026-11-23 09:14:05.556943+07
2670	1	card.moved	94	{"from":"รอรับเรื่อง","to":"ยกเลิก"}	2026-11-17 12:59:42.59464+07
2671	1	card.moved	94	{"from":"ยกเลิก","to":"เสร็จสิ้น"}	2026-11-17 13:03:30.57453+07
2672	1	card.unlocked	94	{"status":"เสร็จสิ้น"}	2026-11-17 13:03:33.246503+07
2673	1	card.moved	94	{"from":"เสร็จสิ้น","to":"ยกเลิก"}	2026-11-17 13:03:36.21111+07
2674	1	card.moved	94	{"from":"ยกเลิก","to":"รอรับเรื่อง"}	2026-11-17 14:50:17.966181+07
2675	1	card.moved	94	{"from":"รอรับเรื่อง","to":"ยกเลิก"}	2026-11-17 14:51:10.31341+07
2676	1	card.moved	94	{"from":"ยกเลิก","to":"รอรับเรื่อง"}	2026-11-17 14:51:13.58071+07
2677	1	card.moved	94	{"from":"รอรับเรื่อง","to":"ยกเลิก"}	2026-11-17 14:51:20.575992+07
2678	1	card.moved	94	{"from":"ยกเลิก","to":"รอรับเรื่อง"}	2026-11-18 08:16:52.309536+07
2679	1	card.deleted	94	{"title":"ด"}	2026-11-18 10:43:07.95776+07
2680	1	card.restored	94	{"title":"ด"}	2026-11-18 10:43:11.953822+07
2681	1	card.deleted	94	{"title":"ด"}	2026-11-18 10:43:42.684755+07
2682	1	card.deleted	319	{"title":"เข้าไม่ได้"}	2026-11-18 10:43:50.836386+07
2683	1	card.restored	319	{"title":"เข้าไม่ได้"}	2026-11-18 10:43:54.381064+07
2684	1	card.restored	94	{"title":"ด"}	2026-11-18 10:43:56.333218+07
2685	1	card.edited	94	{"fields":["taskType"]}	2026-11-18 11:23:43.004828+07
2686	1	card.moved	94	{"from":"รอรับเรื่อง","to":"รอดำเนินการ"}	2026-11-18 11:23:49.129603+07
2687	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 13:48:59.938908+07
2688	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-18 13:49:17.27253+07
2689	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-18 13:49:17.827794+07
2690	23	auth.login	\N	{"email":"b@gmail.com","redacted":["password"]}	2026-11-18 13:49:18.245132+07
2691	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-18 13:49:31.310175+07
2692	1	status.created	\N	{"name":"น","description":""}	2026-11-18 13:50:02.765114+07
2693	1	card.unlocked	283	{"status":"เสร็จสิ้น"}	2026-11-18 13:50:20.45998+07
2694	1	card.moved	283	{"from":"เสร็จสิ้น","to":"น"}	2026-11-18 13:50:23.257235+07
2695	1	card.moved	283	{"from":"น","to":"Review"}	2026-11-18 14:59:06.376569+07
2696	1	card.moved	283	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-18 14:59:42.398306+07
2697	1	card.moved	235	{"from":"Review","to":"เสร็จสิ้น"}	2026-11-18 14:59:45.769484+07
2698	1	card.unlocked	283	{"status":"เสร็จสิ้น"}	2026-11-18 14:59:47.456357+07
2699	1	status.deleted	66	\N	2026-11-18 14:59:58.16828+07
2700	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 15:44:40.715526+07
2701	1	rule.updated	236	{"ruleName":"บังคับเลือกประเภทงานก่อนลาก"}	2026-11-18 15:44:40.87223+07
2702	1	rule.updated	235	{"ruleName":"การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 15:44:40.925015+07
2703	1	rule.updated	234	{"ruleName":"การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 15:44:40.965201+07
2704	1	rule.updated	233	{"ruleName":"การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง"}	2026-11-18 15:44:40.986465+07
2705	1	rule.updated	232	{"ruleName":"การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด"}	2026-11-18 15:44:41.01016+07
2706	1	rule.updated	208	{"ruleName":"เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด"}	2026-11-18 15:44:41.043442+07
2707	1	rule.updated	207	{"ruleName":"เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด"}	2026-11-18 15:44:41.077735+07
2708	1	rule.updated	204	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข"}	2026-11-18 15:44:41.125125+07
2709	1	rule.updated	199	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ"}	2026-11-18 15:44:41.1693+07
2710	1	rule.updated	184	{"ruleName":"เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา"}	2026-11-18 15:44:41.204526+07
2711	1	rule.updated	183	{"ruleName":"เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง"}	2026-11-18 15:44:41.230668+07
2712	1	rule.updated	182	{"ruleName":"เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา"}	2026-11-18 15:44:41.258168+07
2713	1	rule.updated	168	{"ruleName":"เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด"}	2026-11-18 15:44:41.292156+07
2714	1	rule.updated	167	{"ruleName":"เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด"}	2026-11-18 15:44:41.323618+07
2715	1	rule.updated	166	{"ruleName":"เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น"}	2026-11-18 15:44:41.347659+07
2716	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 15:44:42.212212+07
2993	1	card.moved	358	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 09:22:33.254642+07
2995	1	card.moved	235	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-20 09:22:46.9759+07
3054	1	card.moved	364	{"from":"รอดำเนินการ","to":"กำลังดำเนินการ","toStatusId":3}	2026-11-23 09:14:47.535187+07
3100	1	contract.updated	4	{"companyId":5,"startedAt":"2026-11-20","expiresAt":"2026-11-23","maHours":10}	2026-11-23 13:40:17.797331+07
3174	1	card.unlocked	365	{"status":"เสร็จสิ้น"}	2026-11-24 15:16:36.422284+07
3175	1	card.unlocked	364	{"status":"เสร็จสิ้น"}	2026-11-24 15:16:39.266408+07
3176	1	card.unlocked	358	{"status":"เสร็จสิ้น"}	2026-11-24 15:16:43.357087+07
3213	1	label.deleted	2	\N	2026-11-25 14:37:02.323254+07
3255	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[23]},"contactUsersByApp":{"4:5":[13],"4:6":[23]}}	2026-11-30 15:17:09.126187+07
3297	1	card.edited	10	{"fields":["priority"]}	2026-11-30 16:46:00.914605+07
3300	1	card.edited	19	{"fields":["priority"]}	2026-11-30 16:46:11.068038+07
2994	1	card.moved	235	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-20 09:22:37.332313+07
3055	1	card.moved	364	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-23 09:14:49.47676+07
2741	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 15:44:43.972445+07
3101	1	card.moved	364	{"from":"เสร็จสิ้น","to":"Review","toStatusId":7}	2026-11-23 13:54:23.580409+07
3177	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[13,23]}}	2026-11-24 16:43:45.790025+07
3214	1	card.moved	361	{"from":"กำลังดำเนินการ","to":"Review","toStatusId":7}	2026-11-25 15:12:14.029786+07
3256	1	card.edited	367	{"fields":["labels"]}	2026-11-30 15:25:33.67072+07
3298	1	card.edited	25	{"fields":["priority"]}	2026-11-30 16:46:04.114167+07
3302	1	card.edited	17	{"fields":["priority"]}	2026-11-30 16:46:17.523828+07
3303	1	card.edited	18	{"fields":["priority"]}	2026-11-30 16:46:20.775021+07
3308	1	card.moved	13	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:46:57.409622+07
3309	1	card.edited	13	{"fields":["priority"]}	2026-11-30 16:46:57.449507+07
2996	1	card.unlocked	235	{"status":"เสร็จสิ้น"}	2026-11-20 09:31:29.812688+07
3056	1	card.moved	364	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-23 09:15:43.093025+07
3102	1	contract.updated	4	{"companyId":5,"startedAt":"2026-11-20","expiresAt":"2026-11-24","maHours":10}	2026-11-23 14:23:58.48135+07
3104	1	card.moved	364	{"from":"Review","to":"เสร็จสิ้น","toStatusId":4}	2026-11-23 14:24:23.57783+07
3178	1	help-center.contact	\N	{"contactUsersByCompany":{"5":[13,23]}}	2026-11-24 16:44:17.786476+07
3215	24	auth.login	\N	{"email":"admin@gmail.com","redacted":["password"]}	2026-11-25 15:51:06.529817+07
3257	1	comment.created	281	{"commentId":170}	2026-11-30 15:31:42.56875+07
3299	1	card.edited	23	{"fields":["priority"]}	2026-11-30 16:46:07.905629+07
3306	1	card.moved	32	{"from":"รอดำเนินการ","to":"รอรับเรื่อง","toStatusId":1}	2026-11-30 16:46:50.07933+07
2797	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 15:44:46.537972+07
2798	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-18 15:44:46.874988+07
2799	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 15:44:47.223747+07
2806	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 15:49:27.522197+07
2807	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 15:49:27.8821+07
2808	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 15:50:32.010724+07
2809	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 15:51:13.567649+07
2810	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 15:51:13.931357+07
2811	2	auth.login	\N	{"email":"a@gmail.com","redacted":["password"]}	2026-11-18 15:52:32.157677+07
2812	1	auth.login	\N	{"email":"arthitayakha@gmail.com","redacted":["password"]}	2026-11-18 15:52:32.511818+07
2813	13	auth.login	\N	{"email":"programmer@gmail.com","redacted":["password"]}	2026-11-18 15:52:32.840447+07
\.


--
-- Data for Name: app_companies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.app_companies (app_id, company_id, started_at, expires_at, expiry_status, expiry_notified, ma_hours, id, created_at, kind, ma_notified_at, carried_hours, cancelled_at) FROM stdin;
11	5	2026-09-01	2026-11-29	expired	expired	40	50	2026-11-19 16:40:05.221483	renew	2026-11-30 08:52:36.806	\N	\N
11	4	2026-11-11	2027-11-11	normal	none	80	33	2026-11-10 14:10:20.410456	renew	\N	\N	\N
11	4	2026-10-01	2026-11-10	expired	expired	40	27	2026-11-10 08:42:31.034118	renew	\N	\N	\N
4	6	2026-11-11	2027-06-17	normal	none	40	41	2026-11-11 11:46:53.26775	renew	2026-11-11 11:47:24.302	\N	\N
11	6	2026-11-20	2027-11-20	normal	none	80	48	2026-11-19 16:33:41.686821	renew	\N	40	\N
4	5	2026-08-01	2026-11-11	expired	expired	40	25	2026-11-10 08:38:21.390072	renew	\N	\N	\N
11	6	2026-10-01	2026-11-19	expired	expired	40	28	2026-11-10 08:49:46.596022	renew	\N	\N	\N
4	5	2026-11-12	2027-11-12	normal	none	80	46	2026-11-19 16:28:29.039167	renew	2026-11-19 16:37:06.383	40	\N
4	5	2026-11-12	2026-11-19	expired	expired	10	49	2026-11-19 16:37:32.091256	buy	\N	\N	\N
4	5	2026-11-20	2027-11-20	normal	none	10	51	2026-11-20 08:14:16.331614	renew	2026-11-20 10:13:19.588	\N	\N
4	5	2026-11-20	2027-11-20	normal	none	10	60	2026-11-26 08:23:32.770076	buy	\N	\N	\N
\.


--
-- Data for Name: apps; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.apps (id, name, is_visible, created_at, updated_at) FROM stdin;
4	POS	t	2026-10-26 13:37:44.917049+07	2026-10-26 13:37:44.917049+07
11	CRM	t	2026-11-09 08:11:08.747403+07	2026-11-09 09:00:39.487569+07
\.


--
-- Data for Name: attachments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.attachments (id, issue_id, uploaded_by, file_name, file_path, file_type, file_size, created_at) FROM stdin;
1	41	\N	Coop.02.pdf	IssueTrack\\\\backend\\\\uploads\\\\5849e41c-21a1-48c0-b845-d1f681e31897.pdf	application/pdf	673994	2026-10-01 09:51:59.978847+07
4	79	2	ac2fa4a1-1bed-4d8c-acfd-c1fc10638792.png	IssueTrack\\\\backend\\\\uploads\\\\65c8f63ff16a0013e68a599744b62a89.png	image/png	1322169	2026-10-13 23:48:43.651535+07
6	80	2	635217465747440277_CO-OP_003_67709134.pdf	IssueTrack\\\\backend\\\\uploads\\\\c5cfc549145745e4483c2a82a5b43005.pdf	application/pdf	397186	2026-10-13 23:58:09.659121+07
7	84	2	20230829_1693302460 (1).pdf	IssueTrack\\backend\\uploads\\8e2e060ab8f620c2d7a79e19d6b3a3bc.pdf	application/pdf	128905	2026-10-15 15:10:31.497816+07
9	87	2	à¸ªà¸à¸£à¸µà¸à¸à¹à¸­à¸ 2026-10-15 113541.png	IssueTrack\\backend\\uploads\\9a65605dff5680c3ed709891364dd8cd.png	image/png	38071	2026-10-16 09:34:38.382086+07
11	90	2	à¸à¸²à¸§à¸à¹à¹à¸«à¸¥à¸.jpg	IssueTrack\\backend\\uploads\\f2ee28753e21abecc064ae4a01be4f94.jpg	image/jpeg	41058	2026-10-20 00:51:06.491631+07
12	91	1	ac2fa4a1-1bed-4d8c-acfd-c1fc10638792.png	IssueTrack\\backend\\uploads\\170fc4eba046ede2595e3d6594390950.png	image/png	1322169	2026-10-20 08:02:39.180867+07
27	234	2	à¸ªà¸à¸£à¸µà¸à¸à¹à¸­à¸ 2026-10-15 113541.png	IssueTrack\\backend\\uploads\\e080dca6a46839392c035ed225852203.png	image/png	38071	2026-10-28 08:14:24.390666+07
28	234	2	66708120_COOP13.pdf	IssueTrack\\backend\\uploads\\acda225611b71d6e69a67da7f3ba1bf7.pdf	application/pdf	970436	2026-10-28 08:14:24.427071+07
29	235	2	à¸ªà¸à¸£à¸µà¸à¸à¹à¸­à¸ 2026-10-15 113541.png	IssueTrack\\backend\\uploads\\d04a8421ece19628bd13da7ccd6d6bb4.png	image/png	38071	2026-10-28 08:15:50.766751+07
30	235	2	66708120_COOP13.pdf	IssueTrack\\backend\\uploads\\9dc38008205371785786b86f07d75297.pdf	application/pdf	970436	2026-10-28 08:15:50.871285+07
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (id, name, is_visible, created_at, updated_at) FROM stdin;
4	อื่น ๆ	t	2026-09-29 11:42:04.25267	2026-09-29 11:42:04.25267
1	เข้าสู่ระบบไม่ได้	t	2026-09-29 11:36:40.20708	2026-10-06 08:17:15.631573
3	error	t	2026-09-29 11:36:40.20708	2026-10-06 08:17:23.767151
\.


--
-- Data for Name: comments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.comments (id, issue_id, user_id, comment, created_at) FROM stdin;
2	16	2	hi	2026-09-25 09:48:29.768774+07
3	16	2	hi	2026-09-25 09:48:37.757926+07
4	16	1	hi	2026-10-12 09:39:53.355433+07
5	90	2	hi	2026-10-20 00:51:35.490823+07
6	91	1	สวัสดีค่ะ	2026-10-20 09:36:46.350871+07
7	92	1	hii	2026-10-20 10:12:05.608181+07
9	81	1	hi	2026-10-21 13:03:24.222157+07
153	256	24	ตีกลับ: สัญญา MA หมดอายุ — ไม่สามารถรับงานประเภท MA/Requirement ได้	2026-11-16 16:22:54.256747+07
96	235	2	สวัสดีค่ะ	2026-10-28 08:18:35.349439+07
167	4	1	.	2026-11-19 16:20:23.521742+07
169	233	1	aaomReviewเสร็จสิ้น	2026-11-25 13:12:10.105135+07
170	281	1	.	2026-11-30 15:31:42.555097+07
\.


--
-- Data for Name: companies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.companies (id, name, is_visible, created_at, updated_at) FROM stdin;
4	บริษัท ร่มโพธิ์ จำกัด	t	2026-11-04 09:18:02.592781+07	2026-11-04 09:18:02.592781+07
5	บริษัท ครัวบ้านสวน จำกัด	t	2026-11-04 09:18:32.918524+07	2026-11-04 09:18:32.918524+07
6	บริษัท รสละมุน จำกัด	t	2026-11-04 09:18:52.422018+07	2026-11-04 09:18:52.422018+07
\.


--
-- Data for Name: help_center_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.help_center_settings (id, updated_at, contact_users_by_company, contact_users_by_app) FROM stdin;
1	2026-11-30 15:17:09.111035	{"5": [23]}	{"4:5": [13], "4:6": [23]}
\.


--
-- Data for Name: issue_labels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.issue_labels (issue_id, label_id) FROM stdin;
43	1
235	1
281	1
281	10
277	10
235	10
234	10
361	10
233	10
365	10
366	10
358	10
318	10
363	10
203	10
364	10
360	10
283	10
85	1
92	1
359	10
90	1
28	1
7	1
4	1
319	10
370	10
362	10
369	10
368	10
371	10
372	10
91	1
91	10
\.


--
-- Data for Name: issue_priorities; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.issue_priorities (id, name, description, sort_order, is_active, created_at, updated_at, color) FROM stdin;
1	Low	ความสำคัญต่ำ	4	t	2026-10-01 14:13:29.921038+07	2026-10-19 19:57:32.426727+07	green
2	Medium	ความสำคัญปานกลาง	3	t	2026-10-01 14:13:29.921038+07	2026-10-20 08:08:19.601145+07	yellow
3	High	ความสำคัญสูง	2	t	2026-10-01 14:13:29.921038+07	2026-10-19 19:57:17.009444+07	orange
4	Critical	ความสำคัญสูงมาก	1	t	2026-10-01 14:13:29.921038+07	2026-10-19 19:54:05.561144+07	red
\.


--
-- Data for Name: issue_statuses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.issue_statuses (id, name, description, is_active, created_at, updated_at, "position", color) FROM stdin;
1	รอรับเรื่อง	งานที่เข้ามาใหม่	t	2026-10-01 14:13:02.87416+07	2026-11-17 09:02:39.754725+07	1	#757575
3	กำลังดำเนินการ	งานที่กำลังทำ	t	2026-10-01 14:13:02.87416+07	2026-11-17 09:02:39.754725+07	3	#ed6c02
4	เสร็จสิ้น	งานที่ทำเสร็จแล้ว	t	2026-10-01 14:13:02.87416+07	2026-11-17 09:02:39.754725+07	5	#2e7d32
2	รอดำเนินการ	งานที่พร้อมทำ	t	2026-10-01 14:13:02.87416+07	2026-11-17 09:02:39.754725+07	2	#2196f3
7	กรอกเวลาจริง	กรอกเวลา	t	2026-10-08 08:14:51.835013+07	2026-11-30 09:52:34.811349+07	4	#9c27b0
\.


--
-- Data for Name: issues; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.issues (id, programmer_id, category_id, title, description, created_at, tracked_duration, actual_fix_duration, updated_at, customer_id, status_id, priority_id, label_id, custom_category, is_locked, deleted_at, deleted_by, issue_number, app_id, analysis_cause, resolution, is_analysis_open, is_resolution_open, time_entry_unlocked, time_entry_ever_granted, lock_exempted, received_at, status_changed_at, stale_notified_at, task_type, actual_fix_at) FROM stdin;
373	13	3	ทดสอบ		2026-11-30 15:49:26.319471+07	0	\N	2026-11-30 15:49:44.181181+07	2	1	2	\N	\N	f	\N	\N	301126-001	11	\N	\N	f	f	f	f	f	\N	2026-11-30 15:49:26.318+07	\N	bug	\N
319	13	1	เข้าไม่ได้		2026-11-16 09:40:16.151532+07	0	\N	2026-11-30 16:44:02.242027+07	2	1	1	10	\N	f	\N	\N	161126-002	11	\N	\N	f	f	f	f	f	\N	2026-11-16 09:40:16.15+07	2026-11-30 09:00:00.446+07	\N	\N
4	13	1	เข้าสู่ระบบไม่ได้	กด login เเล้วเข้าไม่ได้	2026-09-23 15:55:10.210198+07	0	\N	2026-11-30 16:47:25.957229+07	2	1	1	\N	\N	f	\N	\N	230926-009	\N	\N	\N	f	f	f	f	f	2026-11-19 15:18:17.043+07	2026-11-30 16:47:25.956+07	\N	bug	\N
138	13	1	a		2026-10-27 11:09:01.988909+07	277468	\N	2026-11-30 09:00:00.107352+07	\N	7	\N	\N	\N	f	\N	\N	271026-038	4	\N	\N	t	t	t	t	f	2026-11-03 15:28:24.148+07	2026-11-09 13:46:10.987+07	2026-11-30 09:00:00.1+07	\N	\N
82	\N	3	ทดสอบ	ทดสอบ	2026-10-14 10:50:50.848872+07	440293	\N	2026-11-10 08:39:42.560155+07	\N	4	1	\N	\N	f	\N	\N	141026-002	\N	\N	\N	t	t	f	t	t	2026-10-16 08:19:42.799005+07	2026-11-09 11:56:44.38+07	\N	\N	\N
361	\N	3	ทดสอบ		2026-11-20 08:45:49.364803+07	108486	36000	2026-11-30 09:36:57.983874+07	2	7	\N	10	\N	f	\N	\N	201126-003	4	\N	\N	t	t	t	t	f	2026-11-20 08:51:37.268+07	2026-11-25 15:12:14+07	\N	ma	2026-11-20 08:51:47.578+07
358	13	1	ก		2026-11-19 16:36:45.31823+07	1	288000	2026-11-30 09:36:58.049156+07	2	4	\N	10	\N	f	\N	\N	191126-001	4	\N	\N	t	t	f	t	f	\N	2026-11-25 11:20:32.392+07	\N	ma	2026-11-19 16:37:06.354+07
364	13	1	ทดสอบ		2026-11-23 09:12:01.446375+07	1	36000	2026-11-30 09:36:58.088607+07	2	4	\N	10	\N	f	\N	\N	231126-001	4	\N	\N	t	t	f	t	f	2026-11-23 09:14:05.524+07	2026-11-25 11:19:55.961+07	\N	requirement	2026-11-23 09:15:51.689+07
359	13	1	ทดสอบ		2026-11-20 08:29:15.867926+07	0	\N	2026-11-30 09:36:58.116136+07	2	1	\N	10	\N	f	\N	\N	201126-001	11	\N	\N	f	f	f	f	f	\N	2026-11-20 08:29:15.861+07	2026-11-30 09:00:00.418+07	bug	\N
370	\N	3	n		2026-11-23 16:48:24.708206+07	1	144000	2026-11-30 09:36:58.13287+07	2	4	\N	10	\N	f	\N	\N	231126-007	11	\N	\N	t	t	f	t	f	2026-11-30 08:52:23.912+07	2026-11-30 08:52:36.766+07	\N	ma	2026-11-30 08:52:33.192+07
369	\N	3	y		2026-11-23 16:48:19.981648+07	0	\N	2026-11-30 09:36:58.14858+07	2	1	\N	10	\N	f	\N	\N	231126-006	11	\N	\N	f	f	f	f	f	\N	2026-11-23 16:48:19.98+07	\N	\N	\N
371	\N	3	p		2026-11-23 16:48:41.330015+07	11	\N	2026-11-30 09:36:58.169039+07	2	4	\N	10	\N	f	\N	\N	231126-008	11	\N	\N	t	t	f	t	f	2026-11-30 08:51:22.889+07	2026-11-30 08:51:54.904+07	\N	ma	\N
372	13	1	o		2026-11-23 16:49:02.508221+07	0	\N	2026-11-30 09:36:58.192634+07	2	1	\N	10	\N	f	\N	\N	231126-009	11	\N	\N	f	f	f	f	f	\N	2026-11-23 16:49:02.507+07	\N	\N	\N
281	13	1	l	1	2026-11-10 08:27:55.828235+07	3	0	2026-11-30 15:31:47.859591+07	29	7	2	10	\N	f	\N	\N	101126-001	4	\N	\N	t	t	t	t	t	2026-11-10 08:28:07.86+07	2026-11-11 11:48:13.486+07	2026-11-30 09:00:00.148+07	ma	\N
283	13	1	dfrtgyuiop		2026-11-12 13:23:11.680392+07	0	\N	2026-11-30 15:34:37.905996+07	2	2	4	10	\N	f	\N	\N	121126-001	4	\N	\N	f	t	f	t	f	2026-11-12 13:23:18.011+07	2026-11-20 09:15:20.769+07	2026-11-30 09:00:01.121+07	ma	\N
109	\N	\N	debug R4	d	2026-10-27 10:02:56.126238+07	0	\N	2026-10-27 10:02:56.266927+07	\N	2	\N	\N	\N	f	2026-10-27 10:02:56.265+07	1	271026-010	\N	\N	\N	f	f	f	f	f	2026-10-27 10:02:56.126238+07	2026-10-27 10:02:56.266927+07	\N	\N	\N
108	\N	\N	debug upload	d	2026-10-27 10:02:56.014002+07	0	\N	2026-10-27 10:02:56.23095+07	\N	1	\N	\N	\N	f	2026-10-27 10:02:56.228+07	1	271026-009	\N	\N	\N	f	f	f	f	f	\N	2026-10-27 10:02:56.23095+07	\N	\N	\N
249	\N	\N	SMOKE jsonb card	smoke	2026-10-28 15:03:58.551356+07	0	\N	2026-10-28 15:03:58.696901+07	\N	2	\N	\N	\N	f	2026-10-28 15:03:58.69+07	1	281026-003	\N	\N	\N	f	f	f	f	f	2026-10-28 15:03:58.648936+07	2026-10-28 15:03:58.696901+07	\N	\N	\N
91	13	1	ทดสอบ		2026-10-20 08:02:39.041195+07	544	\N	2026-11-30 15:32:20.862937+07	\N	7	4	\N	\N	f	\N	\N	201026-002	\N	k	\N	t	f	t	t	f	2026-10-20 10:36:23.293759+07	2026-10-28 15:21:15.979903+07	2026-11-30 09:00:00.203+07	\N	\N
97	\N	\N	ด		2026-10-26 14:14:01.544266+07	0	\N	2026-10-26 14:16:14.034937+07	\N	1	\N	\N	ด	f	2026-10-26 14:16:14.029+07	1	261026-004	4	\N	\N	f	f	f	f	f	\N	2026-10-26 14:16:14.034937+07	\N	\N	\N
89	13	1	ทดสอบ		2026-10-19 11:18:19.495356+07	0	\N	2026-11-30 16:43:41.918885+07	\N	1	1	\N	\N	f	\N	\N	191026-002	\N	\N	\N	f	f	f	f	f	\N	2026-10-21 13:02:44.832467+07	2026-11-30 09:00:00.472+07	\N	\N
92	13	1	เข้าสู่ระบบไม่ได้	ทดสอบ	2026-10-20 10:08:32.785957+07	0	\N	2026-11-30 16:43:50.775057+07	2	1	1	\N	\N	f	\N	\N	201026-003	\N	\N	\N	f	f	f	f	f	2026-10-20 10:08:48.388549+07	2026-10-28 13:52:40.146912+07	2026-11-30 09:00:00.654+07	\N	\N
35	\N	1	ทดสอบ	Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since 1966, when designers at Letraset and James Mosley, the librarian at St Bride Printing Library in London, took a 1914 Cicero translation and scrambled it to make dummy text for Letraset's Body Type sheets. It has survived not only many decades, but also the leap into electronic typesetting, remaining essentially unchanged. It was popularised thanks to these sheets and more recently with desktop publishing software like Aldus PageMaker and Microsoft Word including versions of Lorem Ipsum.	2026-10-01 09:26:30.577792+07	174723	\N	2026-11-30 09:00:00.17784+07	1	7	\N	\N	\N	f	\N	\N	011026-007	\N	\N	\N	f	t	t	t	f	2026-10-16 01:15:53.564501+07	2026-10-30 14:26:10.810165+07	2026-11-30 09:00:00.174+07	\N	\N
7	\N	\N	dddd	ddd	2026-09-23 16:54:02.058413+07	0	\N	2026-11-30 09:00:00.682437+07	2	1	1	\N	\N	f	\N	\N	230926-011	\N	\N	\N	f	f	f	f	f	\N	2026-10-20 21:45:22.110624+07	2026-11-30 09:00:00.68+07	\N	\N
360	13	1	ทดสอบ		2026-11-20 08:34:00.415337+07	0	\N	2026-11-30 16:44:06.149465+07	2	1	1	10	\N	f	\N	\N	201126-002	4	\N	\N	f	f	f	f	f	\N	2026-11-20 08:34:00.413+07	2026-11-30 09:00:00.629+07	\N	\N
30	\N	3	เทส	เทส	2026-10-01 08:06:25.509758+07	0	\N	2026-11-30 09:00:01.141904+07	2	2	2	\N	\N	f	\N	\N	011026-002	\N	\N	\N	f	f	f	f	f	2026-10-16 15:28:37.177197+07	2026-10-28 13:53:54.399117+07	2026-11-30 09:00:01.14+07	\N	\N
96	\N	\N	ด		2026-10-26 14:14:01.392961+07	0	\N	2026-10-26 14:16:17.902604+07	\N	1	\N	\N	ด	f	2026-10-26 14:16:17.899+07	1	261026-003	4	\N	\N	f	f	f	f	f	\N	2026-10-26 14:16:17.902604+07	\N	\N	\N
95	\N	\N	ด		2026-10-26 14:14:00.554868+07	0	\N	2026-10-26 14:16:20.936618+07	\N	1	\N	\N	ด	f	2026-10-26 14:16:20.934+07	1	261026-002	4	\N	\N	f	f	f	f	f	\N	2026-10-26 14:16:20.936618+07	\N	\N	\N
83	13	\N	ทดสอบ	ทดสอบ	2026-10-14 11:00:18.147459+07	174841	\N	2026-11-30 09:00:00.241792+07	\N	7	1	\N	พะถุัึคตจ	f	\N	\N	141026-003	\N	\N	\N	f	t	t	t	f	2026-10-16 15:25:27.308981+07	2026-10-30 14:26:04.755749+07	2026-11-30 09:00:00.239+07	\N	\N
165	13	1	defghjk;		2026-10-27 11:20:58.637092+07	3	\N	2026-11-30 09:00:00.278232+07	\N	7	\N	\N	\N	f	\N	\N	271026-065	4	\N	\N	t	t	t	t	f	2026-10-30 13:05:57.104+07	2026-11-02 13:07:29.021903+07	2026-11-30 09:00:00.267+07	\N	\N
94	\N	\N	ด		2026-10-26 14:13:58.580284+07	0	\N	2026-11-30 09:00:01.157691+07	\N	2	\N	\N	ด	f	\N	\N	261026-001	4	\N	\N	f	f	f	f	f	2026-11-16 08:48:58.234+07	2026-11-18 11:23:49.121+07	2026-11-30 09:00:01.155+07	bug	\N
28	13	3	t	tt	2026-09-30 16:36:04.967987+07	0	\N	2026-11-30 09:00:01.1949+07	1	2	2	\N	\N	f	\N	\N	300926-009	\N	\N	\N	f	f	f	f	f	2026-10-19 11:00:42.125125+07	2026-10-21 08:30:49.727352+07	2026-11-30 09:00:01.192+07	\N	\N
139	13	1	f		2026-10-27 11:09:51.850079+07	11	\N	2026-11-30 09:00:01.232239+07	\N	2	\N	\N	\N	f	\N	\N	271026-039	4	\N	\N	t	f	f	f	f	2026-11-03 13:14:38.471+07	2026-11-03 15:27:00.824+07	2026-11-30 09:00:01.23+07	\N	\N
250	\N	\N	SMOKE shape check	x	2026-10-28 15:04:15.23623+07	0	\N	2026-10-28 15:04:15.371163+07	\N	2	\N	\N	\N	f	2026-10-28 15:04:15.367+07	1	281026-004	\N	\N	\N	f	f	f	f	f	2026-10-28 15:04:15.324641+07	2026-10-28 15:04:15.371163+07	\N	\N	\N
6	\N	3	error	error	2026-09-23 16:29:02.687568+07	0	\N	2026-11-30 16:44:30.725319+07	2	1	1	\N	\N	f	\N	\N	230926-010	\N	\N	\N	f	f	f	f	f	2026-10-16 08:52:50.51312+07	2026-11-30 16:44:30.723+07	\N	\N	\N
80	\N	1	ทดสอบ1234567899	123456	2026-10-13 23:58:09.596108+07	0	\N	2026-11-30 16:44:39.330304+07	\N	1	1	\N	\N	f	\N	\N	131026-002	\N	\N	\N	f	f	f	f	f	2026-10-28 13:53:25.657721+07	2026-11-30 16:44:39.327+07	\N	\N	\N
26	\N	1	เทส	เทส	2026-09-30 16:19:02.79652+07	0	\N	2026-11-30 16:45:21.743969+07	3	1	1	\N	\N	f	\N	\N	300926-007	\N	\N	\N	f	f	f	f	f	2026-10-19 11:36:37.059311+07	2026-11-30 16:45:21.741+07	\N	\N	\N
25	\N	1	เทส	เทส	2026-09-30 14:57:52.54407+07	0	\N	2026-11-30 16:46:04.10967+07	3	1	1	\N	\N	f	\N	\N	300926-006	\N	\N	\N	f	f	f	f	f	\N	2026-09-30 14:57:52.54407+07	2026-11-30 09:00:00.52+07	\N	\N
17	\N	1	พพ	พพพ	2026-09-25 16:52:57.21703+07	0	\N	2026-11-30 16:46:17.519903+07	2	1	1	\N	\N	f	\N	\N	250926-001	\N	\N	\N	f	f	f	f	f	\N	2026-09-25 16:52:57.21703+07	2026-11-30 09:00:00.495+07	\N	\N
24	\N	1	เทส	เทส	2026-09-30 14:57:52.521096+07	0	\N	2026-11-30 16:46:44.348829+07	3	1	1	\N	\N	f	\N	\N	300926-005	\N	\N	\N	f	f	f	f	f	2026-11-02 13:21:29.912+07	2026-11-30 16:46:44.292+07	\N	\N	\N
13	\N	1	ทดสอบ	ทดสอบ	2026-09-23 11:33:14.823711+07	0	\N	2026-11-30 16:46:57.447883+07	2	1	1	\N	\N	f	\N	\N	230926-008	\N	\N	\N	f	f	f	f	f	2026-10-16 08:05:18.06229+07	2026-11-30 16:46:57.392+07	\N	\N	\N
277	\N	4	อยากเเก้ ui ใหม่		2026-11-09 16:16:42.752797+07	7	144000	2026-11-30 09:36:57.944257+07	29	4	\N	10	เเก้ ui	f	\N	\N	091126-001	4	\N	\N	t	t	f	t	t	2026-11-09 16:17:12.031+07	2026-11-11 11:47:53.129+07	\N	ma	2026-11-11 11:47:50.814+07
234	\N	3	error		2026-10-28 08:14:24.223245+07	528	0	2026-11-30 09:36:57.97097+07	2	1	\N	10	\N	f	\N	\N	281026-001	4	\N	\N	t	t	f	t	f	2026-10-28 08:14:24.223245+07	2026-11-20 09:14:53.249+07	2026-11-30 09:00:00.565+07	\N	\N
365	13	1	า		2026-11-23 14:29:22.944761+07	0	\N	2026-11-30 09:36:58.015144+07	2	4	\N	10	\N	f	\N	\N	231126-002	4	\N	\N	f	t	f	t	f	2026-11-23 14:29:40.53+07	2026-11-25 11:20:25.748+07	\N	bug	\N
203	23	3	u		2026-10-27 14:06:46.179169+07	1302	\N	2026-11-30 09:36:58.079838+07	2	1	\N	10	\N	f	\N	\N	271026-098	4	\N	\N	t	t	f	t	f	2026-10-28 16:44:57.992951+07	2026-11-20 09:14:54.606+07	2026-11-30 09:00:00.594+07	\N	\N
362	13	1	.		2026-11-20 08:47:02.716191+07	0	\N	2026-11-30 09:36:58.141255+07	2	1	\N	10	\N	f	\N	\N	201126-004	11	\N	\N	f	f	f	f	f	\N	2026-11-20 08:47:02.715+07	2026-11-30 09:00:00.546+07	\N	\N
15	\N	3	ee	eee	2026-09-23 10:18:27.572423+07	0	\N	2026-11-30 09:00:00.718894+07	2	1	\N	\N	\N	f	\N	\N	230926-003	\N	\N	\N	f	f	f	f	f	\N	2026-09-23 10:18:27.572423+07	2026-11-30 09:00:00.717+07	\N	\N
27	\N	1	เทส	เทส	2026-09-30 16:21:33.700734+07	0	\N	2026-10-26 08:30:02.805593+07	\N	1	\N	\N	\N	f	2026-10-26 08:30:02.797+07	1	300926-008	\N	\N	\N	f	f	f	f	f	\N	2026-10-26 08:30:02.805593+07	\N	\N	\N
22	\N	1	เทส	เทส	2026-09-30 10:41:49.292688+07	0	\N	2026-11-30 16:46:14.433141+07	2	1	1	\N	\N	f	\N	\N	300926-003	\N	\N	\N	f	f	f	f	f	\N	2026-09-30 10:41:49.292688+07	2026-11-30 09:00:00.959+07	\N	\N
18	\N	1	เทส	เทส	2026-09-29 15:47:53.772944+07	0	\N	2026-11-30 16:46:20.772608+07	2	1	1	\N	\N	f	\N	\N	290926-001	\N	\N	\N	f	f	f	f	f	\N	2026-09-29 15:47:53.772944+07	2026-11-30 09:00:00.905+07	\N	\N
21	\N	3	เทส	เทส	2026-09-30 09:45:43.774597+07	0	\N	2026-11-30 09:00:00.738686+07	1	1	\N	\N	\N	f	\N	\N	300926-002	\N	\N	\N	f	f	f	f	f	\N	2026-09-30 16:25:14.883476+07	2026-11-30 09:00:00.736+07	\N	\N
8	\N	3	kkkk	kkk	2026-09-23 16:54:57.942676+07	0	\N	2026-11-30 09:00:00.756875+07	2	1	\N	\N	\N	f	\N	\N	230926-012	\N	\N	\N	f	f	f	f	f	\N	2026-10-19 11:19:27.337212+07	2026-11-30 09:00:00.755+07	\N	\N
43	\N	1	ทดสอบ	ทดสอบ	2026-10-01 10:00:39.356404+07	3342	\N	2026-11-30 16:49:07.535199+07	2	1	1	\N	\N	f	\N	\N	011026-015	\N	\N	\N	f	f	f	f	f	2026-10-28 13:53:16.341082+07	2026-11-30 16:49:07.472+07	\N	\N	\N
233	\N	3	a		2026-10-27 16:36:38.454938+07	4853	36000	2026-11-30 09:36:57.998307+07	2	4	\N	10	\N	f	\N	\N	271026-099	4	\N	\N	t	t	f	t	f	2026-10-27 16:36:38.454938+07	2026-11-25 13:12:09.964+07	\N	ma	2026-11-20 09:17:27.385+07
235	13	3	เว็บเเสดง404	เข้าไม่ได้	2026-10-28 08:15:50.691585+07	83255	39600	2026-11-25 11:20:24.304463+07	2	4	\N	1	\N	f	\N	\N	281026-002	4	\N	\N	t	t	f	t	f	2026-10-28 13:52:36.998339+07	2026-11-25 11:20:24.302+07	\N	ma	2026-11-20 10:13:17.305+07
367	\N	3	ไ		2026-11-23 16:46:37.645829+07	0	\N	2026-11-30 09:36:58.029294+07	2	1	\N	10	\N	f	\N	\N	231126-004	4	\N	\N	f	f	f	f	f	\N	2026-11-23 16:46:37.644+07	\N	\N	\N
14	\N	1	gggg	juiii	2026-09-23 10:14:56.194166+07	0	\N	2026-11-30 16:43:36.649181+07	2	1	1	\N	\N	f	\N	\N	230926-002	\N	\N	\N	f	f	f	f	f	\N	2026-09-23 10:14:56.194166+07	2026-11-30 09:00:00.87+07	\N	\N
12	\N	3	ฟฟ	ฟฟฟฟ	2026-09-23 11:25:38.24935+07	0	\N	2026-11-30 09:00:00.776223+07	2	1	1	\N	\N	f	\N	\N	230926-007	\N	\N	\N	f	f	f	f	f	2026-10-16 08:05:48.254891+07	2026-10-16 08:05:48.249035+07	2026-11-30 09:00:00.774+07	\N	\N
86	13	1	ทดสอบ	ทดสอบ	2026-10-16 08:03:05.876094+07	0	\N	2026-11-30 09:00:00.802416+07	2	1	1	\N	\N	f	\N	\N	161026-001	\N	\N	\N	f	f	f	f	f	2026-10-16 08:03:32.288789+07	2026-10-28 13:52:42.903124+07	2026-11-30 09:00:00.8+07	\N	\N
9	\N	3	าาา	้นนนนนนนนน	2026-09-23 09:03:59.667536+07	0	\N	2026-11-30 09:00:00.81782+07	2	1	\N	\N	\N	f	\N	\N	230926-001	\N	\N	\N	f	f	f	f	f	\N	2026-10-12 08:43:11.963103+07	2026-11-30 09:00:00.816+07	\N	\N
366	13	1	q		2026-11-23 16:46:24.145974+07	0	\N	2026-11-30 09:36:58.039882+07	2	1	\N	10	\N	f	\N	\N	231126-003	4	\N	\N	f	f	f	f	f	\N	2026-11-23 16:46:24.141+07	\N	\N	\N
41	\N	3	ทดสอบ	ทอดสอบ	2026-10-01 09:51:59.924753+07	0	\N	2026-11-30 09:00:00.835919+07	1	1	1	\N	\N	f	\N	\N	011026-013	\N	\N	\N	f	f	f	f	f	\N	2026-10-28 13:52:59.626574+07	2026-11-30 09:00:00.834+07	\N	\N
363	13	1	s		2026-11-20 16:35:17.649892+07	0	\N	2026-11-30 09:36:58.071807+07	2	2	\N	10	\N	f	\N	\N	201126-005	4	\N	\N	f	f	f	f	f	2026-11-23 14:29:05.64+07	2026-11-23 14:29:05.64+07	\N	bug	\N
88	13	1	123		2026-10-19 11:00:26.319374+07	0	\N	2026-11-30 16:43:46.075466+07	\N	1	1	\N	\N	f	\N	\N	191026-001	\N	\N	\N	f	f	f	f	f	\N	2026-10-21 13:02:46.119789+07	2026-11-30 09:00:00.854+07	\N	\N
38	\N	3	ทดสอบ	ทดสอบบบบบบบบ	2026-10-01 09:48:40.261981+07	0	\N	2026-11-30 16:44:40.543893+07	1	1	1	\N	\N	f	\N	\N	011026-010	\N	\N	\N	f	f	f	f	f	2026-10-28 13:53:22.194615+07	2026-11-30 16:44:40.541+07	\N	\N	\N
81	\N	1	123456	123\n456	2026-10-14 05:59:54.952654+07	0	\N	2026-11-30 09:00:01.347472+07	2	2	4	\N	\N	f	\N	\N	141026-001	\N	\N	\N	f	f	f	f	f	2026-10-28 13:52:46.668424+07	2026-10-28 13:52:46.660237+07	2026-11-30 09:00:01.345+07	\N	\N
78	\N	\N	1	1	2026-10-12 14:29:24.751975+07	0	\N	2026-11-30 16:44:55.625753+07	\N	1	1	\N	ทดสอบ	f	\N	\N	121026-001	\N	\N	\N	f	f	f	f	f	2026-10-28 13:53:07.179237+07	2026-11-30 16:44:55.623+07	\N	\N	\N
33	\N	1	ทดสอบ	ทดสอบ	2026-10-01 08:56:13.563563+07	174729	\N	2026-11-30 09:00:00.323434+07	1	7	\N	\N	\N	f	\N	\N	011026-005	\N	\N	\N	f	t	t	t	f	2026-10-16 01:15:57.608611+07	2026-10-30 14:26:13.55323+07	2026-11-30 09:00:00.318+07	\N	\N
84	\N	1	test	fghjkl	2026-10-15 15:10:31.393023+07	513675	\N	2026-11-30 09:00:00.354125+07	2	7	2	\N	\N	f	\N	\N	151026-001	\N	\N	\N	t	t	t	t	f	2026-10-21 13:06:04.70262+07	2026-11-09 11:56:47.619+07	2026-11-30 09:00:00.351+07	\N	\N
251	\N	\N	SMOKE engine fire	x	2026-10-28 15:05:11.332262+07	0	\N	2026-10-28 15:05:11.709574+07	\N	4	\N	\N	\N	t	2026-10-28 15:05:11.706+07	1	281026-005	\N	\N	\N	f	f	f	f	f	2026-10-28 15:05:11.40571+07	2026-10-28 15:05:11.709574+07	\N	\N	\N
20	\N	3	เทส	เทส	2026-09-30 09:40:07.1034+07	0	\N	2026-11-30 09:00:00.701082+07	3	1	3	\N	\N	f	\N	\N	300926-001	\N	\N	\N	f	f	f	f	f	\N	2026-09-30 14:51:37.343483+07	2026-11-30 09:00:00.699+07	\N	\N
40	13	3	ทดสอบ1234	ทดสอบ	2026-10-01 09:50:00.640083+07	0	\N	2026-11-30 16:44:58.965285+07	2	1	1	\N	\N	f	\N	\N	011026-012	\N	\N	\N	f	f	f	f	f	2026-10-28 13:52:56.278043+07	2026-11-30 16:44:58.962+07	\N	\N	\N
256	\N	\N	TEMP guard test (safe to delete)	auto-created by verify-move-guard.js	2026-10-28 15:44:59.269889+07	0	\N	2026-11-16 16:32:29.568761+07	\N	1	\N	\N	\N	f	2026-10-28 15:44:59.824+07	1	281026-007	\N	\N	\N	t	f	f	f	f	2026-10-28 15:44:59.539593+07	2026-11-16 16:32:29.567+07	\N	\N	\N
79	\N	\N	เทส	ฟหกดเ้่าสวมทืิอแกดะัีรนร่้ิอ้ีรี่้	2026-10-13 23:48:43.383912+07	0	\N	2026-11-30 09:00:01.405451+07	\N	2	2	\N	เทส	f	\N	\N	131026-001	\N	\N	\N	f	f	f	f	f	2026-10-28 13:52:50.278818+07	2026-10-28 13:52:50.276115+07	2026-11-30 09:00:01.403+07	\N	\N
252	\N	\N	SMOKE engine skip	x	2026-10-28 15:05:11.546852+07	0	\N	2026-10-28 15:05:11.740478+07	\N	2	\N	\N	\N	t	2026-10-28 15:05:11.737+07	1	281026-006	\N	\N	\N	f	f	f	f	f	2026-10-28 15:05:11.602544+07	2026-10-28 15:05:11.740478+07	\N	\N	\N
42	\N	3	ทดสอบ	ทอสอบ	2026-10-01 09:52:57.227717+07	0	\N	2026-11-30 16:45:00.319394+07	1	1	1	\N	\N	f	\N	\N	011026-014	\N	\N	\N	f	f	f	f	f	2026-10-28 13:52:53.188515+07	2026-11-30 16:45:00.316+07	\N	\N	\N
5	\N	1	fffff	fffff	2026-09-23 16:21:33.744487+07	0	\N	2026-11-30 09:00:00.928252+07	2	1	1	\N	\N	f	\N	\N	230926-001	\N	\N	\N	f	f	f	f	f	\N	2026-10-20 15:30:48.317487+07	2026-11-30 09:00:00.925+07	\N	\N
98	\N	\N	ทดสอบ		2026-10-26 14:17:20.894835+07	0	\N	2026-11-30 09:00:01.418609+07	\N	2	\N	\N	ทดสอบ	f	\N	\N	261026-005	4	\N	\N	f	f	f	f	f	2026-11-16 09:51:08.408+07	2026-11-16 10:14:37.544+07	2026-11-30 09:00:01.417+07	bug	\N
34	\N	3	ทดสอบ	ทอดสอบ	2026-10-01 09:13:42.783212+07	0	\N	2026-11-30 16:45:28.637323+07	1	1	1	\N	\N	f	\N	\N	011026-006	\N	\N	\N	f	f	f	f	f	2026-10-20 16:06:20.6706+07	2026-11-30 16:45:28.634+07	\N	\N	\N
10	\N	1	เข้าหน้า loginไม่ได้	login เข้าไม่ได้	2026-09-23 11:18:01.233706+07	0	\N	2026-11-30 16:46:00.91041+07	2	1	1	\N	\N	f	\N	\N	230926-005	\N	\N	\N	f	f	f	f	f	\N	2026-10-14 09:40:08.118167+07	2026-11-30 09:00:00.888+07	\N	\N
23	\N	1	เทส	เทส	2026-09-30 10:41:49.330411+07	0	\N	2026-11-30 16:46:07.901312+07	2	1	1	\N	\N	f	\N	\N	300926-004	\N	\N	\N	f	f	f	f	f	\N	2026-09-30 12:48:56.903696+07	2026-11-30 09:00:00.977+07	\N	\N
19	\N	1	กดเ้่า	สสสส	2026-09-29 16:09:26.15418+07	0	\N	2026-11-30 16:46:11.066212+07	2	1	1	\N	\N	f	\N	\N	290926-002	\N	\N	\N	f	f	f	f	f	\N	2026-09-29 16:09:26.15418+07	2026-11-30 09:00:00.941+07	\N	\N
318	13	1	ฟ		2026-11-16 09:12:38.945201+07	0	\N	2026-11-30 16:43:56.481797+07	2	1	1	10	\N	f	\N	\N	161126-001	4	\N	\N	f	f	f	f	f	\N	2026-11-16 09:12:38.943+07	2026-11-30 09:00:01.002+07	\N	\N
36	\N	3	ทดสอบ	ทดสอบ	2026-10-01 09:40:32.628189+07	0	\N	2026-11-30 16:44:38.207499+07	1	1	1	\N	\N	f	\N	\N	011026-008	\N	\N	\N	f	f	f	f	f	2026-10-28 13:53:28.791687+07	2026-11-30 16:44:38.205+07	\N	\N	\N
37	\N	3	ทดสอบ	ทดสอบ	2026-10-01 09:48:38.220684+07	0	\N	2026-11-30 16:44:57.159477+07	1	1	1	\N	\N	f	\N	\N	011026-009	\N	\N	\N	f	f	f	f	f	2026-10-28 13:53:03.70848+07	2026-11-30 16:44:57.157+07	\N	\N	\N
32	13	1	ทดสอบ	ทดสอบ123456789	2026-10-01 08:56:05.605161+07	0	\N	2026-11-30 16:46:50.127414+07	1	1	1	\N	\N	f	\N	\N	011026-004	\N	\N	\N	f	f	f	f	f	2026-10-16 08:04:21.223125+07	2026-11-30 16:46:50.068+07	\N	\N	\N
87	\N	1	login ไม่ได้.	เข้าไม่ได้	2026-10-16 09:34:38.336748+07	31	\N	2026-11-30 16:47:29.222112+07	2	1	1	\N	\N	f	\N	\N	161026-002	\N	\N	\N	t	f	f	f	f	2026-10-16 09:41:52.529582+07	2026-11-30 16:47:29.22+07	\N	\N	\N
85	\N	1	าา	า	2026-10-15 16:52:03.502568+07	17	\N	2026-11-30 16:47:32.227662+07	\N	1	1	\N	\N	f	\N	\N	151026-002	\N	\N	\N	t	f	f	f	f	2026-10-16 07:58:22.627897+07	2026-11-30 16:47:32.226+07	\N	\N	\N
90	13	1	จำรหัสไม่ได้		2026-10-20 00:51:06.41626+07	22	\N	2026-11-30 16:47:37.002812+07	2	1	1	\N	\N	f	\N	\N	201026-001	\N	\N	\N	t	f	f	f	f	2026-10-20 00:54:56.881402+07	2026-11-30 16:47:37+07	\N	\N	\N
16	\N	1	-ำพะั้ี	พดเะั้ี่รน	2026-09-23 10:23:53.756566+07	322	180	2026-11-30 16:48:51.918626+07	2	1	1	\N	\N	f	\N	\N	230926-004	\N	\N	\N	f	f	f	f	f	\N	2026-10-14 09:03:24.413469+07	2026-11-30 09:00:01.067+07	\N	2026-11-09 10:31:14.685272+07
29	\N	1	เทส	เทส	2026-10-01 08:03:39.974651+07	1987	\N	2026-11-30 16:49:01.623918+07	2	1	1	\N	\N	f	\N	\N	011026-001	\N	\N	\N	f	f	f	f	f	2026-10-16 20:38:34.702458+07	2026-11-30 16:49:01.546+07	\N	\N	\N
31	\N	1	ทดสอบ	ทดสอบ	2026-10-01 08:55:48.608537+07	0	\N	2026-11-30 16:49:13.260533+07	1	1	1	\N	\N	f	\N	\N	011026-003	\N	\N	\N	f	f	f	f	f	2026-10-16 08:04:22.882526+07	2026-11-30 16:49:13.21+07	\N	\N	\N
11	\N	3	กกก	กกก	2026-09-23 11:19:06.116804+07	0	\N	2026-11-30 09:00:01.025459+07	2	1	2	\N	\N	f	\N	\N	230926-006	\N	\N	\N	f	f	f	f	f	\N	2026-10-15 15:31:07.907042+07	2026-11-30 09:00:01.023+07	\N	\N
39	\N	3	ทดสอบ	ทดสอบ	2026-10-01 09:49:53.127583+07	0	\N	2026-11-30 09:00:01.047886+07	2	1	1	\N	\N	f	\N	\N	011026-011	\N	\N	\N	f	f	f	f	f	\N	2026-10-28 13:53:12.269688+07	2026-11-30 09:00:01.046+07	\N	\N
368	13	1	v		2026-11-23 16:47:10.400842+07	0	\N	2026-11-30 09:36:58.157601+07	2	1	\N	10	\N	f	\N	\N	231126-005	11	\N	\N	f	f	f	f	f	\N	2026-11-23 16:47:10.399+07	\N	\N	\N
99	\N	1	d		2026-10-26 14:28:23.604989+07	0	\N	2026-11-30 15:34:43.554017+07	\N	2	4	\N	\N	f	\N	\N	261026-006	4	\N	\N	f	f	f	f	f	2026-11-06 15:06:03.515+07	2026-11-06 15:06:03.516+07	2026-11-30 09:00:01.593+07	\N	\N
\.


--
-- Data for Name: labels; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.labels (id, name, color, is_active, created_at, updated_at) FROM stdin;
1	ทดสอบ	#e91e63	t	2026-10-08 13:24:56.669446	2026-10-08 13:24:56.669446
10	MA หมดอายุ	#f44336	t	2026-11-25 14:36:59.870831	2026-11-25 14:36:59.870831
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.migrations (id, "timestamp", name) FROM stdin;
1	1791183873877	AddStatusPriorityFK1791183873877
2	1791200000000	RemoveBoardsAndAddTimeTracking1791200000000
3	1791200000001	FixColumnPositions1791200000001
4	1791200000001	AddColumnIdToIssues1791200000001
5	1795000000000	AddIssueAnalysisFields1795000000000
6	1795000000001	AddIssueResolutionOpenFlag1795000000001
7	1796000000000	FixAttachmentFileTypePadding1796000000000
8	1797000000000	AddIssueDueDateAndTimeEntryFlags1797000000000
9	1798000000000	AddDueDateEntryFlagsAndTarget1798000000000
10	1799000000000	DropIssueDueDateColumns1799000000000
11	1800000000000	DropRuleRunsTable1800000000000
12	1801000000000	SeedMoveStepOnlyRule1801000000000
13	1802000000000	AddIssueLockExemptColumn1802000000000
14	1803000000000	AddIssueReceivedAt1803000000000
15	1804000000000	DropActorSnapshotAndReadState1804000000000
16	1805000000000	BackfillPositionPermissionsFromRoles1805000000000
17	1806000000000	AddStatusChangedAt1806000000000
18	1807000000000	AddCompaniesTable1807000000000
19	1808000000000	AddAppCompanyJoinAndExpiry1808000000000
20	1809000000000	AddAppStartedAtAndExpiryNotified1809000000000
21	1807000000000	AddStaleNotifiedAt1807000000000
22	1810000000000	MoveAppDatesToAppCompanies1810000000000
23	1811000000000	AddAppCompanyMaHours1811000000000
24	1812000000000	AddPasswordResetTokens1812000000000
25	1813000000000	AddSystemViewPermission1813000000000
26	1814000000000	AddSystemCrudPermissions1814000000000
27	1812000000000	AppCompaniesSurrogateKey1812000000000
28	1815000000000	MoveAvatarIntoColumn1815000000000
29	1816000000000	AddUsersCompanyId1816000000000
30	1817000000000	RevokeStatusPriorityLabelViewForStaffRoles1817000000000
31	1818000000000	AddIssueTaskType1818000000000
32	1819000000000	AddAppCompanyCreatedAt1819000000000
33	1820000000000	AddAppCompanyKind1820000000000
34	1821000000000	AddAppCompanyMaNotifiedAt1821000000000
35	1822000000000	AddIssueActualFixAt1822000000000
36	1823000000000	BackfillIssueActualFixAt1823000000000
37	1824000000000	AddAppCompanyCarriedHours1824000000000
38	1825000000000	FixBuyRowMaHoursToPurchasedOnly1825000000000
39	1826000000000	DropBoardColumnsAndIssueColumnId1826000000000
40	1827000000000	RenameFeatureTaskTypeToMa1827000000000
41	1828000000000	SeedRequireTaskTypeRule1828000000000
42	1829000000000	AddNotificationPriorityAndDailyReminder1829000000000
43	1830000000000	PinRejectStatusLast1830000000000
44	1831000000000	DropRejectStatus1831000000000
45	1832000000000	DropDailyReminder1832000000000
46	1833000000000	CleanActivityLogsAndDropBoardId1833000000000
47	1834000000000	DropCategoryPositionAndColor1834000000000
48	1835000000000	DropDeadStatusColumns1835000000000
49	1836000000000	DropIssuesAssignedAt1836000000000
50	1837000000000	DropAuthPermissions1837000000000
52	1838000000000	AddUserPhoneAndNotificationContractRefs1838000000000
53	1839000000000	BackfillNotificationContractRefs1839000000000
54	1840000000000	CreateSystemReports1840000000000
55	1841000000000	AddSystemReportProblemType1841000000000
56	1842000000000	CreateHelpCenterSettings1842000000000
57	1843000000000	ShareAttachmentsForSystemReports1843000000000
58	1840000000000	AddNotificationReadStatus1840000000000
59	1843000000000	AddHelpCenterContactUsers1843000000000
60	1844000000000	DropSystemReports1844000000000
61	1845000000000	AddHelpCenterCompanyContacts1845000000000
62	1846000000000	DropHelpCenterGlobalContacts1846000000000
63	1847000000000	AddNotificationRepeats1847000000000
64	1848000000000	AddAppCompanyCancelledAt1848000000000
65	1849000000000	AddHelpCenterContactUsersByApp1849000000000
66	1850000000000	KeyHelpCenterAppContactsByCompany1850000000000
67	1851000000000	DisableUnlockRules1851000000000
68	1852000000000	RefreshStaleRuleTitles1852000000000
69	1853000000000	ColorNamesToHex1853000000000
\.


--
-- Data for Name: notification_repeats; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notification_repeats (id, user_id, source_notification_id, type, title, context, link, issue_id, app_id, company_id, actor_id, priority, sent_count, next_notify_at, resolved_at, created_at) FROM stdin;
2	2	2018	app_expiring	CRM บริษัท ครัวบ้านสวน จำกัด	เหลือ 2 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	\N	11	5	\N	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 08:51:00.284769+07
3	1	2019	app_expiring	CRM บริษัท ครัวบ้านสวน จำกัด	เหลือ 2 วัน	/systems?app=11&company=5	\N	11	5	\N	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 08:51:00.434839+07
4	24	2020	app_expiring	CRM บริษัท ครัวบ้านสวน จำกัด	เหลือ 2 วัน	/systems?app=11&company=5	\N	11	5	\N	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 08:51:00.574906+07
5	2	2033	ma_depleted	CRM บริษัท ครัวบ้านสวน จำกัด	ใช้ไป 40 / 40 ชม. • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	\N	11	5	\N	high	0	2026-12-01 09:00:00+07	\N	2026-11-30 08:52:36.858803+07
6	1	2034	ma_depleted	CRM บริษัท ครัวบ้านสวน จำกัด	ใช้ไป 40 / 40 ชม.	/systems?app=11&company=5	\N	11	5	\N	high	0	2026-12-01 09:00:00+07	\N	2026-11-30 08:52:36.883237+07
7	24	2035	ma_depleted	CRM บริษัท ครัวบ้านสวน จำกัด	ใช้ไป 40 / 40 ชม.	/systems?app=11&company=5	\N	11	5	\N	high	0	2026-12-01 09:00:00+07	\N	2026-11-30 08:52:36.917287+07
8	2	2204	app_expired	CRM บริษัท ครัวบ้านสวน จำกัด	เลยกำหนด 1 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	\N	11	5	\N	high	0	2026-12-01 09:00:00+07	\N	2026-11-30 15:41:50.494339+07
9	1	2205	app_expired	CRM บริษัท ครัวบ้านสวน จำกัด	เลยกำหนด 1 วัน	/systems?app=11&company=5	\N	11	5	\N	high	0	2026-12-01 09:00:00+07	\N	2026-11-30 15:41:50.628352+07
10	24	2206	app_expired	CRM บริษัท ครัวบ้านสวน จำกัด	เลยกำหนด 1 วัน	/systems?app=11&company=5	\N	11	5	\N	high	0	2026-12-01 09:00:00+07	\N	2026-11-30 15:41:50.745647+07
11	2	2217	needs_assignment	error	error	/boards?issue=6	6	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:30.759308+07
12	24	2218	needs_assignment	error	error	/boards?issue=6	6	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:30.765558+07
13	24	2219	needs_assignment	ทดสอบ	error	/boards?issue=36	36	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:38.225449+07
14	24	2220	needs_assignment	ทดสอบ1234567899	เข้าสู่ระบบไม่ได้	/boards?issue=80	80	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:39.355516+07
15	24	2221	needs_assignment	ทดสอบ	error	/boards?issue=38	38	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:40.562275+07
16	24	2222	needs_assignment	1	\N	/boards?issue=78	78	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:55.649466+07
17	24	2223	needs_assignment	ทดสอบ	error	/boards?issue=37	37	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:44:57.182887+07
18	24	2226	needs_assignment	ทดสอบ	error	/boards?issue=42	42	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:45:00.336685+07
19	24	2228	needs_assignment	เทส	เข้าสู่ระบบไม่ได้	/boards?issue=26	26	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:45:21.786626+07
20	24	2229	needs_assignment	ทดสอบ	error	/boards?issue=34	34	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:45:28.668146+07
21	24	2231	needs_assignment	เทส	เข้าสู่ระบบไม่ได้	/boards?issue=24	24	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:46:44.31287+07
22	2	2234	needs_assignment	ทดสอบ	เข้าสู่ระบบไม่ได้	/boards?issue=13	13	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:46:57.404535+07
23	24	2235	needs_assignment	ทดสอบ	เข้าสู่ระบบไม่ได้	/boards?issue=13	13	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:46:57.414836+07
24	2	2238	needs_assignment	login ไม่ได้.	เข้าสู่ระบบไม่ได้	/boards?issue=87	87	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:47:29.247432+07
25	24	2239	needs_assignment	login ไม่ได้.	เข้าสู่ระบบไม่ได้	/boards?issue=87	87	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:47:29.256226+07
26	24	2240	needs_assignment	าา	เข้าสู่ระบบไม่ได้	/boards?issue=85	85	\N	\N	1	low	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:47:32.24189+07
27	2	2243	needs_assignment	เทส	เข้าสู่ระบบไม่ได้	/boards?issue=29	29	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:49:01.561481+07
28	24	2244	needs_assignment	เทส	เข้าสู่ระบบไม่ได้	/boards?issue=29	29	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:49:01.572931+07
29	2	2245	needs_assignment	ทดสอบ	เข้าสู่ระบบไม่ได้	/boards?issue=43	43	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:49:07.488782+07
30	24	2246	needs_assignment	ทดสอบ	เข้าสู่ระบบไม่ได้	/boards?issue=43	43	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:49:07.4975+07
31	24	2247	needs_assignment	ทดสอบ	เข้าสู่ระบบไม่ได้	/boards?issue=31	31	\N	\N	1	medium	0	2026-12-01 09:00:00+07	\N	2026-11-30 16:49:13.228809+07
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, user_id, issue_id, title, type, created_at, actor_id, context, link, priority, app_id, company_id, is_read, read_at) FROM stdin;
1388	24	94	ด	needs_assignment	2026-11-17 14:50:17.938763+07	1	\N	/boards?issue=94	medium	\N	\N	f	\N
1390	24	94	ด	needs_assignment	2026-11-18 08:16:52.282001+07	1	\N	/boards?issue=94	medium	\N	\N	f	\N
1644	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-20 08:07:47.778908+07	\N	เลยกำหนด 1 วัน	/systems	high	4	5	f	\N
1643	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-20 08:07:47.755408+07	\N	เลยกำหนด 1 วัน	/systems	high	4	5	f	\N
1942	1	14	gggg	stale	2026-11-26 09:00:00.968027+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=14	medium	\N	\N	f	\N
1647	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-20 08:07:47.818475+07	\N	เลยกำหนด 1 วัน	/systems	high	11	5	f	\N
1944	1	10	เข้าหน้า loginไม่ได้	stale	2026-11-26 09:00:00.997843+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=10	medium	\N	\N	f	\N
1645	24	\N	CRM บริษัท รสละมุน จำกัด	app_expired	2026-11-20 08:07:47.796374+07	\N	เลยกำหนด 1 วัน	/systems	high	11	6	f	\N
1751	2	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:31:42.392372+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
1753	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:31:42.417922+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
1838	2	361	ทดสอบ	in_progress	2026-11-24 09:04:10.899966+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1853	24	364	ทดสอบ	completed	2026-11-25 11:19:55.999089+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1885	1	83	ทดสอบ	stale	2026-11-26 09:00:00.182302+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
1887	24	165	defghjk;	stale	2026-11-26 09:00:00.213613+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
1889	24	35	ทดสอบ	stale	2026-11-26 09:00:00.24126+07	\N	Review · 7 วัน	/boards?issue=35	medium	\N	\N	f	\N
1891	13	91	ทดสอบ	stale	2026-11-26 09:00:00.264716+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
1893	1	91	ทดสอบ	stale	2026-11-26 09:00:00.289768+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
1895	1	33	ทดสอบ	stale	2026-11-26 09:00:00.312869+07	\N	Review · 7 วัน	/boards?issue=33	medium	\N	\N	f	\N
1897	1	84	test	stale	2026-11-26 09:00:00.339032+07	\N	Review · 7 วัน	/boards?issue=84	medium	\N	\N	f	\N
1899	24	319	เข้าไม่ได้	stale	2026-11-26 09:00:00.368355+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
1901	13	89	ทดสอบ	stale	2026-11-26 09:00:00.392075+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
1903	1	89	ทดสอบ	stale	2026-11-26 09:00:00.410565+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
1905	1	17	พพ	stale	2026-11-26 09:00:00.446604+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=17	medium	\N	\N	f	\N
1907	1	25	เทส	stale	2026-11-26 09:00:00.486166+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=25	medium	\N	\N	f	\N
1909	24	92	เข้าสู่ระบบไม่ได้	stale	2026-11-26 09:00:00.51214+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
1911	24	7	dddd	stale	2026-11-26 09:00:00.576842+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=7	low	\N	\N	f	\N
1915	24	18	เทส	stale	2026-11-26 09:00:00.628644+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=18	medium	\N	\N	f	\N
1917	24	19	กดเ้่า	stale	2026-11-26 09:00:00.648646+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=19	medium	\N	\N	f	\N
1919	24	22	เทส	stale	2026-11-26 09:00:00.673632+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=22	medium	\N	\N	f	\N
1921	24	23	เทส	stale	2026-11-26 09:00:00.693888+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=23	medium	\N	\N	f	\N
1923	24	20	เทส	stale	2026-11-26 09:00:00.72184+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=20	high	\N	\N	f	\N
1925	24	15	ee	stale	2026-11-26 09:00:00.745728+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=15	medium	\N	\N	f	\N
1928	1	21	เทส	stale	2026-11-26 09:00:00.780691+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=21	medium	\N	\N	f	\N
1930	1	8	kkkk	stale	2026-11-26 09:00:00.810593+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=8	medium	\N	\N	f	\N
1932	1	12	ฟฟ	stale	2026-11-26 09:00:00.844365+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=12	low	\N	\N	f	\N
1934	24	86	ทดสอบ	stale	2026-11-26 09:00:00.873844+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
1936	24	9	าาา	stale	2026-11-26 09:00:00.901311+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=9	medium	\N	\N	f	\N
1938	13	88	123	stale	2026-11-26 09:00:00.929+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
1940	1	88	123	stale	2026-11-26 09:00:00.945169+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
1946	1	5	fffff	stale	2026-11-26 09:00:01.027299+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=5	low	\N	\N	f	\N
1948	24	318	ฟ	stale	2026-11-26 09:00:01.045654+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
1958	1	28	t	stale	2026-11-26 09:00:01.164348+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
1960	1	26	เทส	stale	2026-11-26 09:00:01.19933+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=26	medium	\N	\N	f	\N
1962	24	139	f	stale	2026-11-26 09:00:01.223425+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
1964	24	13	ทดสอบ	stale	2026-11-26 09:00:01.273956+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=13	medium	\N	\N	f	\N
1966	24	80	ทดสอบ1234567899	stale	2026-11-26 09:00:01.296252+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=80	low	\N	\N	f	\N
1968	24	6	error	stale	2026-11-26 09:00:01.324708+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=6	medium	\N	\N	f	\N
1970	24	30	เทส	stale	2026-11-26 09:00:01.348299+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=30	medium	\N	\N	f	\N
1972	24	94	ด	stale	2026-11-26 09:00:01.397273+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=94	medium	\N	\N	f	\N
1974	24	24	เทส	stale	2026-11-26 09:00:01.439848+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=24	medium	\N	\N	f	\N
1976	24	42	ทดสอบ	stale	2026-11-26 09:00:01.495567+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=42	low	\N	\N	f	\N
1978	24	78	1	stale	2026-11-26 09:00:01.514207+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=78	medium	\N	\N	f	\N
1649	24	359	ทดสอบ	created	2026-11-20 08:29:15.947378+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=359	medium	\N	\N	f	\N
1650	1	359	ทดสอบ	created	2026-11-20 08:29:15.971908+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=359	medium	\N	\N	f	\N
1651	13	359	ทดสอบ	assigned	2026-11-20 08:29:16.071697+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=359	medium	\N	\N	f	\N
1839	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-24 09:08:34.777166+07	\N	MA 50 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1841	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-24 09:08:34.788969+07	\N	MA 50 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1854	13	235	เว็บเเสดง404	moved	2026-11-25 11:20:22.709655+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1856	13	235	เว็บเเสดง404	completed	2026-11-25 11:20:24.311389+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1858	24	235	เว็บเเสดง404	completed	2026-11-25 11:20:24.326185+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1955	1	16	-ำพะั้ี	stale	2026-11-26 09:00:01.120631+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=16	medium	\N	\N	f	\N
1957	24	28	t	stale	2026-11-26 09:00:01.157329+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
1961	13	139	f	stale	2026-11-26 09:00:01.21494+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
1963	1	139	f	stale	2026-11-26 09:00:01.235219+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
1965	1	13	ทดสอบ	stale	2026-11-26 09:00:01.2787+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=13	medium	\N	\N	f	\N
1967	1	80	ทดสอบ1234567899	stale	2026-11-26 09:00:01.303912+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=80	low	\N	\N	f	\N
1969	1	6	error	stale	2026-11-26 09:00:01.330726+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=6	medium	\N	\N	f	\N
1971	1	30	เทส	stale	2026-11-26 09:00:01.355443+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=30	medium	\N	\N	f	\N
1389	24	94	ด	needs_assignment	2026-11-17 14:51:13.57068+07	1	\N	/boards?issue=94	medium	\N	\N	f	\N
1973	1	94	ด	stale	2026-11-26 09:00:01.407865+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=94	medium	\N	\N	f	\N
2204	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-30 15:41:50.45226+07	\N	เลยกำหนด 1 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	high	11	5	f	\N
2206	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-30 15:41:50.624585+07	\N	เลยกำหนด 1 วัน	/systems?app=11&company=5	high	11	5	f	\N
1652	24	360	ทดสอบ	created	2026-11-20 08:34:00.431137+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=360	medium	\N	\N	f	\N
1653	1	360	ทดสอบ	created	2026-11-20 08:34:00.436669+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=360	medium	\N	\N	f	\N
1654	13	360	ทดสอบ	assigned	2026-11-20 08:34:00.462919+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=360	medium	\N	\N	f	\N
1375	24	138	a	stale	2026-11-17 09:00:00.083927+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
1377	24	234	error	stale	2026-11-17 09:00:00.10058+07	\N	Review · 7 วัน	/boards?issue=234	medium	\N	\N	f	\N
1756	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:32:28.071164+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
1379	24	84	test	stale	2026-11-17 09:00:00.126385+07	\N	Review · 7 วัน	/boards?issue=84	medium	\N	\N	f	\N
1840	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-24 09:08:34.782405+07	\N	MA 50 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1855	2	235	เว็บเเสดง404	moved	2026-11-25 11:20:22.721867+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1857	2	235	เว็บเเสดง404	completed	2026-11-25 11:20:24.316397+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1862	13	358	ก	moved	2026-11-25 11:20:30.764645+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1980	24	43	ทดสอบ	stale	2026-11-26 09:00:01.540048+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=43	medium	\N	\N	f	\N
1982	24	38	ทดสอบ	stale	2026-11-26 09:00:01.560273+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=38	low	\N	\N	f	\N
2006	24	29	เทส	stale	2026-11-26 09:00:01.801199+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=29	medium	\N	\N	f	\N
2008	13	32	ทดสอบ	stale	2026-11-26 09:00:01.826073+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
2010	1	32	ทดสอบ	stale	2026-11-26 09:00:01.844389+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
2012	1	31	ทดสอบ	stale	2026-11-26 09:00:01.868609+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=31	medium	\N	\N	f	\N
2014	1	99	d	stale	2026-11-26 09:00:01.890979+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=99	medium	\N	\N	f	\N
2205	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-30 15:41:50.613275+07	\N	เลยกำหนด 1 วัน	/systems?app=11&company=5	high	11	5	f	\N
1655	24	361	ทดสอบ	created	2026-11-20 08:45:49.378972+07	2	error	/boards?issue=361	medium	\N	\N	f	\N
1656	1	361	ทดสอบ	created	2026-11-20 08:45:49.383677+07	2	error	/boards?issue=361	medium	\N	\N	f	\N
1755	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:32:28.063746+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
1842	1	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-24 09:29:48.571003+07	\N	เหลือ 4 วัน	/systems?app=4&company=4	medium	4	4	f	\N
1844	29	\N	CRM บริษัท รสละมุน จำกัด	app_expiring	2026-11-24 09:30:16.903267+07	\N	เหลือ 3 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=6	medium	11	6	f	\N
1846	24	\N	CRM บริษัท รสละมุน จำกัด	app_expiring	2026-11-24 09:30:16.924837+07	\N	เหลือ 3 วัน	/systems?app=11&company=6	medium	11	6	f	\N
1859	13	365	า	completed	2026-11-25 11:20:25.757236+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1861	24	365	า	completed	2026-11-25 11:20:25.773004+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1984	24	81	123456	stale	2026-11-26 09:00:01.58717+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=81	high	\N	\N	f	\N
1988	1	40	ทดสอบ1234	stale	2026-11-26 09:00:01.616123+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	f	\N
1990	1	34	ทดสอบ	stale	2026-11-26 09:00:01.632751+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=34	high	\N	\N	f	\N
1992	1	79	เทส	stale	2026-11-26 09:00:01.657363+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=79	medium	\N	\N	f	\N
1994	1	98	ทดสอบ	stale	2026-11-26 09:00:01.67461+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=98	medium	\N	\N	f	\N
1996	24	90	จำรหัสไม่ได้	stale	2026-11-26 09:00:01.691752+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	f	\N
1998	24	87	login ไม่ได้.	stale	2026-11-26 09:00:01.713267+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=87	low	\N	\N	f	\N
2000	24	85	าา	stale	2026-11-26 09:00:01.738457+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=85	low	\N	\N	f	\N
2002	24	37	ทดสอบ	stale	2026-11-26 09:00:01.756743+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=37	low	\N	\N	f	\N
2004	24	36	ทดสอบ	stale	2026-11-26 09:00:01.777326+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=36	medium	\N	\N	f	\N
1986	13	40	ทดสอบ1234	stale	2026-11-26 09:00:01.607265+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	t	2026-11-26 09:00:02.687+07
2207	24	373	ทดสอบ	created	2026-11-30 15:49:26.343217+07	2	error	/boards?issue=373	medium	\N	\N	f	\N
2210	2	373	ทดสอบ	assigned	2026-11-30 15:49:44.190895+07	1	error	/boards?issue=373	medium	\N	\N	f	\N
1657	24	362	.	created	2026-11-20 08:47:02.729205+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=362	medium	\N	\N	f	\N
1387	24	94	ด	completed	2026-11-17 13:03:30.56305+07	1	\N	/boards?issue=94	medium	\N	\N	f	\N
1658	1	362	.	created	2026-11-20 08:47:02.733028+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=362	medium	\N	\N	f	\N
1659	13	362	.	assigned	2026-11-20 08:47:02.756977+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=362	medium	\N	\N	f	\N
1759	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-23 13:37:45.268558+07	\N	เหลือ 0 วัน	/systems?app=11&company=5	medium	11	5	f	\N
1843	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-24 09:29:48.584432+07	\N	เหลือ 4 วัน	/systems?app=4&company=4	medium	4	4	f	\N
1845	1	\N	CRM บริษัท รสละมุน จำกัด	app_expiring	2026-11-24 09:30:16.91006+07	\N	เหลือ 3 วัน	/systems?app=11&company=6	medium	11	6	f	\N
1860	2	365	า	completed	2026-11-25 11:20:25.763963+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1863	2	358	ก	moved	2026-11-25 11:20:30.767585+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1865	2	358	ก	completed	2026-11-25 11:20:32.401404+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
2015	13	281	l	edited	2026-11-26 13:00:01.052472+07	24	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
2017	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → เพิ่มคอมเมนต์อัตโนมัติ	rule_deleted	2026-11-30 08:41:47.572003+07	1	\N	/automation/301	low	\N	\N	f	\N
2208	1	373	ทดสอบ	created	2026-11-30 15:49:26.352123+07	2	error	/boards?issue=373	medium	\N	\N	f	\N
227	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:22.727642+07	1	\N	/automation/167	low	\N	\N	f	\N
1660	2	361	ทดสอบ	status_pending	2026-11-20 08:51:37.274521+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1661	2	361	ทดสอบ	in_progress	2026-11-20 08:51:39.033274+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1666	2	361	ทดสอบ	completed	2026-11-20 08:51:49.708534+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1667	24	361	ทดสอบ	completed	2026-11-20 08:51:49.713787+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1867	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → เพิ่มคอมเมนต์อัตโนมัติ	rule_created	2026-11-25 13:11:06.932366+07	1	\N	/automation/301	low	\N	\N	f	\N
2016	13	281	l	edited	2026-11-26 13:00:28.859143+07	24	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
2018	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-30 08:51:00.216378+07	\N	เหลือ 2 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	medium	11	5	f	\N
2020	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-30 08:51:00.43178+07	\N	เหลือ 2 วัน	/systems?app=11&company=5	medium	11	5	f	\N
2209	13	373	ทดสอบ	assigned	2026-11-30 15:49:44.185372+07	1	error	/boards?issue=373	medium	\N	\N	f	\N
381	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-04 09:07:25.808779+07	1	\N	/automation/220	low	\N	\N	f	\N
382	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-04 09:07:25.831744+07	1	\N	/automation/221	low	\N	\N	f	\N
383	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-04 09:07:25.887045+07	1	\N	/automation/222	low	\N	\N	f	\N
384	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-04 09:07:25.918727+07	1	\N	/automation/223	low	\N	\N	f	\N
385	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-04 09:07:25.948305+07	1	\N	/automation/224	low	\N	\N	f	\N
386	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-04 09:07:25.985789+07	1	\N	/automation/225	low	\N	\N	f	\N
387	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-04 09:07:26.114932+07	1	\N	/automation/208	low	\N	\N	f	\N
425	24	\N	POS	app_expiring	2026-11-04 11:55:00.649677+07	\N	เหลือ 16 วัน · บริษัท รสละมุน จำกัด	/master-data?tab=system	medium	\N	\N	f	\N
427	24	\N	POS	app_expiring	2026-11-04 11:56:24.051854+07	\N	เหลือ 2 วัน · บริษัท ร่มโพธิ์ จำกัด	/master-data?tab=system	medium	\N	\N	f	\N
429	24	\N	POS	app_expired	2026-11-04 13:33:19.581766+07	\N	บริษัท ร่มโพธิ์ จำกัด	/master-data?tab=system	high	\N	\N	f	\N
431	24	\N	POS	app_expiring	2026-11-04 13:34:30.308088+07	\N	เหลือ 0 วัน · บริษัท ร่มโพธิ์ จำกัด	/master-data?tab=system	medium	\N	\N	f	\N
433	24	\N	POS	app_expired	2026-11-04 13:34:53.777384+07	\N	บริษัท ร่มโพธิ์ จำกัด	/master-data?tab=system	high	\N	\N	f	\N
1662	2	361	ทดสอบ	moved	2026-11-20 08:51:42.391128+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1406	24	283	dfrtgyuiop	completed	2026-11-18 14:59:42.376978+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
1409	24	235	เว็บเเสดง404	completed	2026-11-18 14:59:45.761594+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1763	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-23 13:39:11.784035+07	\N	MA 50 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1765	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-23 13:39:11.802911+07	\N	เหลือ 0 วัน	/systems?app=11&company=5	medium	11	5	f	\N
1767	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-23 13:39:37.812512+07	\N	MA 10 ชม.	/systems?app=11&company=5	low	11	5	t	2026-11-23 16:32:31.885+07
1868	2	233	a	completed	2026-11-25 13:12:09.980944+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
2019	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-30 08:51:00.419649+07	\N	เหลือ 2 วัน	/systems?app=11&company=5	medium	11	5	f	\N
2022	2	371	p	in_progress	2026-11-30 08:51:24.210687+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
2025	2	371	p	moved	2026-11-30 08:51:40.687702+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
2211	13	89	ทดสอบ	edited	2026-11-30 16:43:41.922316+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=89	medium	\N	\N	f	\N
2216	13	360	ทดสอบ	edited	2026-11-30 16:44:06.153275+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=360	medium	\N	\N	f	\N
2218	24	6	error	needs_assignment	2026-11-30 16:44:30.750554+07	1	error	/boards?issue=6	low	\N	\N	f	\N
1410	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 15:44:40.881892+07	1	\N	/automation/236	low	\N	\N	f	\N
1411	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:40.931109+07	1	\N	/automation/235	low	\N	\N	f	\N
1412	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:40.96971+07	1	\N	/automation/234	low	\N	\N	f	\N
1413	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:40.990929+07	1	\N	/automation/233	low	\N	\N	f	\N
1414	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 15:44:41.0149+07	1	\N	/automation/232	low	\N	\N	f	\N
1415	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 15:44:41.047445+07	1	\N	/automation/208	low	\N	\N	f	\N
1416	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 15:44:41.084175+07	1	\N	/automation/207	low	\N	\N	f	\N
1417	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 15:44:41.132671+07	1	\N	/automation/204	low	\N	\N	f	\N
1418	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 15:44:41.174451+07	1	\N	/automation/199	low	\N	\N	f	\N
1419	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 15:44:41.209858+07	1	\N	/automation/184	low	\N	\N	f	\N
1420	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 15:44:41.235377+07	1	\N	/automation/183	low	\N	\N	f	\N
1421	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 15:44:41.263588+07	1	\N	/automation/182	low	\N	\N	f	\N
1422	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:41.299113+07	1	\N	/automation/168	low	\N	\N	f	\N
1423	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:41.328132+07	1	\N	/automation/167	low	\N	\N	f	\N
1424	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 15:44:41.35276+07	1	\N	/automation/166	low	\N	\N	f	\N
1665	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-20 08:51:47.692515+07	\N	ใช้ไป 10 / 10 ชม.	/systems	high	4	5	f	\N
492	24	\N	POS บริษัท รสละมุน จำกัด	app_expired	2026-11-09 16:25:16.088133+07	\N	เลยกำหนด 1 วัน	/systems	high	4	6	f	\N
1762	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-23 13:39:11.773253+07	\N	MA 50 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1766	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-23 13:39:37.805518+07	\N	MA 10 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1768	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_renewed	2026-11-23 13:39:37.822757+07	\N	MA 10 ชม.	/systems?app=11&company=5	low	11	5	f	\N
1869	24	233	a	completed	2026-11-25 13:12:09.992848+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
2021	2	371	p	status_pending	2026-11-30 08:51:22.896005+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
2212	13	88	123	edited	2026-11-30 16:43:46.079182+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=88	medium	\N	\N	f	\N
1425	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-18 15:44:42.30449+07	1	\N	/automation/285	low	\N	\N	f	\N
1426	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-18 15:44:42.372055+07	1	\N	/automation/285	low	\N	\N	f	\N
1427	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-18 15:44:42.409177+07	1	\N	/automation/285	low	\N	\N	f	\N
1428	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-18 15:44:42.433231+07	1	\N	/automation/285	low	\N	\N	f	\N
1668	13	281	l	stale	2026-11-20 09:00:00.035502+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
1430	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-18 15:44:42.553638+07	1	\N	/automation/286	low	\N	\N	f	\N
1431	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-18 15:44:42.658172+07	1	\N	/automation/286	low	\N	\N	f	\N
1432	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-18 15:44:42.681854+07	1	\N	/automation/285	low	\N	\N	f	\N
1433	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 15:44:42.748316+07	1	\N	/automation/236	low	\N	\N	f	\N
1434	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:42.769133+07	1	\N	/automation/235	low	\N	\N	f	\N
1435	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:42.796502+07	1	\N	/automation/234	low	\N	\N	f	\N
1436	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:42.826881+07	1	\N	/automation/233	low	\N	\N	f	\N
1437	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 15:44:42.847044+07	1	\N	/automation/232	low	\N	\N	f	\N
1438	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 15:44:42.873997+07	1	\N	/automation/208	low	\N	\N	f	\N
1439	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 15:44:42.903214+07	1	\N	/automation/207	low	\N	\N	f	\N
1440	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 15:44:42.933805+07	1	\N	/automation/204	low	\N	\N	f	\N
1441	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 15:44:42.966947+07	1	\N	/automation/199	low	\N	\N	f	\N
1442	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 15:44:42.989982+07	1	\N	/automation/184	low	\N	\N	f	\N
1443	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 15:44:43.011583+07	1	\N	/automation/183	low	\N	\N	f	\N
1444	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 15:44:43.046811+07	1	\N	/automation/182	low	\N	\N	f	\N
1445	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:43.076534+07	1	\N	/automation/168	low	\N	\N	f	\N
1446	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:43.113155+07	1	\N	/automation/167	low	\N	\N	f	\N
1447	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 15:44:43.142228+07	1	\N	/automation/166	low	\N	\N	f	\N
1448	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 15:44:44.035446+07	1	\N	/automation/236	low	\N	\N	f	\N
1449	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:44.057334+07	1	\N	/automation/235	low	\N	\N	f	\N
1450	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:44.077325+07	1	\N	/automation/234	low	\N	\N	f	\N
1451	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:44.094131+07	1	\N	/automation/233	low	\N	\N	f	\N
1452	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 15:44:44.124806+07	1	\N	/automation/232	low	\N	\N	f	\N
1453	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 15:44:44.157876+07	1	\N	/automation/208	low	\N	\N	f	\N
1454	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 15:44:44.188996+07	1	\N	/automation/207	low	\N	\N	f	\N
1455	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 15:44:44.214607+07	1	\N	/automation/204	low	\N	\N	f	\N
1456	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 15:44:44.24627+07	1	\N	/automation/199	low	\N	\N	f	\N
1457	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 15:44:44.280391+07	1	\N	/automation/184	low	\N	\N	f	\N
1458	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 15:44:44.316009+07	1	\N	/automation/183	low	\N	\N	f	\N
1459	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 15:44:44.346218+07	1	\N	/automation/182	low	\N	\N	f	\N
607	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-16 08:54:03.595781+07	1	\N	/automation/237	low	\N	\N	f	\N
640	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:54:05.40159+07	1	\N	/automation/183	low	\N	\N	f	\N
641	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:54:05.44774+07	1	\N	/automation/182	low	\N	\N	f	\N
642	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:05.49865+07	1	\N	/automation/168	low	\N	\N	f	\N
643	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:05.531354+07	1	\N	/automation/167	low	\N	\N	f	\N
644	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:54:05.561307+07	1	\N	/automation/166	low	\N	\N	f	\N
1460	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:44.368982+07	1	\N	/automation/168	low	\N	\N	f	\N
1461	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:44.40573+07	1	\N	/automation/167	low	\N	\N	f	\N
1462	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 15:44:44.434146+07	1	\N	/automation/166	low	\N	\N	f	\N
1669	24	281	l	stale	2026-11-20 09:00:00.041964+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
1870	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-25 13:28:49.236685+07	1	\N	/automation/235	low	\N	\N	f	\N
1871	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-25 13:28:51.573074+07	1	\N	/automation/234	low	\N	\N	f	\N
2023	2	371	p	moved	2026-11-30 08:51:31.917454+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
2213	13	92	เข้าสู่ระบบไม่ได้	edited	2026-11-30 16:43:50.779375+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=92	medium	\N	\N	f	\N
2215	13	319	เข้าไม่ได้	edited	2026-11-30 16:44:02.247735+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=319	medium	\N	\N	f	\N
1463	24	\N	E2E R1: comment -> priority	rule_created	2026-11-18 15:44:44.590282+07	1	\N	/automation/287	low	\N	\N	f	\N
1671	13	359	ทดสอบ	edited	2026-11-20 09:13:22.729177+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=359	medium	\N	\N	f	\N
1769	2	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:40:06.942705+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
1466	24	\N	E2E R2: created -> add label	rule_created	2026-11-18 15:44:44.713778+07	1	\N	/automation/288	low	\N	\N	f	\N
1771	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:40:07.258219+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
1468	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-18 15:44:44.805434+07	1	\N	/automation/289	low	\N	\N	f	\N
1470	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-18 15:44:44.896253+07	1	\N	/automation/290	low	\N	\N	f	\N
1774	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-23 13:40:17.785283+07	\N	เหลือ 0 วัน	/systems?app=4&company=5	medium	4	5	f	\N
1872	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-25 13:28:54.366044+07	1	\N	/automation/233	low	\N	\N	f	\N
1473	24	\N	E2E R5: created -> lock	rule_created	2026-11-18 15:44:45.055686+07	1	\N	/automation/291	low	\N	\N	f	\N
2024	2	371	p	in_progress	2026-11-30 08:51:36.668906+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
1475	24	\N	E2E R6: attachment -> category	rule_created	2026-11-18 15:44:45.166485+07	1	\N	/automation/292	low	\N	\N	f	\N
2214	13	318	ฟ	edited	2026-11-30 16:43:56.487278+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=318	medium	\N	\N	f	\N
1477	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-18 15:44:45.34185+07	1	\N	/automation/287	low	\N	\N	f	\N
1478	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-18 15:44:45.364086+07	1	\N	/automation/288	low	\N	\N	f	\N
1479	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-18 15:44:45.394207+07	1	\N	/automation/289	low	\N	\N	f	\N
1480	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-18 15:44:45.424534+07	1	\N	/automation/290	low	\N	\N	f	\N
1481	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-18 15:44:45.452899+07	1	\N	/automation/291	low	\N	\N	f	\N
1482	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-18 15:44:45.471693+07	1	\N	/automation/292	low	\N	\N	f	\N
1483	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 15:44:45.558248+07	1	\N	/automation/236	low	\N	\N	f	\N
1484	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:45.593815+07	1	\N	/automation/235	low	\N	\N	f	\N
1485	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:45.626712+07	1	\N	/automation/234	low	\N	\N	f	\N
1486	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 15:44:45.655626+07	1	\N	/automation/233	low	\N	\N	f	\N
1487	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 15:44:45.688891+07	1	\N	/automation/232	low	\N	\N	f	\N
1488	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 15:44:45.71809+07	1	\N	/automation/208	low	\N	\N	f	\N
1489	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 15:44:45.753677+07	1	\N	/automation/207	low	\N	\N	f	\N
1490	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 15:44:45.777648+07	1	\N	/automation/204	low	\N	\N	f	\N
1491	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 15:44:45.839451+07	1	\N	/automation/199	low	\N	\N	f	\N
1492	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 15:44:45.887044+07	1	\N	/automation/184	low	\N	\N	f	\N
1493	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 15:44:45.923996+07	1	\N	/automation/183	low	\N	\N	f	\N
1494	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 15:44:45.952423+07	1	\N	/automation/182	low	\N	\N	f	\N
1495	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:45.970322+07	1	\N	/automation/168	low	\N	\N	f	\N
1496	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 15:44:45.9893+07	1	\N	/automation/167	low	\N	\N	f	\N
1497	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 15:44:46.011608+07	1	\N	/automation/166	low	\N	\N	f	\N
648	24	\N	E2E R2: created -> add label	rule_created	2026-11-16 08:54:05.824432+07	1	\N	/automation/240	low	\N	\N	f	\N
650	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-16 08:54:05.916299+07	1	\N	/automation/241	low	\N	\N	f	\N
652	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-16 08:54:06.013712+07	1	\N	/automation/242	low	\N	\N	f	\N
655	24	\N	E2E R5: created -> lock	rule_created	2026-11-16 08:54:06.149686+07	1	\N	/automation/243	low	\N	\N	f	\N
657	24	\N	E2E R6: attachment -> category	rule_created	2026-11-16 08:54:06.239204+07	1	\N	/automation/244	low	\N	\N	f	\N
659	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-16 08:54:06.389956+07	1	\N	/automation/239	low	\N	\N	f	\N
1672	2	234	error	needs_assignment	2026-11-20 09:14:53.279622+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
1673	24	234	error	needs_assignment	2026-11-20 09:14:53.304037+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
1773	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-23 13:40:17.779079+07	\N	เหลือ 0 วัน	/systems?app=4&company=5	medium	4	5	t	2026-11-23 16:31:59.019+07
1770	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-23 13:40:07.24399+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	t	2026-11-23 16:32:29.051+07
1873	2	361	ทดสอบ	moved	2026-11-25 15:12:14.014147+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
2026	2	371	p	completed	2026-11-30 08:51:54.913432+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
2217	2	6	error	needs_assignment	2026-11-30 16:44:30.740787+07	1	error	/boards?issue=6	low	\N	\N	f	\N
696	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 08:58:12.680973+07	1	\N	/automation/245	low	\N	\N	f	\N
1513	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 16:47:02.460719+07	1	\N	/automation/236	low	\N	\N	f	\N
1514	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:02.509573+07	1	\N	/automation/235	low	\N	\N	f	\N
1515	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:02.538763+07	1	\N	/automation/234	low	\N	\N	f	\N
1516	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:02.570916+07	1	\N	/automation/233	low	\N	\N	f	\N
1517	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 16:47:02.600945+07	1	\N	/automation/232	low	\N	\N	f	\N
1518	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 16:47:02.637289+07	1	\N	/automation/208	low	\N	\N	f	\N
1519	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 16:47:02.663346+07	1	\N	/automation/207	low	\N	\N	f	\N
1520	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 16:47:02.693134+07	1	\N	/automation/204	low	\N	\N	f	\N
1521	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 16:47:02.716268+07	1	\N	/automation/199	low	\N	\N	f	\N
1522	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 16:47:02.752594+07	1	\N	/automation/184	low	\N	\N	f	\N
1523	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 16:47:02.786044+07	1	\N	/automation/183	low	\N	\N	f	\N
1524	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 16:47:02.815961+07	1	\N	/automation/182	low	\N	\N	f	\N
1525	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:02.845065+07	1	\N	/automation/168	low	\N	\N	f	\N
1526	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:02.878406+07	1	\N	/automation/167	low	\N	\N	f	\N
1527	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 16:47:02.906709+07	1	\N	/automation/166	low	\N	\N	f	\N
1674	23	203	u	moved	2026-11-20 09:14:54.614035+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
1675	2	203	u	moved	2026-11-20 09:14:54.621737+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
1775	13	364	ทดสอบ	moved	2026-11-23 13:54:23.546287+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2027	24	371	p	completed	2026-11-30 08:51:54.922023+07	1	error	/boards?issue=371	medium	\N	\N	f	\N
2219	24	36	ทดสอบ	needs_assignment	2026-11-30 16:44:38.214309+07	1	error	/boards?issue=36	low	\N	\N	f	\N
725	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:58:14.379515+07	1	\N	/automation/204	low	\N	\N	f	\N
726	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:58:14.413432+07	1	\N	/automation/199	low	\N	\N	f	\N
727	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:58:14.4416+07	1	\N	/automation/184	low	\N	\N	f	\N
728	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:58:14.472663+07	1	\N	/automation/183	low	\N	\N	f	\N
1528	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-18 16:47:03.599775+07	1	\N	/automation/293	low	\N	\N	f	\N
1529	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-18 16:47:03.682362+07	1	\N	/automation/293	low	\N	\N	f	\N
1530	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-18 16:47:03.72036+07	1	\N	/automation/293	low	\N	\N	f	\N
1531	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-18 16:47:03.746487+07	1	\N	/automation/293	low	\N	\N	f	\N
1676	2	233	a	needs_assignment	2026-11-20 09:15:02.158582+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1533	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-18 16:47:03.856904+07	1	\N	/automation/294	low	\N	\N	f	\N
1534	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-18 16:47:03.963511+07	1	\N	/automation/294	low	\N	\N	f	\N
1677	24	233	a	needs_assignment	2026-11-20 09:15:02.165781+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1535	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-18 16:47:03.993155+07	1	\N	/automation/293	low	\N	\N	f	\N
1678	2	361	ทดสอบ	needs_assignment	2026-11-20 09:15:08.083336+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1679	24	361	ทดสอบ	needs_assignment	2026-11-20 09:15:08.08654+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1536	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 16:47:04.070731+07	1	\N	/automation/236	low	\N	\N	f	\N
1537	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:04.10041+07	1	\N	/automation/235	low	\N	\N	f	\N
1538	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:04.135768+07	1	\N	/automation/234	low	\N	\N	f	\N
1539	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:04.16433+07	1	\N	/automation/233	low	\N	\N	f	\N
1540	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 16:47:04.196498+07	1	\N	/automation/232	low	\N	\N	f	\N
1541	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 16:47:04.229236+07	1	\N	/automation/208	low	\N	\N	f	\N
1542	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 16:47:04.247157+07	1	\N	/automation/207	low	\N	\N	f	\N
1543	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 16:47:04.275933+07	1	\N	/automation/204	low	\N	\N	f	\N
1544	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 16:47:04.303711+07	1	\N	/automation/199	low	\N	\N	f	\N
1545	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 16:47:04.335959+07	1	\N	/automation/184	low	\N	\N	f	\N
1546	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 16:47:04.369327+07	1	\N	/automation/183	low	\N	\N	f	\N
1547	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 16:47:04.398669+07	1	\N	/automation/182	low	\N	\N	f	\N
1548	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:04.421852+07	1	\N	/automation/168	low	\N	\N	f	\N
1549	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:04.443614+07	1	\N	/automation/167	low	\N	\N	f	\N
1550	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 16:47:04.47588+07	1	\N	/automation/166	low	\N	\N	f	\N
1551	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 16:47:05.195714+07	1	\N	/automation/236	low	\N	\N	f	\N
1552	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:05.226056+07	1	\N	/automation/235	low	\N	\N	f	\N
1553	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:05.258146+07	1	\N	/automation/234	low	\N	\N	f	\N
1554	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:05.295619+07	1	\N	/automation/233	low	\N	\N	f	\N
1555	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 16:47:05.316942+07	1	\N	/automation/232	low	\N	\N	f	\N
1556	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 16:47:05.35234+07	1	\N	/automation/208	low	\N	\N	f	\N
1557	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 16:47:05.386274+07	1	\N	/automation/207	low	\N	\N	f	\N
1558	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 16:47:05.404358+07	1	\N	/automation/204	low	\N	\N	f	\N
1682	13	235	เว็บเเสดง404	moved	2026-11-20 09:15:10.66024+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
782	24	83	ทดสอบ	stale	2026-11-16 09:00:00.194421+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
785	24	165	defghjk;	stale	2026-11-16 09:00:00.215364+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
786	23	203	u	stale	2026-11-16 09:00:00.227129+07	\N	Review · 7 วัน	/boards?issue=203	medium	\N	\N	f	\N
788	24	203	u	stale	2026-11-16 09:00:00.238054+07	\N	Review · 7 วัน	/boards?issue=203	medium	\N	\N	f	\N
1559	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 16:47:05.432096+07	1	\N	/automation/199	low	\N	\N	f	\N
1560	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 16:47:05.45977+07	1	\N	/automation/184	low	\N	\N	f	\N
1561	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 16:47:05.489429+07	1	\N	/automation/183	low	\N	\N	f	\N
1562	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 16:47:05.523316+07	1	\N	/automation/182	low	\N	\N	f	\N
1563	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:05.554672+07	1	\N	/automation/168	low	\N	\N	f	\N
1564	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:05.585985+07	1	\N	/automation/167	low	\N	\N	f	\N
1565	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 16:47:05.603183+07	1	\N	/automation/166	low	\N	\N	f	\N
1680	13	358	ก	moved	2026-11-20 09:15:09.284661+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1681	2	358	ก	moved	2026-11-20 09:15:09.290299+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1684	13	283	dfrtgyuiop	moved	2026-11-20 09:15:12.088452+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
2028	2	370	n	status_pending	2026-11-30 08:52:23.919471+07	1	error	/boards?issue=370	medium	\N	\N	f	\N
2030	2	370	n	moved	2026-11-30 08:52:26.885386+07	1	error	/boards?issue=370	medium	\N	\N	f	\N
2220	24	80	ทดสอบ1234567899	needs_assignment	2026-11-30 16:44:39.341068+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=80	low	\N	\N	f	\N
2221	24	38	ทดสอบ	needs_assignment	2026-11-30 16:44:40.551816+07	1	error	/boards?issue=38	low	\N	\N	f	\N
2223	24	37	ทดสอบ	needs_assignment	2026-11-30 16:44:57.166736+07	1	error	/boards?issue=37	low	\N	\N	f	\N
1566	24	\N	E2E R1: comment -> priority	rule_created	2026-11-18 16:47:05.731894+07	1	\N	/automation/295	low	\N	\N	f	\N
1683	2	235	เว็บเเสดง404	moved	2026-11-20 09:15:10.664888+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1777	13	364	ทดสอบ	completed	2026-11-23 14:24:23.549835+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1569	24	\N	E2E R2: created -> add label	rule_created	2026-11-18 16:47:05.846564+07	1	\N	/automation/296	low	\N	\N	f	\N
1779	24	364	ทดสอบ	completed	2026-11-23 14:24:23.565625+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1571	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-18 16:47:05.928613+07	1	\N	/automation/297	low	\N	\N	f	\N
2029	2	370	n	in_progress	2026-11-30 08:52:25.163127+07	1	error	/boards?issue=370	medium	\N	\N	f	\N
1573	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-18 16:47:06.018196+07	1	\N	/automation/298	low	\N	\N	f	\N
2222	24	78	1	needs_assignment	2026-11-30 16:44:55.637544+07	1	\N	/boards?issue=78	low	\N	\N	f	\N
2225	2	40	ทดสอบ1234	moved	2026-11-30 16:44:58.981706+07	1	error	/boards?issue=40	low	\N	\N	f	\N
1576	24	\N	E2E R5: created -> lock	rule_created	2026-11-18 16:47:06.157497+07	1	\N	/automation/299	low	\N	\N	f	\N
1578	24	\N	E2E R6: attachment -> category	rule_created	2026-11-18 16:47:06.253165+07	1	\N	/automation/300	low	\N	\N	f	\N
1580	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-18 16:47:06.425357+07	1	\N	/automation/295	low	\N	\N	f	\N
1581	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-18 16:47:06.458674+07	1	\N	/automation/296	low	\N	\N	f	\N
1582	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-18 16:47:06.494836+07	1	\N	/automation/297	low	\N	\N	f	\N
1583	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-18 16:47:06.569175+07	1	\N	/automation/298	low	\N	\N	f	\N
1584	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-18 16:47:06.61659+07	1	\N	/automation/299	low	\N	\N	f	\N
1585	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-18 16:47:06.640399+07	1	\N	/automation/300	low	\N	\N	f	\N
1586	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-18 16:47:06.737313+07	1	\N	/automation/236	low	\N	\N	f	\N
1587	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:06.766277+07	1	\N	/automation/235	low	\N	\N	f	\N
1588	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:06.79827+07	1	\N	/automation/234	low	\N	\N	f	\N
1589	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-18 16:47:06.830374+07	1	\N	/automation/233	low	\N	\N	f	\N
1590	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-18 16:47:06.855782+07	1	\N	/automation/232	low	\N	\N	f	\N
1591	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-18 16:47:06.885965+07	1	\N	/automation/208	low	\N	\N	f	\N
1592	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-18 16:47:06.902667+07	1	\N	/automation/207	low	\N	\N	f	\N
1593	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-18 16:47:06.936948+07	1	\N	/automation/204	low	\N	\N	f	\N
1594	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-18 16:47:06.965583+07	1	\N	/automation/199	low	\N	\N	f	\N
1595	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-18 16:47:07.000344+07	1	\N	/automation/184	low	\N	\N	f	\N
1596	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-18 16:47:07.030656+07	1	\N	/automation/183	low	\N	\N	f	\N
1597	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-18 16:47:07.060994+07	1	\N	/automation/182	low	\N	\N	f	\N
1598	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:07.083359+07	1	\N	/automation/168	low	\N	\N	f	\N
1599	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-18 16:47:07.107331+07	1	\N	/automation/167	low	\N	\N	f	\N
1600	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-18 16:47:07.139607+07	1	\N	/automation/166	low	\N	\N	f	\N
1616	13	4	เข้าสู่ระบบไม่ได้	edited	2026-11-19 15:17:48.032873+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=4	low	\N	\N	f	\N
1686	13	283	dfrtgyuiop	edited	2026-11-20 09:15:19.316053+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
1692	13	358	ก	moved	2026-11-20 09:15:33.050323+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1693	2	358	ก	moved	2026-11-20 09:15:33.054385+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
2031	2	370	n	completed	2026-11-30 08:52:36.773347+07	1	error	/boards?issue=370	medium	\N	\N	f	\N
2224	13	40	ทดสอบ1234	moved	2026-11-30 16:44:58.973143+07	1	error	/boards?issue=40	low	\N	\N	f	\N
1617	13	4	เข้าสู่ระบบไม่ได้	status_pending	2026-11-19 15:18:17.058096+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=4	low	\N	\N	f	\N
1687	13	283	dfrtgyuiop	status_pending	2026-11-20 09:15:20.773282+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
1688	2	283	dfrtgyuiop	status_pending	2026-11-20 09:15:20.781873+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
1780	13	364	ทดสอบ	moved	2026-11-23 14:25:10.007984+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2032	24	370	n	completed	2026-11-30 08:52:36.777699+07	1	error	/boards?issue=370	medium	\N	\N	f	\N
2226	24	42	ทดสอบ	needs_assignment	2026-11-30 16:45:00.324891+07	1	error	/boards?issue=42	low	\N	\N	f	\N
963	24	\N	E2E R1: comment -> priority	rule_created	2026-11-16 09:00:28.446477+07	1	\N	/automation/255	low	\N	\N	f	\N
966	24	\N	E2E R2: created -> add label	rule_created	2026-11-16 09:00:28.600989+07	1	\N	/automation/256	low	\N	\N	f	\N
968	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-16 09:00:28.726883+07	1	\N	/automation/257	low	\N	\N	f	\N
970	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-16 09:00:28.861852+07	1	\N	/automation/258	low	\N	\N	f	\N
973	24	\N	E2E R5: created -> lock	rule_created	2026-11-16 09:00:29.035937+07	1	\N	/automation/259	low	\N	\N	f	\N
1619	13	4	เข้าสู่ระบบไม่ได้	commented	2026-11-19 16:18:31.707196+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=4	low	\N	\N	f	\N
1689	13	235	เว็บเเสดง404	edited	2026-11-20 09:15:24.178923+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1690	13	235	เว็บเเสดง404	moved	2026-11-20 09:15:26.097286+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1691	2	235	เว็บเเสดง404	moved	2026-11-20 09:15:26.100549+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1694	13	358	ก	completed	2026-11-20 09:15:43.556764+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1695	2	358	ก	completed	2026-11-20 09:15:43.560014+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1696	24	358	ก	completed	2026-11-20 09:15:43.565668+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1698	2	233	a	in_progress	2026-11-20 09:15:50.153217+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1781	2	364	ทดสอบ	moved	2026-11-23 14:25:10.014799+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2033	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-30 08:52:36.834969+07	\N	ใช้ไป 40 / 40 ชม. • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	high	11	5	f	\N
2228	24	26	เทส	needs_assignment	2026-11-30 16:45:21.771512+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=26	low	\N	\N	f	\N
1016	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:10:15.443813+07	1	\N	/automation/208	low	\N	\N	f	\N
1621	13	4	เข้าสู่ระบบไม่ได้	commented	2026-11-19 16:20:23.723367+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=4	low	\N	\N	f	\N
1697	2	361	ทดสอบ	status_pending	2026-11-20 09:15:48.500112+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1782	13	364	ทดสอบ	completed	2026-11-23 14:27:44.866512+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1784	24	364	ทดสอบ	completed	2026-11-23 14:27:44.87874+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2034	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-30 08:52:36.848645+07	\N	ใช้ไป 40 / 40 ชม.	/systems?app=11&company=5	high	11	5	f	\N
2229	24	34	ทดสอบ	needs_assignment	2026-11-30 16:45:28.650514+07	1	error	/boards?issue=34	low	\N	\N	f	\N
1050	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:19.43672+07	1	\N	/automation/235	low	\N	\N	f	\N
1051	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:19.497841+07	1	\N	/automation/234	low	\N	\N	f	\N
1054	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:10:19.618671+07	1	\N	/automation/208	low	\N	\N	f	\N
1699	13	235	เว็บเเสดง404	completed	2026-11-20 09:17:04.910276+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1700	2	235	เว็บเเสดง404	completed	2026-11-20 09:17:04.91422+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1701	24	235	เว็บเเสดง404	completed	2026-11-20 09:17:04.917487+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1624	1	\N	CRM บริษัท รสละมุน จำกัด	app_expiring	2026-11-19 16:33:27.995401+07	\N	เหลือ 0 วัน	/systems	medium	11	6	f	\N
1623	24	\N	CRM บริษัท รสละมุน จำกัด	app_expiring	2026-11-19 16:33:27.985555+07	\N	เหลือ 0 วัน	/systems	medium	11	6	f	\N
1783	2	364	ทดสอบ	completed	2026-11-23 14:27:44.872291+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2035	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-30 08:52:36.87392+07	\N	ใช้ไป 40 / 40 ชม.	/systems?app=11&company=5	high	11	5	f	\N
2231	24	24	เทส	needs_assignment	2026-11-30 16:46:44.303453+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=24	medium	\N	\N	f	\N
1625	24	358	ก	created	2026-11-19 16:36:45.332097+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1626	1	358	ก	created	2026-11-19 16:36:45.33619+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1627	13	358	ก	assigned	2026-11-19 16:36:45.367159+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1629	13	358	ก	in_progress	2026-11-19 16:36:58.808156+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1704	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-20 09:17:04.975864+07	\N	ใช้ไป 10 / 10 ชม.	/systems	high	4	5	f	\N
1785	13	363	s	edited	2026-11-23 14:29:03.749236+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=363	medium	\N	\N	f	\N
2036	13	138	a	stale	2026-11-30 09:00:00.059153+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
2038	1	138	a	stale	2026-11-30 09:00:00.094222+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
2040	24	281	l	stale	2026-11-30 09:00:00.129739+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
2042	24	35	ทดสอบ	stale	2026-11-30 09:00:00.157567+07	\N	Review · 7 วัน	/boards?issue=35	medium	\N	\N	f	\N
2044	13	91	ทดสอบ	stale	2026-11-30 09:00:00.183974+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
2046	1	91	ทดสอบ	stale	2026-11-30 09:00:00.197891+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
2048	24	83	ทดสอบ	stale	2026-11-30 09:00:00.221102+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
2050	13	165	defghjk;	stale	2026-11-30 09:00:00.248278+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
2052	1	165	defghjk;	stale	2026-11-30 09:00:00.261843+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
2054	1	33	ทดสอบ	stale	2026-11-30 09:00:00.309278+07	\N	Review · 7 วัน	/boards?issue=33	medium	\N	\N	f	\N
2056	1	84	test	stale	2026-11-30 09:00:00.345923+07	\N	Review · 7 วัน	/boards?issue=84	medium	\N	\N	f	\N
2058	24	359	ทดสอบ	stale	2026-11-30 09:00:00.404382+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=359	medium	\N	\N	f	\N
2060	13	319	เข้าไม่ได้	stale	2026-11-30 09:00:00.427968+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
2062	1	319	เข้าไม่ได้	stale	2026-11-30 09:00:00.441795+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
2064	24	89	ทดสอบ	stale	2026-11-30 09:00:00.459113+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
2066	24	17	พพ	stale	2026-11-30 09:00:00.479651+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=17	medium	\N	\N	f	\N
2068	24	25	เทส	stale	2026-11-30 09:00:00.505144+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=25	medium	\N	\N	f	\N
2070	13	362	.	stale	2026-11-30 09:00:00.530314+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=362	medium	\N	\N	f	\N
2072	1	362	.	stale	2026-11-30 09:00:00.541337+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=362	medium	\N	\N	f	\N
2074	1	234	error	stale	2026-11-30 09:00:00.562108+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=234	medium	\N	\N	f	\N
2076	24	203	u	stale	2026-11-30 09:00:00.579392+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=203	medium	\N	\N	f	\N
2078	13	360	ทดสอบ	stale	2026-11-30 09:00:00.601835+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=360	medium	\N	\N	f	\N
2135	24	30	เทส	stale	2026-11-30 09:00:01.132624+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=30	medium	\N	\N	f	\N
2137	24	94	ด	stale	2026-11-30 09:00:01.147251+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=94	medium	\N	\N	f	\N
2139	24	24	เทส	stale	2026-11-30 09:00:01.163204+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=24	medium	\N	\N	f	\N
2141	13	28	t	stale	2026-11-30 09:00:01.178821+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
2143	1	28	t	stale	2026-11-30 09:00:01.187967+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
2145	1	26	เทส	stale	2026-11-30 09:00:01.205196+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=26	medium	\N	\N	f	\N
2147	24	139	f	stale	2026-11-30 09:00:01.221397+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
2149	24	13	ทดสอบ	stale	2026-11-30 09:00:01.237525+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=13	medium	\N	\N	f	\N
2151	24	80	ทดสอบ1234567899	stale	2026-11-30 09:00:01.2536+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=80	low	\N	\N	f	\N
2153	24	6	error	stale	2026-11-30 09:00:01.27211+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=6	medium	\N	\N	f	\N
2155	24	78	1	stale	2026-11-30 09:00:01.2867+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=78	medium	\N	\N	f	\N
2232	13	32	ทดสอบ	moved	2026-11-30 16:46:50.071657+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=32	medium	\N	\N	f	\N
1628	13	358	ก	edited	2026-11-19 16:36:55.87173+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1705	2	233	a	moved	2026-11-20 09:17:22.359936+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
557	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expired	2026-11-11 08:15:04.425883+07	\N	เลยกำหนด 1 วัน	/systems	high	4	4	f	\N
555	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expired	2026-11-11 08:15:04.405274+07	\N	เลยกำหนด 1 วัน	/systems	high	4	4	f	\N
1786	13	363	s	status_pending	2026-11-23 14:29:05.646319+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=363	medium	\N	\N	f	\N
2037	24	138	a	stale	2026-11-30 09:00:00.080053+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
2039	13	281	l	stale	2026-11-30 09:00:00.118937+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
2041	1	281	l	stale	2026-11-30 09:00:00.139694+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
2043	1	35	ทดสอบ	stale	2026-11-30 09:00:00.165958+07	\N	Review · 7 วัน	/boards?issue=35	medium	\N	\N	f	\N
2045	24	91	ทดสอบ	stale	2026-11-30 09:00:00.190346+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
2047	13	83	ทดสอบ	stale	2026-11-30 09:00:00.214465+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
2049	1	83	ทดสอบ	stale	2026-11-30 09:00:00.229811+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
2051	24	165	defghjk;	stale	2026-11-30 09:00:00.255369+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
2053	24	33	ทดสอบ	stale	2026-11-30 09:00:00.297271+07	\N	Review · 7 วัน	/boards?issue=33	medium	\N	\N	f	\N
2055	24	84	test	stale	2026-11-30 09:00:00.332546+07	\N	Review · 7 วัน	/boards?issue=84	medium	\N	\N	f	\N
2059	1	359	ทดสอบ	stale	2026-11-30 09:00:00.412493+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=359	medium	\N	\N	f	\N
2061	24	319	เข้าไม่ได้	stale	2026-11-30 09:00:00.433881+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
2063	13	89	ทดสอบ	stale	2026-11-30 09:00:00.453303+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
2065	1	89	ทดสอบ	stale	2026-11-30 09:00:00.466041+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
2067	1	17	พพ	stale	2026-11-30 09:00:00.48528+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=17	medium	\N	\N	f	\N
2069	1	25	เทส	stale	2026-11-30 09:00:00.512389+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=25	medium	\N	\N	f	\N
2071	24	362	.	stale	2026-11-30 09:00:00.535531+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=362	medium	\N	\N	f	\N
2073	24	234	error	stale	2026-11-30 09:00:00.552756+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=234	medium	\N	\N	f	\N
2075	23	203	u	stale	2026-11-30 09:00:00.573258+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=203	medium	\N	\N	f	\N
2077	1	203	u	stale	2026-11-30 09:00:00.58618+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=203	medium	\N	\N	f	\N
2079	24	360	ทดสอบ	stale	2026-11-30 09:00:00.606938+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=360	medium	\N	\N	f	\N
2081	13	92	เข้าสู่ระบบไม่ได้	stale	2026-11-30 09:00:00.63657+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
2083	1	92	เข้าสู่ระบบไม่ได้	stale	2026-11-30 09:00:00.64905+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
2085	1	7	dddd	stale	2026-11-30 09:00:00.677086+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=7	low	\N	\N	f	\N
2087	1	20	เทส	stale	2026-11-30 09:00:00.695824+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=20	high	\N	\N	f	\N
2089	1	15	ee	stale	2026-11-30 09:00:00.714067+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=15	medium	\N	\N	f	\N
2091	1	21	เทส	stale	2026-11-30 09:00:00.73297+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=21	medium	\N	\N	f	\N
2093	1	8	kkkk	stale	2026-11-30 09:00:00.751428+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=8	medium	\N	\N	f	\N
2095	1	12	ฟฟ	stale	2026-11-30 09:00:00.769764+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=12	low	\N	\N	f	\N
2097	24	86	ทดสอบ	stale	2026-11-30 09:00:00.790804+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
2099	24	9	าาา	stale	2026-11-30 09:00:00.806899+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=9	medium	\N	\N	f	\N
2101	24	41	ทดสอบ	stale	2026-11-30 09:00:00.824274+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=41	low	\N	\N	f	\N
2103	13	88	123	stale	2026-11-30 09:00:00.842013+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
2105	1	88	123	stale	2026-11-30 09:00:00.851763+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
2107	1	14	gggg	stale	2026-11-30 09:00:00.866926+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=14	medium	\N	\N	f	\N
2109	1	10	เข้าหน้า loginไม่ได้	stale	2026-11-30 09:00:00.882924+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=10	medium	\N	\N	f	\N
1198	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:18.378386+07	1	\N	/automation/233	low	\N	\N	f	\N
1199	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:59:18.408667+07	1	\N	/automation/232	low	\N	\N	f	\N
2111	1	18	เทส	stale	2026-11-30 09:00:00.900544+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=18	medium	\N	\N	f	\N
2113	1	5	fffff	stale	2026-11-30 09:00:00.920836+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=5	low	\N	\N	f	\N
2115	1	19	กดเ้่า	stale	2026-11-30 09:00:00.937651+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=19	medium	\N	\N	f	\N
2117	1	22	เทส	stale	2026-11-30 09:00:00.954275+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=22	medium	\N	\N	f	\N
2119	1	23	เทส	stale	2026-11-30 09:00:00.973549+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=23	medium	\N	\N	f	\N
2121	24	318	ฟ	stale	2026-11-30 09:00:00.991554+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
2123	24	11	กกก	stale	2026-11-30 09:00:01.013372+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=11	medium	\N	\N	f	\N
2125	24	39	ทดสอบ	stale	2026-11-30 09:00:01.033062+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=39	low	\N	\N	f	\N
1631	13	358	ก	moved	2026-11-19 16:37:00.511526+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1706	2	233	a	completed	2026-11-20 09:17:30.165635+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1707	24	233	a	completed	2026-11-20 09:17:30.171638+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1634	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-19 16:37:06.441812+07	\N	ใช้ไป 80 / 80 ชม.	/systems	high	4	5	f	\N
1787	2	363	s	status_pending	2026-11-23 14:29:05.655847+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=363	medium	\N	\N	f	\N
1635	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-19 16:37:06.530039+07	\N	ใช้ไป 80 / 80 ชม.	/systems	high	4	5	t	2026-11-24 08:23:39.766+07
2057	13	359	ทดสอบ	stale	2026-11-30 09:00:00.39448+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=359	medium	\N	\N	f	\N
2233	13	32	ทดสอบ	edited	2026-11-30 16:46:50.13018+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=32	medium	\N	\N	f	\N
1636	13	358	ก	completed	2026-11-19 16:37:08.811498+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1708	2	233	a	moved	2026-11-20 09:17:32.636718+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1638	24	358	ก	completed	2026-11-19 16:37:08.826053+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1788	24	365	า	created	2026-11-23 14:29:22.959349+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1790	13	365	า	assigned	2026-11-23 14:29:23.002746+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1794	13	365	า	moved	2026-11-23 14:31:03.599715+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
2080	1	360	ทดสอบ	stale	2026-11-30 09:00:00.612753+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=360	medium	\N	\N	f	\N
2082	24	92	เข้าสู่ระบบไม่ได้	stale	2026-11-30 09:00:00.64296+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
2084	24	7	dddd	stale	2026-11-30 09:00:00.670864+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=7	low	\N	\N	f	\N
2086	24	20	เทส	stale	2026-11-30 09:00:00.688598+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=20	high	\N	\N	f	\N
2088	24	15	ee	stale	2026-11-30 09:00:00.708647+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=15	medium	\N	\N	f	\N
2090	24	21	เทส	stale	2026-11-30 09:00:00.72684+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=21	medium	\N	\N	f	\N
2092	24	8	kkkk	stale	2026-11-30 09:00:00.745506+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=8	medium	\N	\N	f	\N
2094	24	12	ฟฟ	stale	2026-11-30 09:00:00.765093+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=12	low	\N	\N	f	\N
2096	13	86	ทดสอบ	stale	2026-11-30 09:00:00.7823+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
2098	1	86	ทดสอบ	stale	2026-11-30 09:00:00.797402+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
2100	1	9	าาา	stale	2026-11-30 09:00:00.812323+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=9	medium	\N	\N	f	\N
2102	1	41	ทดสอบ	stale	2026-11-30 09:00:00.830796+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=41	low	\N	\N	f	\N
2104	24	88	123	stale	2026-11-30 09:00:00.847661+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
2106	24	14	gggg	stale	2026-11-30 09:00:00.861839+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=14	medium	\N	\N	f	\N
2108	24	10	เข้าหน้า loginไม่ได้	stale	2026-11-30 09:00:00.878535+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=10	medium	\N	\N	f	\N
2110	24	18	เทส	stale	2026-11-30 09:00:00.896499+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=18	medium	\N	\N	f	\N
2112	24	5	fffff	stale	2026-11-30 09:00:00.916096+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=5	low	\N	\N	f	\N
2114	24	19	กดเ้่า	stale	2026-11-30 09:00:00.932961+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=19	medium	\N	\N	f	\N
2116	24	22	เทส	stale	2026-11-30 09:00:00.948836+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=22	medium	\N	\N	f	\N
2118	24	23	เทส	stale	2026-11-30 09:00:00.967929+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=23	medium	\N	\N	f	\N
2120	13	318	ฟ	stale	2026-11-30 09:00:00.984553+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
2122	1	318	ฟ	stale	2026-11-30 09:00:00.99775+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
2124	1	11	กกก	stale	2026-11-30 09:00:01.018101+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=11	medium	\N	\N	f	\N
2126	1	39	ทดสอบ	stale	2026-11-30 09:00:01.040768+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=39	low	\N	\N	f	\N
2128	1	16	-ำพะั้ี	stale	2026-11-30 09:00:01.063173+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=16	medium	\N	\N	f	\N
2130	24	4	เข้าสู่ระบบไม่ได้	stale	2026-11-30 09:00:01.089667+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=4	low	\N	\N	f	\N
2132	13	283	dfrtgyuiop	stale	2026-11-30 09:00:01.105254+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=283	medium	\N	\N	f	\N
2134	1	283	dfrtgyuiop	stale	2026-11-30 09:00:01.117351+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=283	medium	\N	\N	f	\N
2136	1	30	เทส	stale	2026-11-30 09:00:01.136749+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=30	medium	\N	\N	f	\N
2138	1	94	ด	stale	2026-11-30 09:00:01.151806+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=94	medium	\N	\N	f	\N
2140	1	24	เทส	stale	2026-11-30 09:00:01.16741+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=24	medium	\N	\N	f	\N
2142	24	28	t	stale	2026-11-30 09:00:01.183378+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
2144	24	26	เทส	stale	2026-11-30 09:00:01.20021+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=26	medium	\N	\N	f	\N
2146	13	139	f	stale	2026-11-30 09:00:01.215679+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
2148	1	139	f	stale	2026-11-30 09:00:01.226724+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
2150	1	13	ทดสอบ	stale	2026-11-30 09:00:01.243142+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=13	medium	\N	\N	f	\N
2152	1	80	ทดสอบ1234567899	stale	2026-11-30 09:00:01.259212+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=80	low	\N	\N	f	\N
2154	1	6	error	stale	2026-11-30 09:00:01.277994+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=6	medium	\N	\N	f	\N
2156	1	78	1	stale	2026-11-30 09:00:01.292418+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=78	medium	\N	\N	f	\N
2158	1	43	ทดสอบ	stale	2026-11-30 09:00:01.30876+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=43	medium	\N	\N	f	\N
2160	1	38	ทดสอบ	stale	2026-11-30 09:00:01.323155+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=38	low	\N	\N	f	\N
2162	1	81	123456	stale	2026-11-30 09:00:01.341939+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=81	high	\N	\N	f	\N
2164	24	40	ทดสอบ1234	stale	2026-11-30 09:00:01.358888+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	f	\N
2166	24	34	ทดสอบ	stale	2026-11-30 09:00:01.375774+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=34	high	\N	\N	f	\N
2168	24	79	เทส	stale	2026-11-30 09:00:01.394877+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=79	medium	\N	\N	f	\N
2170	24	98	ทดสอบ	stale	2026-11-30 09:00:01.40974+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=98	medium	\N	\N	f	\N
1709	13	358	ก	moved	2026-11-20 09:22:30.516373+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1710	2	358	ก	moved	2026-11-20 09:22:30.520735+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
506	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-10 08:12:38.605074+07	\N	เหลือ 0 วัน	/systems	medium	11	5	f	\N
1640	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-19 16:40:05.246745+07	\N	เหลือ 0 วัน	/systems	medium	11	5	f	\N
1639	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-19 16:40:05.240198+07	\N	เหลือ 0 วัน	/systems	medium	11	5	f	\N
508	24	\N	CRM บริษัท รสละมุน จำกัด	app_expiring	2026-11-10 08:13:17.303385+07	\N	เหลือ 0 วัน	/systems	medium	11	6	f	\N
1731	2	361	ทดสอบ	commented	2026-11-23 08:45:18.553347+07	1	error	/boards?issue=361	medium	\N	\N	f	\N
1789	1	365	า	created	2026-11-23 14:29:22.966701+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	t	2026-11-23 16:19:38.988+07
2127	24	16	-ำพะั้ี	stale	2026-11-30 09:00:01.054481+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=16	medium	\N	\N	f	\N
2129	13	4	เข้าสู่ระบบไม่ได้	stale	2026-11-30 09:00:01.084629+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=4	low	\N	\N	f	\N
2131	1	4	เข้าสู่ระบบไม่ได้	stale	2026-11-30 09:00:01.095407+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=4	low	\N	\N	f	\N
2133	24	283	dfrtgyuiop	stale	2026-11-30 09:00:01.112378+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=283	medium	\N	\N	f	\N
2157	24	43	ทดสอบ	stale	2026-11-30 09:00:01.303788+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=43	medium	\N	\N	f	\N
2159	24	38	ทดสอบ	stale	2026-11-30 09:00:01.318737+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=38	low	\N	\N	f	\N
2161	24	81	123456	stale	2026-11-30 09:00:01.336473+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=81	high	\N	\N	f	\N
2163	13	40	ทดสอบ1234	stale	2026-11-30 09:00:01.35321+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	f	\N
2165	1	40	ทดสอบ1234	stale	2026-11-30 09:00:01.364777+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	f	\N
2167	1	34	ทดสอบ	stale	2026-11-30 09:00:01.380569+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=34	high	\N	\N	f	\N
169	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_created	2026-10-29 11:10:24.503399+07	1	\N	/automation/204	low	\N	\N	f	\N
344	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-04 09:07:22.742586+07	1	\N	/automation/219	low	\N	\N	f	\N
2169	1	79	เทส	stale	2026-11-30 09:00:01.400428+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=79	medium	\N	\N	f	\N
2171	1	98	ทดสอบ	stale	2026-11-30 09:00:01.414481+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=98	medium	\N	\N	f	\N
2173	1	42	ทดสอบ	stale	2026-11-30 09:00:01.430386+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=42	low	\N	\N	f	\N
345	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-04 09:07:22.894664+07	1	\N	/automation/219	low	\N	\N	f	\N
346	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-04 09:07:22.948209+07	1	\N	/automation/218	low	\N	\N	f	\N
347	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-04 09:07:23.111303+07	1	\N	/automation/208	low	\N	\N	f	\N
348	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-04 09:07:23.158453+07	1	\N	/automation/207	low	\N	\N	f	\N
349	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-04 09:07:23.203751+07	1	\N	/automation/204	low	\N	\N	f	\N
350	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-04 09:07:23.234079+07	1	\N	/automation/199	low	\N	\N	f	\N
367	24	\N	E2E R1: comment -> priority	rule_created	2026-11-04 09:07:24.749558+07	1	\N	/automation/220	low	\N	\N	f	\N
2175	24	90	จำรหัสไม่ได้	stale	2026-11-30 09:00:01.450009+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	f	\N
2177	24	87	login ไม่ได้.	stale	2026-11-30 09:00:01.469265+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=87	low	\N	\N	f	\N
2179	24	85	าา	stale	2026-11-30 09:00:01.484901+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=85	low	\N	\N	f	\N
2181	24	37	ทดสอบ	stale	2026-11-30 09:00:01.501166+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=37	low	\N	\N	f	\N
2183	24	36	ทดสอบ	stale	2026-11-30 09:00:01.517148+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=36	medium	\N	\N	f	\N
2185	24	29	เทส	stale	2026-11-30 09:00:01.533151+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=29	medium	\N	\N	f	\N
2187	13	32	ทดสอบ	stale	2026-11-30 09:00:01.548837+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
2189	1	32	ทดสอบ	stale	2026-11-30 09:00:01.558751+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
2191	1	31	ทดสอบ	stale	2026-11-30 09:00:01.574536+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=31	medium	\N	\N	f	\N
2193	1	99	d	stale	2026-11-30 09:00:01.587993+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=99	medium	\N	\N	f	\N
2234	2	13	ทดสอบ	needs_assignment	2026-11-30 16:46:57.398704+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=13	medium	\N	\N	f	\N
1711	13	358	ก	completed	2026-11-20 09:22:33.24124+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1712	2	358	ก	completed	2026-11-20 09:22:33.245887+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1713	24	358	ก	completed	2026-11-20 09:22:33.249635+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
1716	13	235	เว็บเเสดง404	completed	2026-11-20 09:22:46.963601+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1718	24	235	เว็บเเสดง404	completed	2026-11-20 09:22:46.970218+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1642	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-19 16:41:07.8733+07	\N	เหลือ 0 วัน	/systems	medium	4	5	f	\N
329	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-04 09:07:20.920427+07	1	\N	/automation/208	low	\N	\N	f	\N
330	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-04 09:07:20.964811+07	1	\N	/automation/207	low	\N	\N	f	\N
331	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-04 09:07:20.991891+07	1	\N	/automation/204	low	\N	\N	f	\N
1641	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-19 16:41:07.869491+07	\N	เหลือ 0 วัน	/systems	medium	4	5	f	\N
332	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-04 09:07:21.024975+07	1	\N	/automation/199	low	\N	\N	f	\N
510	24	\N	CRM บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-10 08:14:20.125943+07	\N	เหลือ 0 วัน	/systems	medium	11	4	f	\N
333	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-04 09:07:21.054664+07	1	\N	/automation/184	low	\N	\N	f	\N
170	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ปลดล็อกการ์ด	rule_created	2026-10-29 11:13:50.956945+07	1	\N	/automation/205	low	\N	\N	f	\N
1791	13	365	า	edited	2026-11-23 14:29:38.810338+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
2172	24	42	ทดสอบ	stale	2026-11-30 09:00:01.424521+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=42	low	\N	\N	f	\N
2174	13	90	จำรหัสไม่ได้	stale	2026-11-30 09:00:01.44322+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	f	\N
2176	1	90	จำรหัสไม่ได้	stale	2026-11-30 09:00:01.457366+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	f	\N
2178	1	87	login ไม่ได้.	stale	2026-11-30 09:00:01.473678+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=87	low	\N	\N	f	\N
2180	1	85	าา	stale	2026-11-30 09:00:01.490284+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=85	low	\N	\N	f	\N
2182	1	37	ทดสอบ	stale	2026-11-30 09:00:01.505685+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=37	low	\N	\N	f	\N
2184	1	36	ทดสอบ	stale	2026-11-30 09:00:01.521489+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=36	medium	\N	\N	f	\N
2186	1	29	เทส	stale	2026-11-30 09:00:01.538739+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=29	medium	\N	\N	f	\N
181	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_created	2026-10-29 11:15:14.732353+07	1	\N	/automation/206	low	\N	\N	f	\N
2188	24	32	ทดสอบ	stale	2026-11-30 09:00:01.55295+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
2190	24	31	ทดสอบ	stale	2026-11-30 09:00:01.570069+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=31	medium	\N	\N	f	\N
334	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-04 09:07:21.085726+07	1	\N	/automation/183	low	\N	\N	f	\N
2192	24	99	d	stale	2026-11-30 09:00:01.583319+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=99	medium	\N	\N	f	\N
2235	24	13	ทดสอบ	needs_assignment	2026-11-30 16:46:57.402998+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=13	medium	\N	\N	f	\N
188	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_created	2026-10-29 14:34:59.822892+07	1	\N	/automation/207	low	\N	\N	f	\N
335	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-04 09:07:21.124457+07	1	\N	/automation/182	low	\N	\N	f	\N
189	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_created	2026-10-29 14:35:23.416073+07	1	\N	/automation/208	low	\N	\N	f	\N
336	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:21.157307+07	1	\N	/automation/168	low	\N	\N	f	\N
337	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:21.184874+07	1	\N	/automation/167	low	\N	\N	f	\N
338	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-04 09:07:21.221698+07	1	\N	/automation/166	low	\N	\N	f	\N
351	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-04 09:07:23.27429+07	1	\N	/automation/184	low	\N	\N	f	\N
352	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-04 09:07:23.311482+07	1	\N	/automation/183	low	\N	\N	f	\N
353	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-04 09:07:23.350476+07	1	\N	/automation/182	low	\N	\N	f	\N
354	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:23.382818+07	1	\N	/automation/168	low	\N	\N	f	\N
355	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:23.405169+07	1	\N	/automation/167	low	\N	\N	f	\N
356	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-04 09:07:23.444312+07	1	\N	/automation/166	low	\N	\N	f	\N
357	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-04 09:07:24.273877+07	1	\N	/automation/208	low	\N	\N	f	\N
358	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-04 09:07:24.308435+07	1	\N	/automation/207	low	\N	\N	f	\N
359	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-04 09:07:24.340201+07	1	\N	/automation/204	low	\N	\N	f	\N
360	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-04 09:07:24.372749+07	1	\N	/automation/199	low	\N	\N	f	\N
361	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-04 09:07:24.409652+07	1	\N	/automation/184	low	\N	\N	f	\N
362	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-04 09:07:24.452323+07	1	\N	/automation/183	low	\N	\N	f	\N
363	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-04 09:07:24.485101+07	1	\N	/automation/182	low	\N	\N	f	\N
364	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:24.525898+07	1	\N	/automation/168	low	\N	\N	f	\N
365	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:24.553477+07	1	\N	/automation/167	low	\N	\N	f	\N
366	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-04 09:07:24.585302+07	1	\N	/automation/166	low	\N	\N	f	\N
1714	13	235	เว็บเเสดง404	moved	2026-11-20 09:22:37.324281+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
370	24	\N	E2E R2: created -> add label	rule_created	2026-11-04 09:07:24.931547+07	1	\N	/automation/221	low	\N	\N	f	\N
1715	2	235	เว็บเเสดง404	moved	2026-11-20 09:22:37.328959+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
372	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-04 09:07:25.076581+07	1	\N	/automation/222	low	\N	\N	f	\N
374	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-04 09:07:25.22341+07	1	\N	/automation/223	low	\N	\N	f	\N
548	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-10 09:25:29.61328+07	\N	เหลือ 6 วัน	/systems	medium	4	4	f	\N
540	24	\N	CRM บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-10 08:42:42.481882+07	\N	เหลือ 0 วัน	/systems	medium	11	4	f	\N
377	24	\N	E2E R5: created -> lock	rule_created	2026-11-04 09:07:25.451346+07	1	\N	/automation/224	low	\N	\N	f	\N
379	24	\N	E2E R6: attachment -> category	rule_created	2026-11-04 09:07:25.594744+07	1	\N	/automation/225	low	\N	\N	f	\N
1733	24	364	ทดสอบ	created	2026-11-23 09:12:01.469427+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
198	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-10-29 14:38:50.578594+07	1	\N	/automation/199	low	\N	\N	f	\N
199	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-10-29 14:39:11.130311+07	1	\N	/automation/168	low	\N	\N	f	\N
200	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-10-29 14:39:17.415644+07	1	\N	/automation/182	low	\N	\N	f	\N
201	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-10-29 14:39:23.929086+07	1	\N	/automation/184	low	\N	\N	f	\N
1735	13	364	ทดสอบ	assigned	2026-11-23 09:12:01.518462+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
339	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-04 09:07:22.429159+07	1	\N	/automation/218	low	\N	\N	f	\N
340	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-04 09:07:22.543848+07	1	\N	/automation/218	low	\N	\N	f	\N
202	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-10-30 09:42:20.594609+07	1	\N	/automation/208	low	\N	\N	f	\N
203	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-10-30 09:42:20.632486+07	1	\N	/automation/207	low	\N	\N	f	\N
204	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-10-30 09:42:20.671501+07	1	\N	/automation/204	low	\N	\N	f	\N
205	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-10-30 09:42:20.699547+07	1	\N	/automation/199	low	\N	\N	f	\N
206	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-10-30 09:42:20.74246+07	1	\N	/automation/184	low	\N	\N	f	\N
1792	13	365	า	status_pending	2026-11-23 14:29:40.53693+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
207	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-10-30 09:42:20.779049+07	1	\N	/automation/183	low	\N	\N	f	\N
208	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-10-30 09:42:20.806629+07	1	\N	/automation/182	low	\N	\N	f	\N
209	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:20.837168+07	1	\N	/automation/168	low	\N	\N	f	\N
210	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:20.872562+07	1	\N	/automation/167	low	\N	\N	f	\N
211	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-10-30 09:42:20.915846+07	1	\N	/automation/166	low	\N	\N	f	\N
212	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-10-30 09:42:21.988853+07	1	\N	/automation/209	low	\N	\N	f	\N
213	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-10-30 09:42:22.069472+07	1	\N	/automation/209	low	\N	\N	f	\N
214	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-10-30 09:42:22.105357+07	1	\N	/automation/209	low	\N	\N	f	\N
215	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-10-30 09:42:22.133855+07	1	\N	/automation/209	low	\N	\N	f	\N
217	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-10-30 09:42:22.243936+07	1	\N	/automation/210	low	\N	\N	f	\N
219	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-10-30 09:42:22.449456+07	1	\N	/automation/208	low	\N	\N	f	\N
220	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-10-30 09:42:22.477693+07	1	\N	/automation/207	low	\N	\N	f	\N
221	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-10-30 09:42:22.51245+07	1	\N	/automation/204	low	\N	\N	f	\N
222	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-10-30 09:42:22.552804+07	1	\N	/automation/199	low	\N	\N	f	\N
223	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-10-30 09:42:22.589864+07	1	\N	/automation/184	low	\N	\N	f	\N
224	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-10-30 09:42:22.633117+07	1	\N	/automation/183	low	\N	\N	f	\N
225	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-10-30 09:42:22.662072+07	1	\N	/automation/182	low	\N	\N	f	\N
226	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:22.699225+07	1	\N	/automation/168	low	\N	\N	f	\N
228	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-10-30 09:42:22.760942+07	1	\N	/automation/166	low	\N	\N	f	\N
229	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-10-30 09:42:23.623602+07	1	\N	/automation/208	low	\N	\N	f	\N
230	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-10-30 09:42:23.650946+07	1	\N	/automation/207	low	\N	\N	f	\N
231	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-10-30 09:42:23.674849+07	1	\N	/automation/204	low	\N	\N	f	\N
232	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-10-30 09:42:23.707581+07	1	\N	/automation/199	low	\N	\N	f	\N
233	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-10-30 09:42:23.73251+07	1	\N	/automation/184	low	\N	\N	f	\N
234	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-10-30 09:42:23.752196+07	1	\N	/automation/183	low	\N	\N	f	\N
235	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-10-30 09:42:23.787185+07	1	\N	/automation/182	low	\N	\N	f	\N
236	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:23.816699+07	1	\N	/automation/168	low	\N	\N	f	\N
237	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:23.842353+07	1	\N	/automation/167	low	\N	\N	f	\N
238	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-10-30 09:42:23.879355+07	1	\N	/automation/166	low	\N	\N	f	\N
239	24	\N	E2E R1: comment -> priority	rule_created	2026-10-30 09:42:24.02002+07	1	\N	/automation/211	low	\N	\N	f	\N
1719	13	235	เว็บเเสดง404	moved	2026-11-20 09:31:31.072123+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
241	24	\N	E2E R2: created -> add label	rule_created	2026-10-30 09:42:24.147752+07	1	\N	/automation/212	low	\N	\N	f	\N
243	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-10-30 09:42:24.26656+07	1	\N	/automation/213	low	\N	\N	f	\N
245	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-10-30 09:42:24.461254+07	1	\N	/automation/214	low	\N	\N	f	\N
559	24	\N	CRM บริษัท ร่มโพธิ์ จำกัด	app_expired	2026-11-11 08:15:04.449346+07	\N	เลยกำหนด 1 วัน	/systems	high	11	4	f	\N
1734	1	364	ทดสอบ	created	2026-11-23 09:12:01.475262+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
248	24	\N	E2E R5: created -> lock	rule_created	2026-10-30 09:42:24.665421+07	1	\N	/automation/215	low	\N	\N	f	\N
250	24	\N	E2E R6: attachment -> category	rule_created	2026-10-30 09:42:24.772914+07	1	\N	/automation/216	low	\N	\N	f	\N
341	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-04 09:07:22.570372+07	1	\N	/automation/218	low	\N	\N	f	\N
2194	24	\N	เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ	rule_created	2026-11-30 09:18:49.517448+07	1	\N	/automation/302	low	\N	\N	f	\N
252	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-10-30 09:42:25.117281+07	1	\N	/automation/208	low	\N	\N	f	\N
253	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-10-30 09:42:25.136662+07	1	\N	/automation/207	low	\N	\N	f	\N
254	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-10-30 09:42:25.167864+07	1	\N	/automation/204	low	\N	\N	f	\N
255	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-10-30 09:42:25.198407+07	1	\N	/automation/199	low	\N	\N	f	\N
256	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-10-30 09:42:25.229656+07	1	\N	/automation/184	low	\N	\N	f	\N
257	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-10-30 09:42:25.250916+07	1	\N	/automation/183	low	\N	\N	f	\N
258	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-10-30 09:42:25.275195+07	1	\N	/automation/182	low	\N	\N	f	\N
259	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:25.303694+07	1	\N	/automation/168	low	\N	\N	f	\N
260	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-10-30 09:42:25.335022+07	1	\N	/automation/167	low	\N	\N	f	\N
261	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-10-30 09:42:25.36938+07	1	\N	/automation/166	low	\N	\N	f	\N
342	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-04 09:07:22.604307+07	1	\N	/automation/218	low	\N	\N	f	\N
542	24	\N	ZZ-TEST-CARRY บริษัท รสละมุน จำกัด	app_expired	2026-11-10 08:54:11.039455+07	\N	เลยกำหนด 313 วัน	/systems	high	\N	\N	f	\N
553	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-10 14:16:20.343824+07	\N	เหลือ 0 วัน	/systems	medium	4	4	f	\N
534	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-10 08:37:59.350164+07	\N	เหลือ 0 วัน	/systems	medium	4	4	f	\N
1721	13	235	เว็บเเสดง404	completed	2026-11-20 10:13:19.498975+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1723	24	235	เว็บเเสดง404	completed	2026-11-20 10:13:19.511372+07	1	error	/boards?issue=235	medium	\N	\N	f	\N
1736	13	364	ทดสอบ	edited	2026-11-23 09:14:03.246336+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1796	13	365	า	status_pending	2026-11-23 14:31:07.958967+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
388	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-04 09:07:26.146171+07	1	\N	/automation/207	low	\N	\N	f	\N
389	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-04 09:07:26.177222+07	1	\N	/automation/204	low	\N	\N	f	\N
390	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-04 09:07:26.208635+07	1	\N	/automation/199	low	\N	\N	f	\N
391	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-04 09:07:26.239916+07	1	\N	/automation/184	low	\N	\N	f	\N
392	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-04 09:07:26.272685+07	1	\N	/automation/183	low	\N	\N	f	\N
393	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-04 09:07:26.324197+07	1	\N	/automation/182	low	\N	\N	f	\N
394	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:26.387663+07	1	\N	/automation/168	low	\N	\N	f	\N
395	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-04 09:07:26.429457+07	1	\N	/automation/167	low	\N	\N	f	\N
396	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-04 09:07:26.466934+07	1	\N	/automation/166	low	\N	\N	f	\N
2195	24	\N	เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ	rule_deleted	2026-11-30 09:36:33.206745+07	1	\N	/automation/302	low	\N	\N	f	\N
2236	13	4	เข้าสู่ระบบไม่ได้	moved	2026-11-30 16:47:25.963759+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=4	low	\N	\N	f	\N
550	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_created	2026-11-10 13:51:12.667861+07	1	\N	/automation/232	low	\N	\N	f	\N
585	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_created	2026-11-16 08:39:50.917117+07	1	\N	/automation/234	low	\N	\N	f	\N
456	24	\N	POS บริษัท ร่มโพธิ์ จำกัด	app_expiring	2026-11-06 11:38:05.138459+07	\N	เหลือ 4 วัน	/systems	medium	4	4	f	\N
474	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-09 08:05:34.052764+07	\N	เลยกำหนด 3 วัน	/systems	high	4	5	f	\N
601	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:54:02.990805+07	1	\N	/automation/184	low	\N	\N	f	\N
602	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:54:03.0129+07	1	\N	/automation/183	low	\N	\N	f	\N
603	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:54:03.035891+07	1	\N	/automation/182	low	\N	\N	f	\N
604	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:03.067748+07	1	\N	/automation/168	low	\N	\N	f	\N
435	24	\N	POS	app_expiring	2026-11-04 13:35:40.976981+07	\N	เหลือ 6 วัน · บริษัท ร่มโพธิ์ จำกัด	/master-data?tab=system	medium	\N	\N	f	\N
437	24	\N	POS	app_expiring	2026-11-04 13:35:55.029608+07	\N	เหลือ 26 วัน · บริษัท ร่มโพธิ์ จำกัด	/master-data?tab=system	medium	\N	\N	f	\N
444	24	\N	บังคับลากการ์ดทีละคอลัมน์	rule_deleted	2026-11-06 08:10:30.016966+07	1	\N	/automation/200	low	\N	\N	f	\N
446	24	\N	POS	app_expiring	2026-11-06 08:26:18.201338+07	\N	เหลือ 2 วัน · บริษัท ร่มโพธิ์ จำกัด	/systems	medium	\N	\N	f	\N
447	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-06 08:41:10.477991+07	1	\N	/automation/182	low	\N	\N	f	\N
450	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-06 08:41:36.084991+07	1	\N	/automation/182	low	\N	\N	f	\N
452	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-06 08:41:55.070894+07	1	\N	/automation/182	low	\N	\N	f	\N
454	24	\N	POS	app_expiring	2026-11-06 09:43:11.336626+07	\N	เหลือ 0 วัน · บริษัท ครัวบ้านสวน จำกัด	/systems	medium	\N	\N	f	\N
457	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-06 14:57:22.626348+07	1	\N	/automation/166	low	\N	\N	f	\N
458	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-06 14:59:33.865245+07	1	\N	/automation/182	low	\N	\N	f	\N
459	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-06 15:00:30.66791+07	1	\N	/automation/199	low	\N	\N	f	\N
460	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-06 15:00:47.09509+07	1	\N	/automation/199	low	\N	\N	f	\N
461	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-06 15:01:00.842458+07	1	\N	/automation/199	low	\N	\N	f	\N
462	24	\N	เมื่อการ์ดถูกลากไปยัง รอดำเนินการ → ถอดมอบหมาย	rule_created	2026-11-06 15:05:57.052994+07	1	\N	/automation/230	low	\N	\N	f	\N
466	24	\N	เมื่อการ์ดถูกลากไปยัง รอดำเนินการ → ถอดมอบหมาย	rule_deleted	2026-11-06 15:06:16.80794+07	1	\N	/automation/230	low	\N	\N	f	\N
467	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_created	2026-11-06 15:07:54.276042+07	1	\N	/automation/231	low	\N	\N	f	\N
468	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_deleted	2026-11-06 15:08:04.837377+07	1	\N	/automation/231	low	\N	\N	f	\N
469	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-06 15:30:38.374103+07	1	\N	/automation/199	low	\N	\N	f	\N
1726	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	ma_depleted	2026-11-20 10:13:19.652708+07	\N	ใช้ไป 11 / 10 ชม.	/systems?app=4&company=5	high	4	5	f	\N
1737	13	364	ทดสอบ	status_pending	2026-11-23 09:14:05.531358+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2196	24	\N	เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ	rule_created	2026-11-30 09:36:57.912464+07	1	\N	/automation/303	low	\N	\N	f	\N
2237	2	4	เข้าสู่ระบบไม่ได้	moved	2026-11-30 16:47:25.969981+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=4	low	\N	\N	f	\N
2239	24	87	login ไม่ได้.	needs_assignment	2026-11-30 16:47:29.237954+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=87	low	\N	\N	f	\N
2241	13	90	จำรหัสไม่ได้	moved	2026-11-30 16:47:37.009297+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=90	low	\N	\N	f	\N
575	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-12 08:16:34.23572+07	\N	เลยกำหนด 1 วัน	/systems	high	4	5	f	\N
573	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expiring	2026-11-11 15:00:21.860814+07	\N	เหลือ 0 วัน	/systems	medium	4	5	f	\N
564	24	\N	POS บริษัท รสละมุน จำกัด	ma_depleted	2026-11-11 11:47:24.456559+07	\N	ใช้ไป 40 / 40 ชม.	/systems	high	4	6	f	\N
562	29	\N	POS บริษัท รสละมุน จำกัด	ma_depleted	2026-11-11 11:47:24.343437+07	\N	ใช้ไป 40 / 40 ชม.	/boards	high	4	6	f	\N
1738	2	364	ทดสอบ	status_pending	2026-11-23 09:14:05.537285+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
584	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_created	2026-11-16 08:39:38.749624+07	1	\N	/automation/233	low	\N	\N	f	\N
586	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_created	2026-11-16 08:40:01.673847+07	1	\N	/automation/235	low	\N	\N	f	\N
592	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:54:02.722393+07	1	\N	/automation/236	low	\N	\N	f	\N
593	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:02.761974+07	1	\N	/automation/235	low	\N	\N	f	\N
594	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:02.788431+07	1	\N	/automation/234	low	\N	\N	f	\N
595	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:02.820032+07	1	\N	/automation/233	low	\N	\N	f	\N
596	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:54:02.839304+07	1	\N	/automation/232	low	\N	\N	f	\N
597	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:54:02.859465+07	1	\N	/automation/208	low	\N	\N	f	\N
598	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:54:02.881369+07	1	\N	/automation/207	low	\N	\N	f	\N
599	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:54:02.92323+07	1	\N	/automation/204	low	\N	\N	f	\N
600	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:54:02.962892+07	1	\N	/automation/199	low	\N	\N	f	\N
605	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:03.095192+07	1	\N	/automation/167	low	\N	\N	f	\N
606	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:54:03.127353+07	1	\N	/automation/166	low	\N	\N	f	\N
608	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 08:54:03.656313+07	1	\N	/automation/237	low	\N	\N	f	\N
609	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 08:54:03.683836+07	1	\N	/automation/237	low	\N	\N	f	\N
610	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 08:54:03.716505+07	1	\N	/automation/237	low	\N	\N	f	\N
612	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-16 08:54:03.808605+07	1	\N	/automation/238	low	\N	\N	f	\N
613	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-16 08:54:03.903835+07	1	\N	/automation/238	low	\N	\N	f	\N
614	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-16 08:54:03.933834+07	1	\N	/automation/237	low	\N	\N	f	\N
615	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:54:04.009146+07	1	\N	/automation/236	low	\N	\N	f	\N
616	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:04.027128+07	1	\N	/automation/235	low	\N	\N	f	\N
617	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:04.052359+07	1	\N	/automation/234	low	\N	\N	f	\N
618	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:04.084054+07	1	\N	/automation/233	low	\N	\N	f	\N
619	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:54:04.117947+07	1	\N	/automation/232	low	\N	\N	f	\N
620	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:54:04.149238+07	1	\N	/automation/208	low	\N	\N	f	\N
621	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:54:04.178491+07	1	\N	/automation/207	low	\N	\N	f	\N
622	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:54:04.210767+07	1	\N	/automation/204	low	\N	\N	f	\N
1798	13	365	า	completed	2026-11-23 14:36:31.48535+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1800	24	365	า	completed	2026-11-23 14:36:31.501116+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
2197	13	281	l	commented	2026-11-30 15:31:42.576018+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
2238	2	87	login ไม่ได้.	needs_assignment	2026-11-30 16:47:29.230521+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=87	low	\N	\N	f	\N
623	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:54:04.238507+07	1	\N	/automation/199	low	\N	\N	f	\N
624	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:54:04.259898+07	1	\N	/automation/184	low	\N	\N	f	\N
625	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:54:04.286216+07	1	\N	/automation/183	low	\N	\N	f	\N
626	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:54:04.316056+07	1	\N	/automation/182	low	\N	\N	f	\N
627	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:04.346019+07	1	\N	/automation/168	low	\N	\N	f	\N
628	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:04.37886+07	1	\N	/automation/167	low	\N	\N	f	\N
629	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:54:04.410582+07	1	\N	/automation/166	low	\N	\N	f	\N
630	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:54:05.11026+07	1	\N	/automation/236	low	\N	\N	f	\N
631	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:05.147246+07	1	\N	/automation/235	low	\N	\N	f	\N
632	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:05.175221+07	1	\N	/automation/234	low	\N	\N	f	\N
633	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:05.209236+07	1	\N	/automation/233	low	\N	\N	f	\N
634	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:54:05.229353+07	1	\N	/automation/232	low	\N	\N	f	\N
635	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:54:05.254214+07	1	\N	/automation/208	low	\N	\N	f	\N
636	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:54:05.285354+07	1	\N	/automation/207	low	\N	\N	f	\N
637	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:54:05.308025+07	1	\N	/automation/204	low	\N	\N	f	\N
638	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:54:05.336164+07	1	\N	/automation/199	low	\N	\N	f	\N
639	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:54:05.368211+07	1	\N	/automation/184	low	\N	\N	f	\N
645	24	\N	E2E R1: comment -> priority	rule_created	2026-11-16 08:54:05.706384+07	1	\N	/automation/239	low	\N	\N	f	\N
660	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-16 08:54:06.420208+07	1	\N	/automation/240	low	\N	\N	f	\N
661	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-16 08:54:06.451176+07	1	\N	/automation/241	low	\N	\N	f	\N
662	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-16 08:54:06.483798+07	1	\N	/automation/242	low	\N	\N	f	\N
663	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-16 08:54:06.504114+07	1	\N	/automation/243	low	\N	\N	f	\N
664	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-16 08:54:06.529481+07	1	\N	/automation/244	low	\N	\N	f	\N
665	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:54:06.626818+07	1	\N	/automation/236	low	\N	\N	f	\N
666	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:06.653046+07	1	\N	/automation/235	low	\N	\N	f	\N
667	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:06.684693+07	1	\N	/automation/234	low	\N	\N	f	\N
668	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:54:06.707965+07	1	\N	/automation/233	low	\N	\N	f	\N
669	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:54:06.730967+07	1	\N	/automation/232	low	\N	\N	f	\N
670	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:54:06.749603+07	1	\N	/automation/208	low	\N	\N	f	\N
671	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:54:06.773899+07	1	\N	/automation/207	low	\N	\N	f	\N
672	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:54:06.805453+07	1	\N	/automation/204	low	\N	\N	f	\N
673	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:54:06.834783+07	1	\N	/automation/199	low	\N	\N	f	\N
674	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:54:06.867905+07	1	\N	/automation/184	low	\N	\N	f	\N
675	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:54:06.898596+07	1	\N	/automation/183	low	\N	\N	f	\N
676	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:54:06.928118+07	1	\N	/automation/182	low	\N	\N	f	\N
677	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:06.960227+07	1	\N	/automation/168	low	\N	\N	f	\N
678	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:54:06.993204+07	1	\N	/automation/167	low	\N	\N	f	\N
679	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:54:07.011455+07	1	\N	/automation/166	low	\N	\N	f	\N
680	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:58:11.468706+07	1	\N	/automation/236	low	\N	\N	f	\N
681	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:11.505418+07	1	\N	/automation/235	low	\N	\N	f	\N
682	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:11.535051+07	1	\N	/automation/234	low	\N	\N	f	\N
683	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:11.561264+07	1	\N	/automation/233	low	\N	\N	f	\N
684	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:58:11.58673+07	1	\N	/automation/232	low	\N	\N	f	\N
685	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:58:11.627179+07	1	\N	/automation/208	low	\N	\N	f	\N
686	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:58:11.65598+07	1	\N	/automation/207	low	\N	\N	f	\N
687	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:58:11.680262+07	1	\N	/automation/204	low	\N	\N	f	\N
688	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:58:11.720003+07	1	\N	/automation/199	low	\N	\N	f	\N
689	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:58:11.748305+07	1	\N	/automation/184	low	\N	\N	f	\N
690	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:58:11.7792+07	1	\N	/automation/183	low	\N	\N	f	\N
691	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:58:11.809534+07	1	\N	/automation/182	low	\N	\N	f	\N
692	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:11.856149+07	1	\N	/automation/168	low	\N	\N	f	\N
693	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:11.88769+07	1	\N	/automation/167	low	\N	\N	f	\N
694	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:58:11.919588+07	1	\N	/automation/166	low	\N	\N	f	\N
695	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-16 08:58:12.616138+07	1	\N	/automation/245	low	\N	\N	f	\N
697	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 08:58:12.720695+07	1	\N	/automation/245	low	\N	\N	f	\N
698	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 08:58:12.748124+07	1	\N	/automation/245	low	\N	\N	f	\N
700	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-16 08:58:12.842702+07	1	\N	/automation/246	low	\N	\N	f	\N
701	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-16 08:58:12.964102+07	1	\N	/automation/246	low	\N	\N	f	\N
702	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-16 08:58:12.992695+07	1	\N	/automation/245	low	\N	\N	f	\N
703	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:58:13.070453+07	1	\N	/automation/236	low	\N	\N	f	\N
704	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:13.101373+07	1	\N	/automation/235	low	\N	\N	f	\N
705	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:13.131857+07	1	\N	/automation/234	low	\N	\N	f	\N
706	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:13.164784+07	1	\N	/automation/233	low	\N	\N	f	\N
707	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:58:13.194402+07	1	\N	/automation/232	low	\N	\N	f	\N
708	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:58:13.223266+07	1	\N	/automation/208	low	\N	\N	f	\N
709	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:58:13.253176+07	1	\N	/automation/207	low	\N	\N	f	\N
710	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:58:13.286498+07	1	\N	/automation/204	low	\N	\N	f	\N
711	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:58:13.318798+07	1	\N	/automation/199	low	\N	\N	f	\N
712	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:58:13.338739+07	1	\N	/automation/184	low	\N	\N	f	\N
713	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:58:13.358972+07	1	\N	/automation/183	low	\N	\N	f	\N
765	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:16.035156+07	1	\N	/automation/168	low	\N	\N	f	\N
714	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:58:13.392651+07	1	\N	/automation/182	low	\N	\N	f	\N
715	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:13.412152+07	1	\N	/automation/168	low	\N	\N	f	\N
716	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:13.444713+07	1	\N	/automation/167	low	\N	\N	f	\N
717	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:58:13.476331+07	1	\N	/automation/166	low	\N	\N	f	\N
718	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:58:14.17425+07	1	\N	/automation/236	low	\N	\N	f	\N
719	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:14.217939+07	1	\N	/automation/235	low	\N	\N	f	\N
720	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:14.241685+07	1	\N	/automation/234	low	\N	\N	f	\N
721	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:14.273831+07	1	\N	/automation/233	low	\N	\N	f	\N
722	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:58:14.300212+07	1	\N	/automation/232	low	\N	\N	f	\N
723	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:58:14.322361+07	1	\N	/automation/208	low	\N	\N	f	\N
724	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:58:14.347033+07	1	\N	/automation/207	low	\N	\N	f	\N
729	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:58:14.504425+07	1	\N	/automation/182	low	\N	\N	f	\N
730	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:14.536347+07	1	\N	/automation/168	low	\N	\N	f	\N
731	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:14.567488+07	1	\N	/automation/167	low	\N	\N	f	\N
732	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:58:14.597866+07	1	\N	/automation/166	low	\N	\N	f	\N
733	24	\N	E2E R1: comment -> priority	rule_created	2026-11-16 08:58:14.741954+07	1	\N	/automation/247	low	\N	\N	f	\N
736	24	\N	E2E R2: created -> add label	rule_created	2026-11-16 08:58:14.865866+07	1	\N	/automation/248	low	\N	\N	f	\N
738	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-16 08:58:14.954815+07	1	\N	/automation/249	low	\N	\N	f	\N
740	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-16 08:58:15.051069+07	1	\N	/automation/250	low	\N	\N	f	\N
743	24	\N	E2E R5: created -> lock	rule_created	2026-11-16 08:58:15.212425+07	1	\N	/automation/251	low	\N	\N	f	\N
745	24	\N	E2E R6: attachment -> category	rule_created	2026-11-16 08:58:15.31547+07	1	\N	/automation/252	low	\N	\N	f	\N
747	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-16 08:58:15.452922+07	1	\N	/automation/247	low	\N	\N	f	\N
748	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-16 08:58:15.484323+07	1	\N	/automation/248	low	\N	\N	f	\N
749	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-16 08:58:15.518253+07	1	\N	/automation/249	low	\N	\N	f	\N
750	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-16 08:58:15.545609+07	1	\N	/automation/250	low	\N	\N	f	\N
751	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-16 08:58:15.565292+07	1	\N	/automation/251	low	\N	\N	f	\N
752	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-16 08:58:15.590315+07	1	\N	/automation/252	low	\N	\N	f	\N
753	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 08:58:15.664514+07	1	\N	/automation/236	low	\N	\N	f	\N
754	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:15.687918+07	1	\N	/automation/235	low	\N	\N	f	\N
755	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:15.714796+07	1	\N	/automation/234	low	\N	\N	f	\N
756	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 08:58:15.736571+07	1	\N	/automation/233	low	\N	\N	f	\N
757	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 08:58:15.760211+07	1	\N	/automation/232	low	\N	\N	f	\N
758	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 08:58:15.789888+07	1	\N	/automation/208	low	\N	\N	f	\N
759	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 08:58:15.823546+07	1	\N	/automation/207	low	\N	\N	f	\N
760	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 08:58:15.875568+07	1	\N	/automation/204	low	\N	\N	f	\N
761	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 08:58:15.907174+07	1	\N	/automation/199	low	\N	\N	f	\N
762	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 08:58:15.946123+07	1	\N	/automation/184	low	\N	\N	f	\N
763	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 08:58:15.979262+07	1	\N	/automation/183	low	\N	\N	f	\N
764	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 08:58:16.011547+07	1	\N	/automation/182	low	\N	\N	f	\N
766	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 08:58:16.059116+07	1	\N	/automation/167	low	\N	\N	f	\N
767	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 08:58:16.084668+07	1	\N	/automation/166	low	\N	\N	f	\N
1728	24	363	s	created	2026-11-20 16:35:17.667214+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=363	medium	\N	\N	f	\N
1729	1	363	s	created	2026-11-20 16:35:17.674284+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=363	medium	\N	\N	f	\N
1730	13	363	s	assigned	2026-11-20 16:35:17.707567+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=363	medium	\N	\N	f	\N
1739	13	364	ทดสอบ	in_progress	2026-11-23 09:14:47.519917+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
2198	29	281	l	commented	2026-11-30 15:31:42.583915+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
2240	24	85	าา	needs_assignment	2026-11-30 16:47:32.234958+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=85	low	\N	\N	f	\N
2242	2	90	จำรหัสไม่ได้	moved	2026-11-30 16:47:37.015142+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=90	low	\N	\N	f	\N
1801	24	366	q	created	2026-11-23 16:46:24.168958+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=366	medium	\N	\N	f	\N
1803	13	366	q	assigned	2026-11-23 16:46:24.229636+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=366	medium	\N	\N	f	\N
1804	24	367	ไ	created	2026-11-23 16:46:37.657932+07	2	error	/boards?issue=367	medium	\N	\N	f	\N
1807	1	368	v	created	2026-11-23 16:47:10.419591+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=368	medium	\N	\N	f	\N
2199	13	281	l	edited	2026-11-30 15:31:47.864857+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
2243	2	29	เทส	needs_assignment	2026-11-30 16:49:01.553178+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=29	medium	\N	\N	f	\N
910	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:00:24.610594+07	1	\N	/automation/236	low	\N	\N	f	\N
1040	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:10:17.958728+07	1	\N	/automation/207	low	\N	\N	f	\N
911	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:24.652381+07	1	\N	/automation/235	low	\N	\N	f	\N
912	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:24.691411+07	1	\N	/automation/234	low	\N	\N	f	\N
913	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:24.716449+07	1	\N	/automation/233	low	\N	\N	f	\N
914	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:00:24.74132+07	1	\N	/automation/232	low	\N	\N	f	\N
915	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:00:24.767843+07	1	\N	/automation/208	low	\N	\N	f	\N
916	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:00:24.792016+07	1	\N	/automation/207	low	\N	\N	f	\N
917	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:00:24.816698+07	1	\N	/automation/204	low	\N	\N	f	\N
918	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:00:24.847817+07	1	\N	/automation/199	low	\N	\N	f	\N
919	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:00:24.876376+07	1	\N	/automation/184	low	\N	\N	f	\N
920	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:00:24.909582+07	1	\N	/automation/183	low	\N	\N	f	\N
921	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:00:24.938525+07	1	\N	/automation/182	low	\N	\N	f	\N
922	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:24.979269+07	1	\N	/automation/168	low	\N	\N	f	\N
923	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:25.019019+07	1	\N	/automation/167	low	\N	\N	f	\N
924	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:00:25.046576+07	1	\N	/automation/166	low	\N	\N	f	\N
925	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-16 09:00:25.902592+07	1	\N	/automation/253	low	\N	\N	f	\N
926	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:00:25.983272+07	1	\N	/automation/253	low	\N	\N	f	\N
927	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:00:26.021901+07	1	\N	/automation/253	low	\N	\N	f	\N
928	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:00:26.051866+07	1	\N	/automation/253	low	\N	\N	f	\N
930	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-16 09:00:26.167793+07	1	\N	/automation/254	low	\N	\N	f	\N
931	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-16 09:00:26.316242+07	1	\N	/automation/254	low	\N	\N	f	\N
932	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-16 09:00:26.335406+07	1	\N	/automation/253	low	\N	\N	f	\N
933	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:00:26.401882+07	1	\N	/automation/236	low	\N	\N	f	\N
934	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:26.440097+07	1	\N	/automation/235	low	\N	\N	f	\N
935	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:26.486112+07	1	\N	/automation/234	low	\N	\N	f	\N
936	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:26.532799+07	1	\N	/automation/233	low	\N	\N	f	\N
937	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:00:26.561974+07	1	\N	/automation/232	low	\N	\N	f	\N
938	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:00:26.580952+07	1	\N	/automation/208	low	\N	\N	f	\N
939	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:00:26.602349+07	1	\N	/automation/207	low	\N	\N	f	\N
940	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:00:26.632932+07	1	\N	/automation/204	low	\N	\N	f	\N
941	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:00:26.653304+07	1	\N	/automation/199	low	\N	\N	f	\N
942	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:00:26.674094+07	1	\N	/automation/184	low	\N	\N	f	\N
943	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:00:26.7108+07	1	\N	/automation/183	low	\N	\N	f	\N
944	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:00:26.740347+07	1	\N	/automation/182	low	\N	\N	f	\N
945	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:26.773081+07	1	\N	/automation/168	low	\N	\N	f	\N
946	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:26.803532+07	1	\N	/automation/167	low	\N	\N	f	\N
947	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:00:26.834239+07	1	\N	/automation/166	low	\N	\N	f	\N
948	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:00:27.830248+07	1	\N	/automation/236	low	\N	\N	f	\N
949	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:27.879207+07	1	\N	/automation/235	low	\N	\N	f	\N
950	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:27.916347+07	1	\N	/automation/234	low	\N	\N	f	\N
951	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:27.947259+07	1	\N	/automation/233	low	\N	\N	f	\N
952	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:00:27.979259+07	1	\N	/automation/232	low	\N	\N	f	\N
953	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:00:28.00816+07	1	\N	/automation/208	low	\N	\N	f	\N
954	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:00:28.037563+07	1	\N	/automation/207	low	\N	\N	f	\N
955	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:00:28.073278+07	1	\N	/automation/204	low	\N	\N	f	\N
956	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:00:28.113466+07	1	\N	/automation/199	low	\N	\N	f	\N
957	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:00:28.142388+07	1	\N	/automation/184	low	\N	\N	f	\N
958	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:00:28.173526+07	1	\N	/automation/183	low	\N	\N	f	\N
959	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:00:28.205722+07	1	\N	/automation/182	low	\N	\N	f	\N
960	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:28.238405+07	1	\N	/automation/168	low	\N	\N	f	\N
961	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:28.261984+07	1	\N	/automation/167	low	\N	\N	f	\N
962	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:00:28.300363+07	1	\N	/automation/166	low	\N	\N	f	\N
975	24	\N	E2E R6: attachment -> category	rule_created	2026-11-16 09:00:29.159173+07	1	\N	/automation/260	low	\N	\N	f	\N
977	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-16 09:00:29.341365+07	1	\N	/automation/255	low	\N	\N	f	\N
978	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-16 09:00:29.372106+07	1	\N	/automation/256	low	\N	\N	f	\N
979	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-16 09:00:29.403169+07	1	\N	/automation/257	low	\N	\N	f	\N
980	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-16 09:00:29.432494+07	1	\N	/automation/258	low	\N	\N	f	\N
981	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-16 09:00:29.4629+07	1	\N	/automation/259	low	\N	\N	f	\N
982	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-16 09:00:29.497481+07	1	\N	/automation/260	low	\N	\N	f	\N
983	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:00:29.58392+07	1	\N	/automation/236	low	\N	\N	f	\N
984	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:29.607923+07	1	\N	/automation/235	low	\N	\N	f	\N
985	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:29.633894+07	1	\N	/automation/234	low	\N	\N	f	\N
986	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:00:29.662851+07	1	\N	/automation/233	low	\N	\N	f	\N
987	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:00:29.693737+07	1	\N	/automation/232	low	\N	\N	f	\N
988	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:00:29.716438+07	1	\N	/automation/208	low	\N	\N	f	\N
989	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:00:29.742657+07	1	\N	/automation/207	low	\N	\N	f	\N
990	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:00:29.770944+07	1	\N	/automation/204	low	\N	\N	f	\N
991	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:00:29.809261+07	1	\N	/automation/199	low	\N	\N	f	\N
992	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:00:29.835099+07	1	\N	/automation/184	low	\N	\N	f	\N
993	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:00:29.867467+07	1	\N	/automation/183	low	\N	\N	f	\N
994	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:00:29.901459+07	1	\N	/automation/182	low	\N	\N	f	\N
995	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:29.932102+07	1	\N	/automation/168	low	\N	\N	f	\N
1115	24	318	ฟ	created	2026-11-16 09:12:38.966473+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=318	medium	\N	\N	f	\N
996	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:00:29.975389+07	1	\N	/automation/167	low	\N	\N	f	\N
997	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:00:30.009955+07	1	\N	/automation/166	low	\N	\N	f	\N
1011	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:10:15.15791+07	1	\N	/automation/236	low	\N	\N	f	\N
1012	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:15.226846+07	1	\N	/automation/235	low	\N	\N	f	\N
1013	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:15.28996+07	1	\N	/automation/234	low	\N	\N	f	\N
1093	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:10:21.630163+07	1	\N	/automation/184	low	\N	\N	f	\N
1094	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:10:21.680228+07	1	\N	/automation/183	low	\N	\N	f	\N
1095	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:10:21.725214+07	1	\N	/automation/182	low	\N	\N	f	\N
1096	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:21.760658+07	1	\N	/automation/168	low	\N	\N	f	\N
1097	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:21.797666+07	1	\N	/automation/167	low	\N	\N	f	\N
1098	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:10:21.84938+07	1	\N	/automation/166	low	\N	\N	f	\N
1014	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:15.349628+07	1	\N	/automation/233	low	\N	\N	f	\N
1015	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:10:15.394401+07	1	\N	/automation/232	low	\N	\N	f	\N
1017	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:10:15.490955+07	1	\N	/automation/207	low	\N	\N	f	\N
1018	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:10:15.560983+07	1	\N	/automation/204	low	\N	\N	f	\N
1019	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:10:15.613832+07	1	\N	/automation/199	low	\N	\N	f	\N
1020	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:10:15.660296+07	1	\N	/automation/184	low	\N	\N	f	\N
1021	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:10:15.707164+07	1	\N	/automation/183	low	\N	\N	f	\N
1022	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:10:15.751202+07	1	\N	/automation/182	low	\N	\N	f	\N
1023	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:15.797663+07	1	\N	/automation/168	low	\N	\N	f	\N
1024	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:15.834485+07	1	\N	/automation/167	low	\N	\N	f	\N
1025	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:10:15.875753+07	1	\N	/automation/166	low	\N	\N	f	\N
1026	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-16 09:10:17.053715+07	1	\N	/automation/261	low	\N	\N	f	\N
1027	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:10:17.170922+07	1	\N	/automation/261	low	\N	\N	f	\N
1028	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:10:17.209437+07	1	\N	/automation/261	low	\N	\N	f	\N
1029	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:10:17.249551+07	1	\N	/automation/261	low	\N	\N	f	\N
1031	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-16 09:10:17.410703+07	1	\N	/automation/262	low	\N	\N	f	\N
1032	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-16 09:10:17.578292+07	1	\N	/automation/262	low	\N	\N	f	\N
1033	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-16 09:10:17.610947+07	1	\N	/automation/261	low	\N	\N	f	\N
1034	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:10:17.71411+07	1	\N	/automation/236	low	\N	\N	f	\N
1035	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:17.762384+07	1	\N	/automation/235	low	\N	\N	f	\N
1036	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:17.798298+07	1	\N	/automation/234	low	\N	\N	f	\N
1037	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:17.837565+07	1	\N	/automation/233	low	\N	\N	f	\N
1038	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:10:17.868424+07	1	\N	/automation/232	low	\N	\N	f	\N
1039	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:10:17.920099+07	1	\N	/automation/208	low	\N	\N	f	\N
183	24	234	error	moved	2026-10-29 11:15:20.367244+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
1041	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:10:17.997618+07	1	\N	/automation/204	low	\N	\N	f	\N
1042	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:10:18.04085+07	1	\N	/automation/199	low	\N	\N	f	\N
1043	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:10:18.087181+07	1	\N	/automation/184	low	\N	\N	f	\N
1044	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:10:18.119131+07	1	\N	/automation/183	low	\N	\N	f	\N
1045	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:10:18.16201+07	1	\N	/automation/182	low	\N	\N	f	\N
1046	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:18.190344+07	1	\N	/automation/168	low	\N	\N	f	\N
1047	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:18.223808+07	1	\N	/automation/167	low	\N	\N	f	\N
1048	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:10:18.252368+07	1	\N	/automation/166	low	\N	\N	f	\N
1049	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:10:19.400789+07	1	\N	/automation/236	low	\N	\N	f	\N
1052	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:19.543592+07	1	\N	/automation/233	low	\N	\N	f	\N
1053	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:10:19.588161+07	1	\N	/automation/232	low	\N	\N	f	\N
1055	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:10:19.666999+07	1	\N	/automation/207	low	\N	\N	f	\N
1056	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:10:19.711742+07	1	\N	/automation/204	low	\N	\N	f	\N
1057	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:10:19.738936+07	1	\N	/automation/199	low	\N	\N	f	\N
1058	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:10:19.769003+07	1	\N	/automation/184	low	\N	\N	f	\N
1059	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:10:19.806491+07	1	\N	/automation/183	low	\N	\N	f	\N
1060	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:10:19.840133+07	1	\N	/automation/182	low	\N	\N	f	\N
1061	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:19.877793+07	1	\N	/automation/168	low	\N	\N	f	\N
1062	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:10:19.906586+07	1	\N	/automation/167	low	\N	\N	f	\N
1063	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:10:19.937369+07	1	\N	/automation/166	low	\N	\N	f	\N
1064	24	\N	E2E R1: comment -> priority	rule_created	2026-11-16 09:10:20.080015+07	1	\N	/automation/263	low	\N	\N	f	\N
1067	24	\N	E2E R2: created -> add label	rule_created	2026-11-16 09:10:20.220649+07	1	\N	/automation/264	low	\N	\N	f	\N
1069	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-16 09:10:20.373905+07	1	\N	/automation/265	low	\N	\N	f	\N
1071	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-16 09:10:20.540311+07	1	\N	/automation/266	low	\N	\N	f	\N
1074	24	\N	E2E R5: created -> lock	rule_created	2026-11-16 09:10:20.72966+07	1	\N	/automation/267	low	\N	\N	f	\N
1076	24	\N	E2E R6: attachment -> category	rule_created	2026-11-16 09:10:20.838072+07	1	\N	/automation/268	low	\N	\N	f	\N
1078	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-16 09:10:21.021101+07	1	\N	/automation/263	low	\N	\N	f	\N
1079	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-16 09:10:21.049584+07	1	\N	/automation/264	low	\N	\N	f	\N
1080	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-16 09:10:21.08066+07	1	\N	/automation/265	low	\N	\N	f	\N
1081	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-16 09:10:21.112798+07	1	\N	/automation/266	low	\N	\N	f	\N
1082	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-16 09:10:21.144184+07	1	\N	/automation/267	low	\N	\N	f	\N
1083	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-16 09:10:21.172859+07	1	\N	/automation/268	low	\N	\N	f	\N
1084	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:10:21.26714+07	1	\N	/automation/236	low	\N	\N	f	\N
1085	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:21.299684+07	1	\N	/automation/235	low	\N	\N	f	\N
1086	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:21.345837+07	1	\N	/automation/234	low	\N	\N	f	\N
1087	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:10:21.379883+07	1	\N	/automation/233	low	\N	\N	f	\N
1088	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:10:21.424396+07	1	\N	/automation/232	low	\N	\N	f	\N
1089	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:10:21.46958+07	1	\N	/automation/208	low	\N	\N	f	\N
1090	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:10:21.5+07	1	\N	/automation/207	low	\N	\N	f	\N
1091	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:10:21.532176+07	1	\N	/automation/204	low	\N	\N	f	\N
1092	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:10:21.585495+07	1	\N	/automation/199	low	\N	\N	f	\N
1122	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:59:13.718389+07	1	\N	/automation/236	low	\N	\N	f	\N
1123	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:13.771527+07	1	\N	/automation/235	low	\N	\N	f	\N
1124	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:13.800573+07	1	\N	/automation/234	low	\N	\N	f	\N
1125	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:13.82932+07	1	\N	/automation/233	low	\N	\N	f	\N
1126	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:59:13.859662+07	1	\N	/automation/232	low	\N	\N	f	\N
1127	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:59:13.888222+07	1	\N	/automation/208	low	\N	\N	f	\N
1128	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:59:13.921526+07	1	\N	/automation/207	low	\N	\N	f	\N
1129	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:59:13.962974+07	1	\N	/automation/204	low	\N	\N	f	\N
1130	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:59:13.993296+07	1	\N	/automation/199	low	\N	\N	f	\N
1131	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:59:14.020608+07	1	\N	/automation/184	low	\N	\N	f	\N
1132	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:59:14.060121+07	1	\N	/automation/183	low	\N	\N	f	\N
1133	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:59:14.086123+07	1	\N	/automation/182	low	\N	\N	f	\N
1134	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:14.117653+07	1	\N	/automation/168	low	\N	\N	f	\N
1135	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:14.147441+07	1	\N	/automation/167	low	\N	\N	f	\N
1136	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:59:14.169994+07	1	\N	/automation/166	low	\N	\N	f	\N
1137	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-16 09:59:14.94676+07	1	\N	/automation/269	low	\N	\N	f	\N
1138	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:59:15.023373+07	1	\N	/automation/269	low	\N	\N	f	\N
1139	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:59:15.056027+07	1	\N	/automation/269	low	\N	\N	f	\N
1140	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 09:59:15.086649+07	1	\N	/automation/269	low	\N	\N	f	\N
1142	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-16 09:59:15.196906+07	1	\N	/automation/270	low	\N	\N	f	\N
1143	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-16 09:59:15.331849+07	1	\N	/automation/270	low	\N	\N	f	\N
1144	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-16 09:59:15.362431+07	1	\N	/automation/269	low	\N	\N	f	\N
1145	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:59:15.422427+07	1	\N	/automation/236	low	\N	\N	f	\N
1146	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:15.45312+07	1	\N	/automation/235	low	\N	\N	f	\N
1147	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:15.485098+07	1	\N	/automation/234	low	\N	\N	f	\N
1148	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:15.517172+07	1	\N	/automation/233	low	\N	\N	f	\N
1149	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:59:15.545221+07	1	\N	/automation/232	low	\N	\N	f	\N
1150	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:59:15.579211+07	1	\N	/automation/208	low	\N	\N	f	\N
1151	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:59:15.610555+07	1	\N	/automation/207	low	\N	\N	f	\N
1152	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:59:15.63009+07	1	\N	/automation/204	low	\N	\N	f	\N
1153	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:59:15.654533+07	1	\N	/automation/199	low	\N	\N	f	\N
1154	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:59:15.677774+07	1	\N	/automation/184	low	\N	\N	f	\N
1155	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:59:15.698142+07	1	\N	/automation/183	low	\N	\N	f	\N
1156	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:59:15.72127+07	1	\N	/automation/182	low	\N	\N	f	\N
1157	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:15.754508+07	1	\N	/automation/168	low	\N	\N	f	\N
1158	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:15.784906+07	1	\N	/automation/167	low	\N	\N	f	\N
1159	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:59:15.814462+07	1	\N	/automation/166	low	\N	\N	f	\N
1160	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:59:16.681416+07	1	\N	/automation/236	low	\N	\N	f	\N
1161	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:16.710566+07	1	\N	/automation/235	low	\N	\N	f	\N
1162	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:16.73663+07	1	\N	/automation/234	low	\N	\N	f	\N
1163	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:16.772402+07	1	\N	/automation/233	low	\N	\N	f	\N
1164	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 09:59:16.802957+07	1	\N	/automation/232	low	\N	\N	f	\N
1165	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:59:16.828698+07	1	\N	/automation/208	low	\N	\N	f	\N
1166	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:59:16.86641+07	1	\N	/automation/207	low	\N	\N	f	\N
1167	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:59:16.902467+07	1	\N	/automation/204	low	\N	\N	f	\N
1168	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:59:16.949676+07	1	\N	/automation/199	low	\N	\N	f	\N
1169	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:59:16.995659+07	1	\N	/automation/184	low	\N	\N	f	\N
1170	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:59:17.028607+07	1	\N	/automation/183	low	\N	\N	f	\N
1171	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:59:17.066647+07	1	\N	/automation/182	low	\N	\N	f	\N
1172	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:17.091396+07	1	\N	/automation/168	low	\N	\N	f	\N
1173	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:17.116674+07	1	\N	/automation/167	low	\N	\N	f	\N
1174	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:59:17.1433+07	1	\N	/automation/166	low	\N	\N	f	\N
1175	24	\N	E2E R1: comment -> priority	rule_created	2026-11-16 09:59:17.301593+07	1	\N	/automation/271	low	\N	\N	f	\N
1178	24	\N	E2E R2: created -> add label	rule_created	2026-11-16 09:59:17.439982+07	1	\N	/automation/272	low	\N	\N	f	\N
1180	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-16 09:59:17.531064+07	1	\N	/automation/273	low	\N	\N	f	\N
1182	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-16 09:59:17.62405+07	1	\N	/automation/274	low	\N	\N	f	\N
1185	24	\N	E2E R5: created -> lock	rule_created	2026-11-16 09:59:17.782537+07	1	\N	/automation/275	low	\N	\N	f	\N
1187	24	\N	E2E R6: attachment -> category	rule_created	2026-11-16 09:59:17.895425+07	1	\N	/automation/276	low	\N	\N	f	\N
1189	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-16 09:59:18.04137+07	1	\N	/automation/271	low	\N	\N	f	\N
1190	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-16 09:59:18.07378+07	1	\N	/automation/272	low	\N	\N	f	\N
1191	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-16 09:59:18.101575+07	1	\N	/automation/273	low	\N	\N	f	\N
1192	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-16 09:59:18.134321+07	1	\N	/automation/274	low	\N	\N	f	\N
1193	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-16 09:59:18.162743+07	1	\N	/automation/275	low	\N	\N	f	\N
1194	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-16 09:59:18.196963+07	1	\N	/automation/276	low	\N	\N	f	\N
1195	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 09:59:18.280616+07	1	\N	/automation/236	low	\N	\N	f	\N
1196	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:18.30742+07	1	\N	/automation/235	low	\N	\N	f	\N
1197	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 09:59:18.345056+07	1	\N	/automation/234	low	\N	\N	f	\N
1200	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 09:59:18.438602+07	1	\N	/automation/208	low	\N	\N	f	\N
1201	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 09:59:18.466794+07	1	\N	/automation/207	low	\N	\N	f	\N
1202	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 09:59:18.494333+07	1	\N	/automation/204	low	\N	\N	f	\N
1203	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 09:59:18.525584+07	1	\N	/automation/199	low	\N	\N	f	\N
1204	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 09:59:18.559871+07	1	\N	/automation/184	low	\N	\N	f	\N
1205	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 09:59:18.594168+07	1	\N	/automation/183	low	\N	\N	f	\N
1206	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 09:59:18.622327+07	1	\N	/automation/182	low	\N	\N	f	\N
1207	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:18.650743+07	1	\N	/automation/168	low	\N	\N	f	\N
1208	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 09:59:18.682084+07	1	\N	/automation/167	low	\N	\N	f	\N
1209	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 09:59:18.715429+07	1	\N	/automation/166	low	\N	\N	f	\N
1230	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:23:40.825394+07	1	\N	/automation/236	low	\N	\N	f	\N
1231	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:40.867484+07	1	\N	/automation/235	low	\N	\N	f	\N
1232	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:40.895259+07	1	\N	/automation/234	low	\N	\N	f	\N
1233	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:40.923104+07	1	\N	/automation/233	low	\N	\N	f	\N
1234	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 10:23:40.944407+07	1	\N	/automation/232	low	\N	\N	f	\N
1235	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 10:23:40.969335+07	1	\N	/automation/208	low	\N	\N	f	\N
1236	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 10:23:41.000948+07	1	\N	/automation/207	low	\N	\N	f	\N
1237	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 10:23:41.036762+07	1	\N	/automation/204	low	\N	\N	f	\N
1238	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 10:23:41.066069+07	1	\N	/automation/199	low	\N	\N	f	\N
1239	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 10:23:41.099325+07	1	\N	/automation/184	low	\N	\N	f	\N
1240	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 10:23:41.12817+07	1	\N	/automation/183	low	\N	\N	f	\N
1241	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 10:23:41.146759+07	1	\N	/automation/182	low	\N	\N	f	\N
1242	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:41.174622+07	1	\N	/automation/168	low	\N	\N	f	\N
1243	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:41.192902+07	1	\N	/automation/167	low	\N	\N	f	\N
1244	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 10:23:41.222727+07	1	\N	/automation/166	low	\N	\N	f	\N
1245	24	\N	เมื่อมีการ์ดใหม่ → ตั้งความสำคัญ	rule_created	2026-11-16 10:23:42.083002+07	1	\N	/automation/277	low	\N	\N	f	\N
1246	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 10:23:42.145498+07	1	\N	/automation/277	low	\N	\N	f	\N
1247	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 10:23:42.171363+07	1	\N	/automation/277	low	\N	\N	f	\N
1248	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_updated	2026-11-16 10:23:42.201982+07	1	\N	/automation/277	low	\N	\N	f	\N
1250	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_created	2026-11-16 10:23:42.301082+07	1	\N	/automation/278	low	\N	\N	f	\N
1251	24	\N	เมื่อย้ายการ์ด → เปลี่ยนหมวดหมู่	rule_deleted	2026-11-16 10:23:42.406724+07	1	\N	/automation/278	low	\N	\N	f	\N
1252	24	\N	กฎทดสอบ (แก้ไขแล้ว)	rule_deleted	2026-11-16 10:23:42.424874+07	1	\N	/automation/277	low	\N	\N	f	\N
1253	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:23:42.496312+07	1	\N	/automation/236	low	\N	\N	f	\N
1254	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:42.519735+07	1	\N	/automation/235	low	\N	\N	f	\N
1255	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:42.543077+07	1	\N	/automation/234	low	\N	\N	f	\N
1256	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:42.572945+07	1	\N	/automation/233	low	\N	\N	f	\N
1257	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 10:23:42.592296+07	1	\N	/automation/232	low	\N	\N	f	\N
1258	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 10:23:42.616356+07	1	\N	/automation/208	low	\N	\N	f	\N
1259	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 10:23:42.652503+07	1	\N	/automation/207	low	\N	\N	f	\N
1260	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 10:23:42.677891+07	1	\N	/automation/204	low	\N	\N	f	\N
185	24	234	error	moved	2026-10-29 11:15:22.833326+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
1261	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 10:23:42.709974+07	1	\N	/automation/199	low	\N	\N	f	\N
1262	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 10:23:42.729812+07	1	\N	/automation/184	low	\N	\N	f	\N
1263	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 10:23:42.758036+07	1	\N	/automation/183	low	\N	\N	f	\N
1264	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 10:23:42.79005+07	1	\N	/automation/182	low	\N	\N	f	\N
1265	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:42.818779+07	1	\N	/automation/168	low	\N	\N	f	\N
1266	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:42.849498+07	1	\N	/automation/167	low	\N	\N	f	\N
1267	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 10:23:42.882253+07	1	\N	/automation/166	low	\N	\N	f	\N
1268	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:23:43.646264+07	1	\N	/automation/236	low	\N	\N	f	\N
1269	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:43.673754+07	1	\N	/automation/235	low	\N	\N	f	\N
1270	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:43.69899+07	1	\N	/automation/234	low	\N	\N	f	\N
1271	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:43.732417+07	1	\N	/automation/233	low	\N	\N	f	\N
1272	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 10:23:43.761495+07	1	\N	/automation/232	low	\N	\N	f	\N
1273	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 10:23:43.794132+07	1	\N	/automation/208	low	\N	\N	f	\N
1274	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 10:23:43.824939+07	1	\N	/automation/207	low	\N	\N	f	\N
1275	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 10:23:43.854749+07	1	\N	/automation/204	low	\N	\N	f	\N
1276	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 10:23:43.890501+07	1	\N	/automation/199	low	\N	\N	f	\N
1277	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 10:23:43.918401+07	1	\N	/automation/184	low	\N	\N	f	\N
1278	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 10:23:43.951829+07	1	\N	/automation/183	low	\N	\N	f	\N
1279	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 10:23:43.987405+07	1	\N	/automation/182	low	\N	\N	f	\N
1280	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:44.010224+07	1	\N	/automation/168	low	\N	\N	f	\N
1281	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:44.027311+07	1	\N	/automation/167	low	\N	\N	f	\N
1282	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 10:23:44.057226+07	1	\N	/automation/166	low	\N	\N	f	\N
1283	24	\N	E2E R1: comment -> priority	rule_created	2026-11-16 10:23:44.2092+07	1	\N	/automation/279	low	\N	\N	f	\N
1286	24	\N	E2E R2: created -> add label	rule_created	2026-11-16 10:23:44.339735+07	1	\N	/automation/280	low	\N	\N	f	\N
1288	24	\N	E2E R3: created -> comment with tokens	rule_created	2026-11-16 10:23:44.434587+07	1	\N	/automation/281	low	\N	\N	f	\N
1290	24	\N	E2E R4: moved to st1 -> move to st2	rule_created	2026-11-16 10:23:44.536588+07	1	\N	/automation/282	low	\N	\N	f	\N
1293	24	\N	E2E R5: created -> lock	rule_created	2026-11-16 10:23:44.692366+07	1	\N	/automation/283	low	\N	\N	f	\N
1295	24	\N	E2E R6: attachment -> category	rule_created	2026-11-16 10:23:44.779142+07	1	\N	/automation/284	low	\N	\N	f	\N
1297	24	\N	E2E R1: comment -> priority	rule_deleted	2026-11-16 10:23:44.934812+07	1	\N	/automation/279	low	\N	\N	f	\N
1298	24	\N	E2E R2: created -> add label	rule_deleted	2026-11-16 10:23:44.966907+07	1	\N	/automation/280	low	\N	\N	f	\N
1299	24	\N	E2E R3: created -> comment with tokens	rule_deleted	2026-11-16 10:23:45.002172+07	1	\N	/automation/281	low	\N	\N	f	\N
1300	24	\N	E2E R4: moved to st1 -> move to st2	rule_deleted	2026-11-16 10:23:45.031273+07	1	\N	/automation/282	low	\N	\N	f	\N
1301	24	\N	E2E R5: created -> lock	rule_deleted	2026-11-16 10:23:45.059267+07	1	\N	/automation/283	low	\N	\N	f	\N
1302	24	\N	E2E R6: attachment -> category	rule_deleted	2026-11-16 10:23:45.090501+07	1	\N	/automation/284	low	\N	\N	f	\N
1303	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:23:45.169227+07	1	\N	/automation/236	low	\N	\N	f	\N
1304	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:45.189811+07	1	\N	/automation/235	low	\N	\N	f	\N
1305	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:45.21472+07	1	\N	/automation/234	low	\N	\N	f	\N
1306	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-16 10:23:45.235008+07	1	\N	/automation/233	low	\N	\N	f	\N
1741	13	364	ทดสอบ	moved	2026-11-23 09:14:49.45382+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1307	24	\N	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	rule_updated	2026-11-16 10:23:45.26051+07	1	\N	/automation/232	low	\N	\N	f	\N
1308	24	\N	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	rule_updated	2026-11-16 10:23:45.290742+07	1	\N	/automation/208	low	\N	\N	f	\N
1309	24	\N	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	rule_updated	2026-11-16 10:23:45.321281+07	1	\N	/automation/207	low	\N	\N	f	\N
1310	24	\N	เมื่อการ์ดถูกลากไปยัง Review → เปิดให้กรอก การแก้ไข	rule_updated	2026-11-16 10:23:45.356285+07	1	\N	/automation/204	low	\N	\N	f	\N
1311	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	rule_updated	2026-11-16 10:23:45.375735+07	1	\N	/automation/199	low	\N	\N	f	\N
1312	24	\N	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	rule_updated	2026-11-16 10:23:45.394041+07	1	\N	/automation/184	low	\N	\N	f	\N
1313	24	\N	เมื่อการ์ดถูกลากไปยัง Review → อนุญาตกรอกเวลาจริง	rule_updated	2026-11-16 10:23:45.417438+07	1	\N	/automation/183	low	\N	\N	f	\N
1314	24	\N	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	rule_updated	2026-11-16 10:23:45.449191+07	1	\N	/automation/182	low	\N	\N	f	\N
1315	24	\N	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:45.486355+07	1	\N	/automation/168	low	\N	\N	f	\N
1316	24	\N	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	rule_updated	2026-11-16 10:23:45.509053+07	1	\N	/automation/167	low	\N	\N	f	\N
1317	24	\N	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	rule_updated	2026-11-16 10:23:45.551787+07	1	\N	/automation/166	low	\N	\N	f	\N
1742	2	364	ทดสอบ	moved	2026-11-23 09:14:49.463652+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1802	1	366	q	created	2026-11-23 16:46:24.176367+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=366	medium	\N	\N	f	\N
1805	1	367	ไ	created	2026-11-23 16:46:37.663571+07	2	error	/boards?issue=367	medium	\N	\N	f	\N
1336	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:24:53.9272+07	1	\N	/automation/236	low	\N	\N	f	\N
1806	24	368	v	created	2026-11-23 16:47:10.414455+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=368	medium	\N	\N	f	\N
1808	13	368	v	assigned	2026-11-23 16:47:10.455636+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=368	medium	\N	\N	f	\N
1339	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:24:54.112144+07	1	\N	/automation/236	low	\N	\N	f	\N
1340	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:25:24.965443+07	1	\N	/automation/236	low	\N	\N	f	\N
1341	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:26:23.767024+07	1	\N	/automation/236	low	\N	\N	f	\N
2200	13	91	ทดสอบ	edited	2026-11-30 15:32:20.86692+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=91	medium	\N	\N	f	\N
2244	24	29	เทส	needs_assignment	2026-11-30 16:49:01.557882+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=29	medium	\N	\N	f	\N
2246	24	43	ทดสอบ	needs_assignment	2026-11-30 16:49:07.485592+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=43	medium	\N	\N	f	\N
1345	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:28:08.316807+07	1	\N	/automation/236	low	\N	\N	f	\N
1348	24	\N	บังคับเลือกประเภทงานก่อนลาก	rule_updated	2026-11-16 10:28:08.543461+07	1	\N	/automation/236	low	\N	\N	f	\N
287	23	203	u	in_progress	2026-11-03 10:33:03.320253+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
289	23	203	u	status_pending	2026-11-03 10:33:18.526566+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
291	23	203	u	in_progress	2026-11-03 10:33:51.838805+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
195	24	234	error	moved	2026-10-29 14:35:49.271851+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
197	24	234	error	moved	2026-10-29 14:35:52.927528+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
490	29	277	อยากเเก้ ui ใหม่	completed	2026-11-09 16:17:59.347667+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
491	24	277	อยากเเก้ ui ใหม่	completed	2026-11-09 16:17:59.353624+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
520	29	281	l	moved	2026-11-10 08:33:54.116358+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
832	24	21	เทส	stale	2026-11-16 09:00:00.579103+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=21	medium	\N	\N	f	\N
834	24	8	kkkk	stale	2026-11-16 09:00:00.598578+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=8	medium	\N	\N	f	\N
887	24	40	ทดสอบ1234	stale	2026-11-16 09:00:00.998261+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	f	\N
1120	24	319	เข้าไม่ได้	created	2026-11-16 09:40:16.175923+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=319	medium	\N	\N	f	\N
1743	13	364	ทดสอบ	completed	2026-11-23 09:15:43.073931+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
546	29	281	l	completed	2026-11-10 09:07:48.374437+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
547	24	281	l	completed	2026-11-10 09:07:48.37927+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
1229	24	98	ทดสอบ	needs_assignment	2026-11-16 10:14:18.911004+07	1	\N	/boards?issue=98	medium	\N	\N	f	\N
1745	24	364	ทดสอบ	completed	2026-11-23 09:15:43.085516+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1809	24	369	y	created	2026-11-23 16:48:19.994637+07	2	error	/boards?issue=369	medium	\N	\N	f	\N
1811	24	370	n	created	2026-11-23 16:48:24.715114+07	2	error	/boards?issue=370	medium	\N	\N	f	\N
1813	24	371	p	created	2026-11-23 16:48:41.338951+07	2	error	/boards?issue=371	medium	\N	\N	f	\N
1815	24	372	o	created	2026-11-23 16:49:02.516245+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=372	medium	\N	\N	f	\N
1817	13	372	o	assigned	2026-11-23 16:49:02.552762+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=372	medium	\N	\N	f	\N
1818	2	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:56.9231+07	\N	เลยกำหนด 1 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=4&company=5	high	4	5	f	\N
1820	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.023299+07	\N	เลยกำหนด 1 วัน	/systems?app=4&company=5	high	4	5	f	\N
525	29	281	l	moved	2026-11-10 08:34:53.77735+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
161	23	203	u	moved	2026-10-28 16:44:57.979476+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
64	23	203	u	created	2026-10-27 14:06:46.202232+07	2	error	/issues	medium	\N	\N	f	\N
1824	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.105875+07	\N	เลยกำหนด 1 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	high	11	5	f	\N
1826	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.127318+07	\N	เลยกำหนด 1 วัน	/systems?app=11&company=5	high	11	5	f	\N
1822	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.068737+07	\N	เลยกำหนด 1 วัน	/systems?app=11&company=5	high	11	5	t	2026-11-24 08:07:10.121+07
1847	13	365	า	moved	2026-11-25 11:19:36.665944+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1874	2	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-26 08:23:32.804289+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
87	23	235	เว็บเเสดง404	commented	2026-10-28 08:18:35.370555+07	2	error	/issues	medium	\N	\N	f	\N
88	23	235	เว็บเเสดง404	moved	2026-10-28 08:25:49.835687+07	1	error	/issues	medium	\N	\N	f	\N
2201	13	91	ทดสอบ	edited	2026-11-30 15:32:30.068247+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=91	high	\N	\N	f	\N
2245	2	43	ทดสอบ	needs_assignment	2026-11-30 16:49:07.480489+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=43	medium	\N	\N	f	\N
297	23	203	u	in_progress	2026-11-03 13:13:15.281875+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
850	24	11	กกก	stale	2026-11-16 09:00:00.74095+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=11	medium	\N	\N	f	\N
527	29	281	l	completed	2026-11-10 08:35:02.141078+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
528	24	281	l	completed	2026-11-10 08:35:02.145435+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
172	24	234	error	moved	2026-10-29 11:14:03.77846+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
174	24	234	error	moved	2026-10-29 11:14:06.368841+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
176	24	234	error	moved	2026-10-29 11:14:53.954497+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
178	24	234	error	moved	2026-10-29 11:14:57.025972+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
180	24	234	error	moved	2026-10-29 11:14:59.787656+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
186	24	82	ทดสอบ	moved	2026-10-29 11:52:07.49492+07	1	error	/boards?issue=82	low	\N	\N	f	\N
187	24	82	ทดสอบ	moved	2026-10-29 11:52:10.295929+07	1	error	/boards?issue=82	low	\N	\N	f	\N
191	24	234	error	moved	2026-10-29 14:35:37.680487+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
538	29	281	l	moved	2026-11-10 08:39:28.307599+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
193	24	234	error	moved	2026-10-29 14:35:40.950785+07	1	error	/boards?issue=234	medium	\N	\N	f	\N
1744	2	364	ทดสอบ	completed	2026-11-23 09:15:43.077799+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
299	23	203	u	moved	2026-11-03 13:13:39.044167+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
1810	1	369	y	created	2026-11-23 16:48:19.999503+07	2	error	/boards?issue=369	medium	\N	\N	f	\N
1812	1	370	n	created	2026-11-23 16:48:24.718852+07	2	error	/boards?issue=370	medium	\N	\N	f	\N
1814	1	371	p	created	2026-11-23 16:48:41.346491+07	2	error	/boards?issue=371	medium	\N	\N	f	\N
1816	1	372	o	created	2026-11-23 16:49:02.520364+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=372	medium	\N	\N	f	\N
530	29	281	l	moved	2026-11-10 08:36:31.107022+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
1821	2	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.062202+07	\N	เลยกำหนด 1 วัน • ติดต่อ: arthitayakha@gmail.com	/systems?app=11&company=5	high	11	5	f	\N
512	24	281	l	created	2026-11-10 08:27:55.845307+07	29	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
1823	24	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.077884+07	\N	เลยกำหนด 1 วัน	/systems?app=11&company=5	high	11	5	f	\N
294	23	203	u	status_pending	2026-11-03 10:34:06.157609+07	1	error	/boards?issue=203	medium	\N	\N	f	\N
516	29	281	l	status_pending	2026-11-10 08:28:07.880725+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
532	29	281	l	completed	2026-11-10 08:36:39.509997+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
533	24	281	l	completed	2026-11-10 08:36:39.513587+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
1825	1	\N	CRM บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:57.114277+07	\N	เลยกำหนด 1 วัน	/systems?app=11&company=5	high	11	5	t	2026-11-24 08:07:06.506+07
277	24	233	a	needs_assignment	2026-10-30 13:06:33.589336+07	1	error	/boards?issue=233	medium	\N	\N	f	\N
1819	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_expired	2026-11-24 08:06:56.968609+07	\N	เลยกำหนด 1 วัน	/systems?app=4&company=5	high	4	5	t	2026-11-24 08:07:08.502+07
1848	2	365	า	moved	2026-11-25 11:19:36.688677+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=365	medium	\N	\N	f	\N
1875	1	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-26 08:23:33.066344+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	f	\N
2202	13	91	ทดสอบ	edited	2026-11-30 15:32:35.998407+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=91	high	\N	\N	f	\N
2247	24	31	ทดสอบ	needs_assignment	2026-11-30 16:49:13.218908+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=31	medium	\N	\N	f	\N
518	29	281	l	in_progress	2026-11-10 08:33:50.724277+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
561	29	281	l	moved	2026-11-11 11:47:20.793546+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
566	29	281	l	completed	2026-11-11 11:47:26.639958+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
567	24	281	l	completed	2026-11-11 11:47:26.652266+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
571	29	281	l	moved	2026-11-11 11:48:13.500041+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
577	24	283	dfrtgyuiop	created	2026-11-12 13:23:11.705377+07	2	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
583	24	283	dfrtgyuiop	completed	2026-11-12 13:23:32.688501+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
591	24	94	ด	needs_assignment	2026-11-16 08:48:58.427883+07	1	\N	/boards?issue=94	medium	\N	\N	f	\N
465	24	99	d	unassigned	2026-11-06 15:06:03.565181+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=99	medium	\N	\N	f	\N
475	24	82	ทดสอบ	completed	2026-11-09 11:56:44.391809+07	1	error	/boards?issue=82	low	\N	\N	f	\N
485	24	277	อยากเเก้ ui ใหม่	created	2026-11-09 16:16:42.773371+07	29	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
487	29	277	อยากเเก้ ui ใหม่	status_pending	2026-11-09 16:17:12.036717+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
488	29	277	อยากเเก้ ui ใหม่	in_progress	2026-11-09 16:17:29.252492+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
489	29	277	อยากเเก้ ui ใหม่	moved	2026-11-09 16:17:36.743439+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
522	29	281	l	completed	2026-11-10 08:34:16.851233+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
523	24	281	l	completed	2026-11-10 08:34:16.854168+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=281	medium	\N	\N	f	\N
536	29	277	อยากเเก้ ui ใหม่	moved	2026-11-10 08:39:26.86454+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
568	29	277	อยากเเก้ ui ใหม่	completed	2026-11-11 11:47:53.135598+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
569	24	277	อยากเเก้ ui ใหม่	completed	2026-11-11 11:47:53.139568+07	1	อื่น ๆ	/boards?issue=277	medium	\N	\N	f	\N
790	24	35	ทดสอบ	stale	2026-11-16 09:00:00.257577+07	\N	Review · 7 วัน	/boards?issue=35	medium	\N	\N	f	\N
793	24	91	ทดสอบ	stale	2026-11-16 09:00:00.280119+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
795	24	233	a	stale	2026-11-16 09:00:00.294898+07	\N	Review · 7 วัน	/boards?issue=233	medium	\N	\N	f	\N
1746	13	364	ทดสอบ	moved	2026-11-23 09:15:46.352693+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
797	24	33	ทดสอบ	stale	2026-11-16 09:00:00.304999+07	\N	Review · 7 วัน	/boards?issue=33	medium	\N	\N	f	\N
1748	13	364	ทดสอบ	completed	2026-11-23 09:15:53.331438+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
800	24	4	เข้าสู่ระบบไม่ได้	stale	2026-11-16 09:00:00.331967+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=4	low	\N	\N	f	\N
1750	24	364	ทดสอบ	completed	2026-11-23 09:15:53.350953+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
803	24	89	ทดสอบ	stale	2026-11-16 09:00:00.36086+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
1827	13	319	เข้าไม่ได้	stale	2026-11-24 09:00:00.02905+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
805	24	17	พพ	stale	2026-11-16 09:00:00.380484+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=17	medium	\N	\N	f	\N
1829	1	319	เข้าไม่ได้	stale	2026-11-24 09:00:00.053447+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
807	24	25	เทส	stale	2026-11-16 09:00:00.400151+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=25	medium	\N	\N	f	\N
1831	24	318	ฟ	stale	2026-11-24 09:00:00.073712+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
810	24	92	เข้าสู่ระบบไม่ได้	stale	2026-11-16 09:00:00.42383+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
1833	24	98	ทดสอบ	stale	2026-11-24 09:00:00.09354+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=98	medium	\N	\N	f	\N
812	24	7	dddd	stale	2026-11-16 09:00:00.443216+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=7	low	\N	\N	f	\N
1849	13	364	ทดสอบ	moved	2026-11-25 11:19:55.801519+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
814	24	5	fffff	stale	2026-11-16 09:00:00.45367+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=5	low	\N	\N	f	\N
1851	13	364	ทดสอบ	completed	2026-11-25 11:19:55.969629+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
816	24	98	ทดสอบ	stale	2026-11-16 09:00:00.464406+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=98	medium	\N	\N	f	\N
1864	13	358	ก	completed	2026-11-25 11:20:32.397288+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
818	24	41	ทดสอบ	stale	2026-11-16 09:00:00.475632+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=41	low	\N	\N	f	\N
1866	24	358	ก	completed	2026-11-25 11:20:32.407258+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=358	medium	\N	\N	f	\N
820	24	18	เทส	stale	2026-11-16 09:00:00.485491+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=18	medium	\N	\N	f	\N
822	24	19	กดเ้่า	stale	2026-11-16 09:00:00.498715+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=19	medium	\N	\N	f	\N
1876	24	\N	POS บริษัท ครัวบ้านสวน จำกัด	app_hours_purchased	2026-11-26 08:23:33.07929+07	\N	+10 ชม. (รวม 10 ชม.)	/systems?app=4&company=5	low	4	5	t	2026-11-26 08:23:35.761+07
824	24	22	เทส	stale	2026-11-16 09:00:00.512732+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=22	medium	\N	\N	f	\N
2203	13	283	dfrtgyuiop	edited	2026-11-30 15:34:37.91235+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=283	medium	\N	\N	f	\N
826	24	23	เทส	stale	2026-11-16 09:00:00.527589+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=23	medium	\N	\N	f	\N
828	24	20	เทส	stale	2026-11-16 09:00:00.543489+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=20	high	\N	\N	f	\N
830	24	15	ee	stale	2026-11-16 09:00:00.563468+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=15	medium	\N	\N	f	\N
836	24	12	ฟฟ	stale	2026-11-16 09:00:00.618539+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=12	low	\N	\N	f	\N
839	24	86	ทดสอบ	stale	2026-11-16 09:00:00.641175+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
841	24	9	าาา	stale	2026-11-16 09:00:00.667011+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=9	medium	\N	\N	f	\N
844	24	88	123	stale	2026-11-16 09:00:00.691283+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
846	24	14	gggg	stale	2026-11-16 09:00:00.708268+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=14	medium	\N	\N	f	\N
848	24	10	เข้าหน้า loginไม่ได้	stale	2026-11-16 09:00:00.726105+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=10	medium	\N	\N	f	\N
852	24	39	ทดสอบ	stale	2026-11-16 09:00:00.761614+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=39	low	\N	\N	f	\N
854	24	16	-ำพะั้ี	stale	2026-11-16 09:00:00.776896+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=16	medium	\N	\N	f	\N
856	24	24	เทส	stale	2026-11-16 09:00:00.801834+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=24	medium	\N	\N	f	\N
859	24	28	t	stale	2026-11-16 09:00:00.821079+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
1828	24	319	เข้าไม่ได้	stale	2026-11-24 09:00:00.045111+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
861	24	26	เทส	stale	2026-11-16 09:00:00.835294+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=26	medium	\N	\N	f	\N
1830	13	318	ฟ	stale	2026-11-24 09:00:00.067316+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
864	24	139	f	stale	2026-11-16 09:00:00.854556+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=139	medium	\N	\N	f	\N
1832	1	318	ฟ	stale	2026-11-24 09:00:00.079265+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
866	24	13	ทดสอบ	stale	2026-11-16 09:00:00.868603+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=13	medium	\N	\N	f	\N
868	24	80	ทดสอบ1234567899	stale	2026-11-16 09:00:00.880282+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=80	low	\N	\N	f	\N
1834	1	98	ทดสอบ	stale	2026-11-24 09:00:00.101447+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=98	medium	\N	\N	t	2026-11-24 09:00:22.076+07
870	24	6	error	stale	2026-11-16 09:00:00.893201+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=6	medium	\N	\N	f	\N
1850	2	364	ทดสอบ	moved	2026-11-25 11:19:55.822217+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
872	24	30	เทส	stale	2026-11-16 09:00:00.903658+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=30	medium	\N	\N	f	\N
1877	13	281	l	stale	2026-11-26 09:00:00.068883+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
874	24	79	เทส	stale	2026-11-16 09:00:00.915239+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=79	medium	\N	\N	f	\N
1879	1	281	l	stale	2026-11-26 09:00:00.095512+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
876	24	42	ทดสอบ	stale	2026-11-16 09:00:00.928634+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=42	low	\N	\N	f	\N
1881	24	138	a	stale	2026-11-26 09:00:00.121698+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
878	24	78	1	stale	2026-11-16 09:00:00.942665+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=78	medium	\N	\N	f	\N
1883	13	83	ทดสอบ	stale	2026-11-26 09:00:00.155769+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
880	24	43	ทดสอบ	stale	2026-11-16 09:00:00.955415+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=43	medium	\N	\N	f	\N
1898	13	319	เข้าไม่ได้	stale	2026-11-26 09:00:00.362494+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
882	24	38	ทดสอบ	stale	2026-11-16 09:00:00.967612+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=38	low	\N	\N	f	\N
1900	1	319	เข้าไม่ได้	stale	2026-11-26 09:00:00.376579+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=319	medium	\N	\N	f	\N
884	24	81	123456	stale	2026-11-16 09:00:00.979341+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=81	high	\N	\N	f	\N
889	24	34	ทดสอบ	stale	2026-11-16 09:00:01.01076+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=34	high	\N	\N	f	\N
1902	24	89	ทดสอบ	stale	2026-11-26 09:00:00.398463+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=89	medium	\N	\N	f	\N
892	24	90	จำรหัสไม่ได้	stale	2026-11-16 09:00:01.026533+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	f	\N
1904	24	17	พพ	stale	2026-11-26 09:00:00.432194+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=17	medium	\N	\N	f	\N
894	24	87	login ไม่ได้.	stale	2026-11-16 09:00:01.039235+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=87	low	\N	\N	f	\N
1906	24	25	เทส	stale	2026-11-26 09:00:00.47676+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=25	medium	\N	\N	f	\N
896	24	85	าา	stale	2026-11-16 09:00:01.053927+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=85	low	\N	\N	f	\N
1908	13	92	เข้าสู่ระบบไม่ได้	stale	2026-11-26 09:00:00.505284+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
898	24	37	ทดสอบ	stale	2026-11-16 09:00:01.068801+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=37	low	\N	\N	f	\N
1910	1	92	เข้าสู่ระบบไม่ได้	stale	2026-11-26 09:00:00.525538+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=92	medium	\N	\N	f	\N
900	24	36	ทดสอบ	stale	2026-11-16 09:00:01.082326+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=36	medium	\N	\N	f	\N
1912	1	7	dddd	stale	2026-11-26 09:00:00.583512+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=7	low	\N	\N	f	\N
902	24	29	เทส	stale	2026-11-16 09:00:01.096429+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=29	medium	\N	\N	f	\N
1914	1	41	ทดสอบ	stale	2026-11-26 09:00:00.614116+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=41	low	\N	\N	f	\N
905	24	32	ทดสอบ	stale	2026-11-16 09:00:01.112989+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
1916	1	18	เทส	stale	2026-11-26 09:00:00.636489+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=18	medium	\N	\N	f	\N
907	24	31	ทดสอบ	stale	2026-11-16 09:00:01.127114+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=31	medium	\N	\N	f	\N
1918	1	19	กดเ้่า	stale	2026-11-26 09:00:00.659031+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=19	medium	\N	\N	f	\N
909	24	99	d	stale	2026-11-16 09:00:01.139561+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=99	medium	\N	\N	f	\N
1920	1	22	เทส	stale	2026-11-26 09:00:00.679265+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=22	medium	\N	\N	f	\N
1922	1	23	เทส	stale	2026-11-26 09:00:00.702047+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=23	medium	\N	\N	f	\N
1924	1	20	เทส	stale	2026-11-26 09:00:00.728245+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=20	high	\N	\N	f	\N
1926	1	15	ee	stale	2026-11-26 09:00:00.755632+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=15	medium	\N	\N	f	\N
1947	13	318	ฟ	stale	2026-11-26 09:00:01.039715+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
1949	1	318	ฟ	stale	2026-11-26 09:00:01.051401+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=318	medium	\N	\N	f	\N
1951	1	11	กกก	stale	2026-11-26 09:00:01.074835+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=11	medium	\N	\N	f	\N
1953	1	39	ทดสอบ	stale	2026-11-26 09:00:01.097676+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=39	low	\N	\N	f	\N
1835	24	\N	การ์ดในสถานะ Review ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-24 09:03:54.140939+07	1	\N	/automation/235	low	\N	\N	f	\N
1836	24	\N	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-24 09:03:57.940489+07	1	\N	/automation/234	low	\N	\N	f	\N
1837	24	\N	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	rule_updated	2026-11-24 09:04:00.360493+07	1	\N	/automation/233	low	\N	\N	f	\N
1852	2	364	ทดสอบ	completed	2026-11-25 11:19:55.979267+07	1	เข้าสู่ระบบไม่ได้	/boards?issue=364	medium	\N	\N	f	\N
1878	24	281	l	stale	2026-11-26 09:00:00.081047+07	\N	Review · 7 วัน	/boards?issue=281	medium	\N	\N	f	\N
1880	13	138	a	stale	2026-11-26 09:00:00.113522+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
1882	1	138	a	stale	2026-11-26 09:00:00.129309+07	\N	Review · 7 วัน	/boards?issue=138	medium	\N	\N	f	\N
1884	24	83	ทดสอบ	stale	2026-11-26 09:00:00.165775+07	\N	Review · 7 วัน	/boards?issue=83	low	\N	\N	f	\N
1886	13	165	defghjk;	stale	2026-11-26 09:00:00.206512+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
1888	1	165	defghjk;	stale	2026-11-26 09:00:00.223312+07	\N	Review · 7 วัน	/boards?issue=165	medium	\N	\N	f	\N
1890	1	35	ทดสอบ	stale	2026-11-26 09:00:00.248651+07	\N	Review · 7 วัน	/boards?issue=35	medium	\N	\N	f	\N
1892	24	91	ทดสอบ	stale	2026-11-26 09:00:00.280337+07	\N	Review · 7 วัน	/boards?issue=91	medium	\N	\N	f	\N
1894	24	33	ทดสอบ	stale	2026-11-26 09:00:00.306753+07	\N	Review · 7 วัน	/boards?issue=33	medium	\N	\N	f	\N
1896	24	84	test	stale	2026-11-26 09:00:00.332238+07	\N	Review · 7 วัน	/boards?issue=84	medium	\N	\N	f	\N
1913	24	41	ทดสอบ	stale	2026-11-26 09:00:00.609039+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=41	low	\N	\N	f	\N
1927	24	21	เทส	stale	2026-11-26 09:00:00.773306+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=21	medium	\N	\N	f	\N
1929	24	8	kkkk	stale	2026-11-26 09:00:00.802032+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=8	medium	\N	\N	f	\N
1931	24	12	ฟฟ	stale	2026-11-26 09:00:00.837498+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=12	low	\N	\N	f	\N
1933	13	86	ทดสอบ	stale	2026-11-26 09:00:00.864993+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
1935	1	86	ทดสอบ	stale	2026-11-26 09:00:00.883149+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=86	low	\N	\N	f	\N
1937	1	9	าาา	stale	2026-11-26 09:00:00.908316+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=9	medium	\N	\N	f	\N
1939	24	88	123	stale	2026-11-26 09:00:00.937513+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=88	medium	\N	\N	f	\N
1941	24	14	gggg	stale	2026-11-26 09:00:00.960481+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=14	medium	\N	\N	f	\N
1943	24	10	เข้าหน้า loginไม่ได้	stale	2026-11-26 09:00:00.981712+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=10	medium	\N	\N	f	\N
1945	24	5	fffff	stale	2026-11-26 09:00:01.017022+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=5	low	\N	\N	f	\N
1950	24	11	กกก	stale	2026-11-26 09:00:01.069212+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=11	medium	\N	\N	f	\N
1952	24	39	ทดสอบ	stale	2026-11-26 09:00:01.09231+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=39	low	\N	\N	f	\N
1954	24	16	-ำพะั้ี	stale	2026-11-26 09:00:01.114141+07	\N	รอรับเรื่อง · 7 วัน	/boards?issue=16	medium	\N	\N	f	\N
1956	13	28	t	stale	2026-11-26 09:00:01.148598+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=28	medium	\N	\N	f	\N
1959	24	26	เทส	stale	2026-11-26 09:00:01.193173+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=26	medium	\N	\N	f	\N
1975	1	24	เทส	stale	2026-11-26 09:00:01.45014+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=24	medium	\N	\N	f	\N
1977	1	42	ทดสอบ	stale	2026-11-26 09:00:01.503236+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=42	low	\N	\N	f	\N
1979	1	78	1	stale	2026-11-26 09:00:01.52224+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=78	medium	\N	\N	f	\N
1981	1	43	ทดสอบ	stale	2026-11-26 09:00:01.54542+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=43	medium	\N	\N	f	\N
1983	1	38	ทดสอบ	stale	2026-11-26 09:00:01.568737+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=38	low	\N	\N	f	\N
1985	1	81	123456	stale	2026-11-26 09:00:01.595532+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=81	high	\N	\N	f	\N
1987	24	40	ทดสอบ1234	stale	2026-11-26 09:00:01.611496+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=40	low	\N	\N	f	\N
1989	24	34	ทดสอบ	stale	2026-11-26 09:00:01.628393+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=34	high	\N	\N	f	\N
1991	24	79	เทส	stale	2026-11-26 09:00:01.650636+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=79	medium	\N	\N	f	\N
1993	24	98	ทดสอบ	stale	2026-11-26 09:00:01.668022+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=98	medium	\N	\N	f	\N
1997	1	90	จำรหัสไม่ได้	stale	2026-11-26 09:00:01.697523+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	f	\N
1999	1	87	login ไม่ได้.	stale	2026-11-26 09:00:01.720739+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=87	low	\N	\N	f	\N
2001	1	85	าา	stale	2026-11-26 09:00:01.74361+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=85	low	\N	\N	f	\N
2003	1	37	ทดสอบ	stale	2026-11-26 09:00:01.762514+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=37	low	\N	\N	f	\N
2005	1	36	ทดสอบ	stale	2026-11-26 09:00:01.784156+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=36	medium	\N	\N	f	\N
2007	1	29	เทส	stale	2026-11-26 09:00:01.810317+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=29	medium	\N	\N	f	\N
2009	24	32	ทดสอบ	stale	2026-11-26 09:00:01.832866+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=32	medium	\N	\N	f	\N
2011	24	31	ทดสอบ	stale	2026-11-26 09:00:01.862343+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=31	medium	\N	\N	f	\N
2013	24	99	d	stale	2026-11-26 09:00:01.882529+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=99	medium	\N	\N	f	\N
1995	13	90	จำรหัสไม่ได้	stale	2026-11-26 09:00:01.686742+07	\N	รอดำเนินการ · 7 วัน	/boards?issue=90	low	\N	\N	t	2026-11-26 09:00:07.15+07
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.password_reset_tokens (id, user_id, token_hash, expires_at, used_at, created_at) FROM stdin;
2	1	9747d94b120e90ee9094ad3eb470b9f672610fae119d7762ced79596e09a8288	2026-11-05 10:58:54.141507+07	2026-11-05 10:29:04.962+07	2026-11-05 10:28:54.141507+07
3	1	91da0ac9ed4dadbb4ae9896657d772a6b174b9b1ced468680ae37b17182ef833	2026-11-05 10:59:37.401531+07	2026-11-05 10:29:37.614+07	2026-11-05 10:29:37.401531+07
7	1	3c0466a1aca2102974fafea73930df289f2a0f30bcb4f9a9d80460bcfc04a02b	2026-11-06 13:39:44.508+07	\N	2026-11-06 13:09:44.508988+07
8	29	0acdc10c142b4c2874fbccb967928fc1d65a4271bea2383a92b508cf7d7d1e8b	2026-11-10 12:03:05.501+07	2026-11-10 11:33:51.977+07	2026-11-10 11:33:05.505049+07
9	2	399dfecbd062488431dd916165c0c42e60e8f6947ef9a6e512695c17f97be4dc	2026-11-12 13:54:02.946+07	\N	2026-11-12 13:24:02.946807+07
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.permissions (id, category, action, code, created_at, updated_at) FROM stdin;
25	ผู้ใช้งาน	เปิด/ปิดผู้ใช้งาน	user.status.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
49	board	board.column.update	board.column.update	2026-09-30 12:37:52.018146+07	2026-09-30 12:37:52.018146+07
116	role	role.update	role.update	2026-10-06 12:01:08.854574+07	2026-10-06 12:01:08.854574+07
5	issue	issue.create	issue.create	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
9	issue	issue.detail.view	issue.detail.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
13	issue	issue.reassign	issue.reassign	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
450	issue	issue.restore	issue.restore	2026-10-15 10:11:21.08011+07	2026-10-15 10:11:21.08011+07
15	time	time.system.view	time.system.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
17	comment	comment.view	comment.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
18	comment	comment.create	comment.create	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
21	comment	comment.all.delete	comment.all.delete	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
22	user	user.view	user.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
23	user	user.create	user.create	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
81	user	user.delete	user.delete	2026-10-06 12:01:08.815938+07	2026-10-06 12:01:08.815938+07
26	category	category.view	category.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
27	category	category.create	category.create	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
85	category	category.delete	category.delete	2026-10-06 12:01:08.822051+07	2026-10-06 12:01:08.822051+07
29	category	category.visibility.update	category.visibility.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
89	status	status.update	status.update	2026-10-06 12:01:08.825371+07	2026-10-06 12:01:08.825371+07
93	priority	priority.update	priority.update	2026-10-06 12:01:08.830028+07	2026-10-06 12:01:08.830028+07
94	priority	priority.delete	priority.delete	2026-10-06 12:01:08.830966+07	2026-10-06 12:01:08.830966+07
95	skill	skill.view	skill.view	2026-10-06 12:01:08.831832+07	2026-10-06 12:01:08.831832+07
96	skill	skill.create	skill.create	2026-10-06 12:01:08.833182+07	2026-10-06 12:01:08.833182+07
97	skill	skill.update	skill.update	2026-10-06 12:01:08.834221+07	2026-10-06 12:01:08.834221+07
283	label	label.view	label.view	2026-10-08 16:27:17.658548+07	2026-10-08 16:27:17.658548+07
285	label	label.update	label.update	2026-10-08 16:27:17.662938+07	2026-10-08 16:27:17.662938+07
286	label	label.delete	label.delete	2026-10-08 16:27:17.664089+07	2026-10-08 16:27:17.664089+07
34	report	report.view	report.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
36	permission	permission.view	permission.view	2026-09-24 08:21:14.911829+07	2026-09-24 08:21:14.911829+07
102	permission	permission.update	permission.update	2026-10-06 12:01:08.83887+07	2026-10-06 12:01:08.83887+07
38	board	board.view	board.view	2026-09-24 10:01:14.056826+07	2026-09-24 10:01:14.056826+07
48	board	board.column.create	board.column.create	2026-09-30 12:37:52.018146+07	2026-09-30 12:37:52.018146+07
52	position	position.update	position.update	2026-10-02 15:12:58.263688+07	2026-10-02 15:12:58.263688+07
117	role	role.delete	role.delete	2026-10-06 12:01:08.85536+07	2026-10-06 12:01:08.85536+07
840	automation	automation.view	automation.view	2026-10-27 09:33:23.528679+07	2026-10-27 09:33:23.528679+07
841	automation	automation.update	automation.update	2026-10-27 09:33:23.528679+07	2026-10-27 09:33:23.528679+07
842	log	log.view	log.view	2026-10-30 11:34:01.372482+07	2026-10-30 11:34:01.372482+07
10	issue	issue.own.update	issue.own.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
14	issue	issue.status.update	issue.status.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
44	issue	issue.delete	issue.delete	2026-09-24 15:53:01.081899+07	2026-09-24 15:53:01.081899+07
449	issue	issue.trash.view	issue.trash.view	2026-10-15 10:11:21.075853+07	2026-10-15 10:11:21.075853+07
46	issue	issue.category.change	issue.category.change	2026-09-30 09:07:54.429219+07	2026-09-30 09:07:54.429219+07
519	issue	issue.lock	issue.lock	2026-10-19 23:48:59.082492+07	2026-10-19 23:48:59.082492+07
47	issue	issue.priority.change	issue.priority.change	2026-09-30 09:07:54.445887+07	2026-09-30 09:07:54.445887+07
454	time	time.system.edit	time.system.edit	2026-10-15 10:11:21.086611+07	2026-10-15 10:11:21.086611+07
16	time	time.actual.view	time.actual.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
524	time	time.actual.edit	time.actual.edit	2026-10-19 23:48:59.091395+07	2026-10-19 23:48:59.091395+07
50	board	board.column.delete	board.column.delete	2026-09-30 12:37:52.018146+07	2026-09-30 12:37:52.018146+07
98	skill	skill.delete	skill.delete	2026-10-06 12:01:08.835008+07	2026-10-06 12:01:08.835008+07
45	position	position.view	position.view	2026-09-29 15:19:23.028563+07	2026-09-29 15:19:23.028563+07
51	position	position.create	position.create	2026-10-02 15:12:58.263688+07	2026-10-02 15:12:58.263688+07
53	position	position.delete	position.delete	2026-10-02 15:12:58.263688+07	2026-10-02 15:12:58.263688+07
114	role	role.view	role.view	2026-10-06 12:01:08.852954+07	2026-10-06 12:01:08.852954+07
118	role	role.permission.update	role.permission.update	2026-10-06 12:01:08.85618+07	2026-10-06 12:01:08.85618+07
836	app	app.view	app.view	2026-10-26 13:04:49.118165+07	2026-10-26 13:04:49.118165+07
3	dashboard	dashboard.own.view	dashboard.own.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
4	dashboard	dashboard.overview.view	dashboard.overview.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
6	issue	issue.own.view	issue.own.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
7	issue	issue.all.view	issue.all.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
8	issue	issue.assigned.view	issue.assigned.view	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
11	issue	issue.all.update	issue.all.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
12	issue	issue.assign	issue.assign	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
19	comment	comment.own.update	comment.own.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
295	board	board.column.unlock	board.column.unlock	2026-10-08 16:27:17.676867+07	2026-10-08 16:27:17.676867+07
296	issue	issue.unlock	issue.unlock	2026-10-08 16:27:17.678027+07	2026-10-08 16:27:17.678027+07
20	comment	comment.own.delete	comment.own.delete	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
24	user	user.update	user.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
28	category	category.update	category.update	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
87	status	status.view	status.view	2026-10-06 12:01:08.823672+07	2026-10-06 12:01:08.823672+07
88	status	status.create	status.create	2026-10-06 12:01:08.824462+07	2026-10-06 12:01:08.824462+07
90	status	status.delete	status.delete	2026-10-06 12:01:08.826111+07	2026-10-06 12:01:08.826111+07
284	label	label.create	label.create	2026-10-08 16:27:17.661797+07	2026-10-08 16:27:17.661797+07
35	report	report.export	report.export	2026-09-23 10:20:30.7349+07	2026-09-23 10:20:30.7349+07
115	role	role.create	role.create	2026-10-06 12:01:08.853775+07	2026-10-06 12:01:08.853775+07
91	priority	priority.view	priority.view	2026-10-06 12:01:08.827675+07	2026-10-06 12:01:08.827675+07
92	priority	priority.create	priority.create	2026-10-06 12:01:08.828969+07	2026-10-06 12:01:08.828969+07
837	app	app.create	app.create	2026-10-26 13:04:49.118165+07	2026-10-26 13:04:49.118165+07
838	app	app.update	app.update	2026-10-26 13:04:49.118165+07	2026-10-26 13:04:49.118165+07
839	app	app.delete	app.delete	2026-10-26 13:04:49.118165+07	2026-10-26 13:04:49.118165+07
843	log	log.export	log.export	2026-10-30 11:34:01.372482+07	2026-10-30 11:34:01.372482+07
844	company	company.view	company.view	2026-11-03 16:57:55.343853+07	2026-11-03 16:57:55.343853+07
845	company	company.create	company.create	2026-11-03 16:57:55.343853+07	2026-11-03 16:57:55.343853+07
846	company	company.update	company.update	2026-11-03 16:57:55.343853+07	2026-11-03 16:57:55.343853+07
847	company	company.delete	company.delete	2026-11-03 16:57:55.343853+07	2026-11-03 16:57:55.343853+07
848	system	system.view	system.view	2026-11-05 14:11:01.540814+07	2026-11-05 14:11:01.540814+07
849	system	system.create	system.create	2026-11-05 14:43:53.322506+07	2026-11-05 14:43:53.322506+07
850	system	system.update	system.update	2026-11-05 14:43:53.322506+07	2026-11-05 14:43:53.322506+07
851	system	system.delete	system.delete	2026-11-05 14:43:53.322506+07	2026-11-05 14:43:53.322506+07
\.


--
-- Data for Name: position_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.position_permissions (id, position_id, permission, denied) FROM stdin;
2224	1	issue.priority.change	f
2225	1	time.system.edit	f
2226	1	issue.trash.view	f
2227	1	board.column.create	f
2228	1	issue.assign	f
2229	1	issue.category.change	f
2230	1	issue.restore	f
2231	1	issue.status.update	f
2232	1	issue.reassign	f
2233	1	issue.lock	f
2234	1	issue.all.update	f
2235	1	time.actual.edit	f
2238	1	dashboard.own.view	f
2239	1	issue.own.view	f
2240	1	issue.assigned.view	f
2241	1	issue.detail.view	f
2242	1	issue.own.update	f
2243	1	comment.view	f
2244	1	comment.create	f
2245	1	comment.own.update	f
2246	1	comment.own.delete	f
2247	1	board.view	f
2248	1	board.column.update	f
2249	1	board.column.delete	f
2250	1	comment.all.delete	f
2251	1	issue.delete	f
2252	1	time.system.view	f
2253	1	time.actual.view	f
2122	3	issue.assigned.view	f
2123	3	issue.detail.view	f
2124	3	issue.own.view	f
2125	3	status.view	f
2126	3	comment.create	f
2128	3	issue.create	f
2129	3	dashboard.overview.view	f
2130	3	issue.trash.view	f
2131	3	issue.own.update	f
2132	3	issue.priority.change	f
2133	3	comment.all.delete	f
2134	3	issue.lock	f
2135	3	time.actual.edit	f
2136	3	issue.assign	f
2137	3	issue.delete	f
2138	3	time.system.view	f
2139	3	board.column.update	f
2140	3	label.view	f
2141	3	issue.restore	f
2142	3	issue.all.update	f
2143	3	time.system.edit	f
2144	3	comment.own.delete	f
2145	3	comment.view	f
2146	3	board.column.delete	f
2147	3	issue.reassign	f
2148	3	issue.status.update	f
2149	3	priority.view	f
2150	3	comment.own.update	f
2151	3	dashboard.own.view	f
2152	3	board.view	f
2153	3	time.actual.view	f
2154	3	issue.category.change	f
2156	3	board.column.create	f
\.


--
-- Data for Name: positions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.positions (id, name, is_active, created_at, updated_at, role_id) FROM stdin;
1	Frontend	t	2026-09-29 11:53:43.346602	2026-09-29 11:53:43.346602	2
3	Backend	t	2026-09-29 15:46:05.41332	2026-09-29 15:46:05.41332	2
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.role_permissions (id, permission, role_id) FROM stdin;
1a192d95-e07b-4add-8413-d84f2a262f0f	dashboard.own.view	1
1e123b1a-01b1-4644-b1b6-8009676859fa	dashboard.overview.view	1
835e3970-b496-4bbd-a6c3-d06bfddd6933	issue.create	1
2da4b98e-4437-499d-9599-a529dfa746bd	issue.own.view	1
57813a64-56eb-419e-9048-9ab56dfc8dd0	issue.all.view	1
1d76b7ca-d49b-4e37-ade1-5ea3f7f9c0bb	issue.assigned.view	1
eda32afb-3629-42d9-aa93-06a69c02e5c0	issue.detail.view	1
89acb844-2473-43ba-aa8c-c689a811ee1a	issue.own.update	1
4ec8033d-7aff-4b24-97ab-a48d108e178d	issue.all.update	1
ec67d4a5-62d9-4bbb-92bf-7eb16a000b1a	issue.assign	1
844056ed-a774-4f28-9b70-2df09a2573d6	issue.reassign	1
781fdbbc-a97b-4e83-801a-8749dae1b852	issue.status.update	1
a3b330ea-847c-4eee-a604-6babf1a6e136	issue.delete	1
5d997281-ee86-4778-a8d0-6eec9c050daa	issue.trash.view	1
bbe768ba-3dfb-48cc-a7bd-6f5e4c76baa2	issue.restore	1
39fa6fa4-9681-4700-b3f6-f1851e5314f2	issue.category.change	1
0a5011bd-b5fc-46a8-8203-12ba8e06c801	issue.lock	1
b7a3e05d-9457-4c3c-a7d3-723817bf0793	issue.priority.change	1
41ef1dfa-e350-4bdb-afa7-b1e2f92b0f21	time.system.view	1
49db19ef-ff2e-41d9-89ef-41537faa78f4	time.system.edit	1
4d8cdfd3-3b6e-43a6-a6ca-f1ae06620d2d	time.actual.view	1
72cd633d-d3a9-4094-b29e-9b483eb8b725	time.actual.edit	1
6ff6ff22-ff52-4b17-b9b6-6fddda893a07	comment.view	1
33e327b2-0161-4279-9a7f-7eccc137b4b3	comment.create	1
7e23a485-3383-4930-bf9f-e3e92b031523	comment.own.update	1
07e6532a-2ccd-42d2-99dd-8ed6c3b4b33d	comment.own.delete	1
eb22e600-affb-4eb2-8db4-86c998130fe1	comment.all.delete	1
96f7ff35-56b9-463f-b29a-ddedb9ca5a54	user.view	1
bd2991a6-f971-4739-943f-a8f5fd48e330	user.create	1
77a1f365-45c9-46be-9214-94699826a2be	user.update	1
94efc659-da4c-41a4-b66b-fb0879f1cda2	user.delete	1
8cd07e1b-138b-4126-86e1-8f4b7f7369ed	category.view	1
3a8b0930-548b-4d9f-966c-59d71a23f495	category.create	1
8dd613ac-4860-4fec-9e17-f0af3cf81e6d	category.update	1
ba718ede-3ff1-4dcb-ae26-ac25b3ad4cbb	category.delete	1
2347fe99-dc06-48d9-b043-44f8249582f3	category.visibility.update	1
35f6f3f1-6a04-4a4d-87d6-4754c8b189a1	status.view	1
74e39d15-0ff1-4ebf-a9ca-b6dd0cf7d77d	status.create	1
cdf280f8-0f34-4e48-a9de-7a47c892a79e	status.update	1
07197979-a6bd-4163-81c4-20ec8933570e	status.delete	1
4b505ce5-381b-4028-bd24-fa858a7bdd2a	priority.view	1
8111fb16-8d35-4eab-bfc8-aac244fd0eef	priority.create	1
b0d0cfcb-73c3-4ecf-98f7-d3cb899c8a86	priority.update	1
9c614b84-da61-4911-acce-7ab2470bc6e3	priority.delete	1
c56ecc7b-c6ca-4367-84c4-090c678a163a	label.view	1
b82ecafb-8d4f-493c-93e1-5fc71cc4598f	label.create	1
c9a1dbd1-8fca-4010-9c8e-abc4a8f98354	label.update	1
88772195-f0b6-483e-abc3-60ed6b1b25fa	label.delete	1
560d6059-610e-43eb-a4dd-ac347fdd891b	report.view	1
0b326a25-41e9-4b5c-826d-fe8b795de029	report.export	1
b893dda0-1254-426b-b3b4-045bad7ff7bb	permission.view	1
6aab645d-1597-4aa7-8559-3364c24b0578	permission.update	1
fe71357b-ed88-46bd-bff5-0dd28434b560	board.view	1
105424a0-0dbe-43fe-94cb-de4ad9c02615	board.column.create	1
c4978913-e690-44d5-8387-074851883906	board.column.update	1
452a09ff-d7e0-4aa1-b052-a2c517a8e728	board.column.delete	1
a99ba2c0-fc4d-4888-a7b4-242e9fdc51fd	position.view	1
1c654fbf-392a-4278-824e-632e8bc36fed	position.create	1
be6c07cf-a220-4ab5-b03d-783e3426deb1	position.update	1
4a8fed3a-c1c4-4832-8348-46ca399ae0c9	position.delete	1
2712b188-f465-4e9a-86e8-8cb40fa697d3	role.view	1
95a633f3-00e5-4484-85b3-a52170740b4d	role.create	1
8dbb1524-8d8a-43e8-a5bf-a647d61ebdc1	role.update	1
abe65b6d-2aa8-4b03-acd4-beb36d827c63	role.delete	1
83c9935e-45d2-4f69-859b-7469da500fd1	role.permission.update	1
bbe86c53-ce13-4f0f-9c30-240ce37c0358	dashboard.own.view	3
6e3e6f1a-acef-43fa-a7ed-0647dc69a0fe	issue.create	3
45297219-085a-44ef-a147-bb6e23d48275	issue.own.view	3
61a179d2-e0ec-44d9-9c7c-afa0df7c1c68	issue.assigned.view	3
30d0d9d3-66a4-4a2e-a3d4-626c2525c7dd	issue.detail.view	3
55f67e5c-265a-4066-bd88-917f0ff79a82	issue.own.update	3
b8dc7abc-3bcb-416d-a050-f96c803f9440	comment.view	3
cb8d9034-ade8-47d5-b8e3-1e4bfc8eb743	comment.create	3
ee2ed21b-9205-4962-8fd9-80233e904ffa	comment.own.update	3
29d82a83-6cc8-4554-a080-fcaabb3fa0db	comment.own.delete	3
daa0d0ec-3e2d-462a-91fe-f7648a6b7b83	board.view	3
d2c38c9d-df08-4912-9215-0be9e3966bff	board.column.create	3
670105ec-0186-4f86-8c60-974b9d1a3bb5	board.column.update	3
1e33c57a-28b9-4260-a00e-05f9bef976ab	board.column.delete	3
8a256465-da7f-4b29-83c5-3581741896d8	time.actual.view	3
b1c3f8e6-5b57-4f33-a032-d555f4eb60d8	app.view	1
d105e140-4a14-40eb-9a8b-2f312a6f7f77	app.create	1
5ab8c136-c6a4-41e0-bbc0-43d642482d74	app.update	1
c3ce894c-a771-4b9a-b755-b959c1fa5fc5	app.delete	1
17a891db-ab67-48c1-a709-87169be7a75f	automation.view	1
7af7e3ca-ad12-47ef-852a-2c9737d1ea5b	automation.update	1
181f6fc9-01f8-4d60-9f0a-3112cfac0259	log.view	1
a35a3484-a170-47a3-a59e-516c6f8e9358	log.export	1
e85cf52e-b244-48d8-bf12-caf42e3dec5a	company.view	1
441a942c-a0f7-43b2-afb7-8570e256f114	company.create	1
093d5fb2-7484-4c91-97b8-27c6b8736a52	company.update	1
8e411d47-1c15-4b7b-9dfb-83542148ea96	company.delete	1
f22f80a1-6da3-45b5-927c-08adde5ae662	system.view	1
67c5e98e-1a6c-49e0-b56f-aee5b3a72c99	system.create	1
e8bc6299-491e-4d66-b78d-cc29fa0cfd4c	system.update	1
f6d3205d-2983-4945-b0f6-39b2c61f5b35	system.delete	1
bf338d88-034c-4d4b-8c49-b1062aeffb53	system.view	3
92f66d4f-6653-4401-ba3a-c27dba0f4605	dashboard.own.view	2
20efe8a0-5a6b-4a31-b1a4-73a01526378f	issue.own.view	2
670e876c-c4cb-4701-8986-62d221258a91	issue.assigned.view	2
f55d498a-5e61-4f01-a78f-38489aaf602d	issue.detail.view	2
36dfc286-483b-4850-ae6a-5a190c8f47f5	issue.own.update	2
1327f48d-0e79-4aec-a09b-b3bbc0a98b66	issue.all.update	2
0dfd81a5-f000-4396-8bbd-adb247bf1999	issue.status.update	2
e971e203-d91b-4205-8a44-c4e072d89bb7	issue.delete	2
20257427-0735-495b-98a8-ec874713f6f6	issue.trash.view	2
711e95bd-bdd0-4865-899b-8618429a4447	issue.restore	2
8ab8cf49-0749-4cdb-a46d-98f16a3d6183	issue.category.change	2
1be36c80-e830-4bc9-9211-e9f809a20a9f	issue.priority.change	2
668b0532-3713-4b93-8aa5-a7a1d2654c9e	time.system.view	2
ac524eca-e210-41f9-a3e9-f4d42003bfd5	time.system.edit	2
57dd59f2-17f7-425d-9b47-a8714037d123	time.actual.view	2
fd0e8ede-37c9-4c05-bb91-f09aeb1eb1ab	time.actual.edit	2
af70fe8f-954a-4d8d-9d31-1bc7a25280fa	comment.view	2
1ad61e6a-c460-4fc2-b923-3281f5cd8a11	comment.create	2
5e016acb-9ba3-471a-8b3a-484e15251d63	comment.own.update	2
aff70ed0-f9d7-4d11-ad43-03e26a70f4ba	comment.own.delete	2
cdd22736-5daa-430a-8f5e-109510adbec4	board.view	2
2d2af2a5-e7d3-48a4-939a-343abce1b046	board.column.create	2
4f3a66cf-f7b8-4301-b7c0-5dd221b5890a	board.column.update	2
ebb4d2d0-2f35-4eb3-b9dd-9917d852544c	board.column.delete	2
efc0ed2a-50f7-46c9-baa8-21765a61f3f5	issue.lock	2
e49e57f6-bde1-4f7d-93b6-2b3f9b13cb4e	dashboard.overview.view	2
76971c2b-2e0e-4100-9b0d-664ff25b88f8	issue.create	2
432638f3-dadc-4415-955c-9634fb6e3135	issue.assign	2
c2772336-64ab-40fd-8ebe-446acc89bd74	issue.reassign	2
832c029c-72a6-4718-b26b-a41933d77dc8	comment.all.delete	2
b08c76ef-531f-450a-a1be-67588f2d7e32	issue.delete	3
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, is_active, created_at, updated_at) FROM stdin;
1	admin	t	2026-10-05 09:50:02.333513+07	2026-10-05 09:50:02.333513+07
2	programmer	t	2026-10-05 09:50:02.333513+07	2026-10-05 09:50:02.333513+07
3	customer	t	2026-10-05 09:50:02.333513+07	2026-10-05 13:15:23.089039+07
\.


--
-- Data for Name: rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rules (id, name, trigger_key, template_key, category, action_key, action_config, is_active, stop_on_error, created_by, created_at, updated_at, conditions) FROM stdin;
167	เมื่อหมวดหมู่เป็น เข้าสู่ระบบไม่ได้ → มอบหมายการ์ด	issue.category_changed	category_changed_to	card_change	issue.assign	{"position": "1"}	t	f	1	2026-10-28 09:29:49.821879+07	2026-11-18 16:47:07.102183+07	[{"field": "category", "value": "1", "operator": "=", "position": 0}]
232	การ์ดในสถานะ เสร็จสิ้น ที่ค้างอยู่เกิน 7 วัน → ซ่อนออกจากบอร์ด	board.policy	stale_in_status	board_policy	issue.hide_from_board	{}	t	f	1	2026-11-10 13:51:12.642085+07	2026-11-18 16:47:06.851349+07	[{"field": "status", "value": "4", "operator": "=", "position": 0}, {"field": "days", "value": "7", "operator": "=", "position": 1}]
235	การ์ดในสถานะ กรอกเวลาจริง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	board.policy	stale_in_status	board_policy	issue.notify_stale	{}	t	f	1	2026-11-16 08:40:01.658184+07	2026-11-30 09:52:35.238177+07	[{"field": "status", "value": "7", "operator": "=", "position": 0}, {"field": "days", "value": "7", "operator": "=", "position": 1}]
183	เมื่อการ์ดถูกลากไปยัง กรอกเวลาจริง → อนุญาตกรอกเวลาจริง	issue.moved	moved_to	card_move	issue.allow_time_entry	{}	t	f	1	2026-10-28 13:54:45.129581+07	2026-11-30 09:52:35.238177+07	[{"field": "to_status", "value": "7", "operator": "=", "position": 0}]
233	การ์ดในสถานะ รอรับเรื่อง ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	board.policy	stale_in_status	board_policy	issue.notify_stale	{}	t	f	1	2026-11-16 08:39:38.720859+07	2026-11-25 13:28:54.350321+07	[{"field": "status", "value": "1", "operator": "=", "position": 0}, {"field": "days", "value": "7", "operator": "=", "position": 1}]
184	เมื่อการ์ดถูกลากออกจาก กำลังดำเนินการ → หยุดจับเวลา	issue.moved	moved_from	card_move	work_session.stop	{}	t	f	1	2026-10-28 13:55:32.93336+07	2026-11-18 16:47:06.99542+07	[{"field": "from_status", "value": "3", "operator": "=", "position": 0}]
182	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เริ่มจับเวลา	issue.moved	moved_to	card_move	work_session.start	{}	t	f	1	2026-10-28 13:46:40.86242+07	2026-11-18 16:47:07.056579+07	[{"field": "to_status", "value": "3", "operator": "=", "position": 0}]
168	เมื่อหมวดหมู่เป็น error → มอบหมายการ์ด	issue.category_changed	category_changed_to	card_change	issue.assign	{"position": "3"}	t	f	1	2026-10-28 09:30:00.818004+07	2026-11-18 16:47:07.078711+07	[{"field": "category", "value": "3", "operator": "=", "position": 0}]
166	เมื่อมีการ์ดใหม่ถูกสร้าง → ย้ายการ์ดไปสถานะอื่น	issue.created	created_any	card_change	issue.move_status	{"targetStatus": "1"}	t	f	1	2026-10-28 09:29:36.655129+07	2026-11-18 16:47:07.133837+07	[]
234	การ์ดในสถานะ รอดำเนินการ ที่ค้างอยู่เกิน 7 วัน → แจ้งเตือน + ตีกรอบการ์ดค้าง	board.policy	stale_in_status	board_policy	issue.notify_stale	{}	t	f	1	2026-11-16 08:39:50.903998+07	2026-11-25 13:28:51.562114+07	[{"field": "status", "value": "2", "operator": "=", "position": 0}, {"field": "days", "value": "7", "operator": "=", "position": 1}]
303	เมื่อ MA ของสัญญาหมด → เพิ่มป้ายกำกับ	ma.depleted	ma_depleted_any	ma	issue.add_label	{"label": "10"}	t	f	1	2026-11-30 09:36:57.877752+07	2026-11-30 09:36:57.877752+07	[]
208	เมื่อการ์ดถูกลากออกจาก เสร็จสิ้น → ปลดล็อกการ์ด	issue.moved	moved_from	card_move	issue.unlock	{}	f	f	1	2026-10-29 14:35:23.403974+07	2026-11-18 16:47:06.882088+07	[{"field": "from_status", "value": "4", "operator": "=", "position": 0}]
236	บังคับเลือกประเภทงานก่อนลาก	issue.moved	moved_any	card_move	issue.require_task_type	{"status": 1}	t	f	\N	2026-11-16 08:46:20.128157+07	2026-11-18 16:47:06.731224+07	[]
207	เมื่อการ์ดถูกลากไปยัง เสร็จสิ้น → ล็อกการ์ด	issue.moved	moved_to	card_move	issue.lock	{}	t	f	1	2026-10-29 14:34:59.791389+07	2026-11-18 16:47:06.898362+07	[{"field": "to_status", "value": "4", "operator": "=", "position": 0}]
204	เมื่อการ์ดถูกลากไปยัง กรอกเวลาจริง → เปิดให้กรอก การแก้ไข	issue.moved	moved_to	card_move	issue.open_resolution	{}	t	f	1	2026-10-29 11:10:24.458078+07	2026-11-30 09:52:35.238177+07	[{"field": "to_status", "value": "7", "operator": "=", "position": 0}]
199	เมื่อการ์ดถูกลากไปยัง กำลังดำเนินการ → เปิดให้กรอก วิเคราะห์/สาเหตุ	issue.moved	moved_to	card_move	issue.open_analysis	{}	t	f	1	2026-10-28 15:11:47.68139+07	2026-11-18 16:47:06.961642+07	[{"field": "to_status", "value": "3", "operator": "=", "position": 0}]
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, name, email, password, is_active, created_at, updated_at, position_id, role_id, avatar_data, avatar_mime, company_id, phone) FROM stdin;
2	arthitaya	a@gmail.com	$2a$12$.u0TOObx753yRT2QL5k6NOpwBrKscv1nlcu1V.siiTdvksq.WgmWC	t	2026-09-29 11:36:40.20708+07	2026-11-16 09:11:43.950543+07	\N	3	\N	\N	5	\N
13	programmer	programmer@gmail.com	$2a$12$JTinVRpJADEAnlA5Znjrte1aHC.NY3Kb6xKtw1Ssd6n4ozCEzo7oy	t	2026-10-16 14:39:03.51315+07	2026-10-16 14:39:03.51315+07	1	2	\N	\N	\N	\N
24	admin	admin@gmail.com	$2a$12$.HdZsjvTx1JlL7N5LiyqeOMNUy0eZp9.JcF4jOQyX9MnbyWgAOzEi	t	2026-10-29 09:09:35.442908+07	2026-10-29 09:09:35.442908+07	\N	1	\N	\N	\N	\N
23	b	b@gmail.com	$2a$12$4CsPEO3RkZUiWji3Z2KQb.hqGMCiZ/LFOg7N/cksoOZV3CwBadT5a	t	2026-10-20 10:20:54.023212+07	2026-11-03 10:43:17.164875+07	1	2	\N	\N	\N	\N
29	เอ	donnapha100163@gmail.com	$2a$12$Utd.tGQUmuKzE.WPhTrv4ulB1PQ0C2w00lnR74LXYiAHOSPZTmLZq	t	2026-11-09 16:15:16.430493+07	2026-11-16 13:47:04.909763+07	\N	3	\N	\N	6	\N
1	aom	arthitayakha@gmail.com	$2a$12$iM8NZP5YTYky7rMsfRHDOuoBVi2kEpceidBrntxpLARnMit6Xc2Hm	t	2026-09-29 11:36:40.20708+07	2026-11-17 09:53:07.6309+07	\N	1	\\xffd8ffe000104a46494600010100000100010000ffe201d84943435f50524f46494c45000101000001c800000000043000006d6e74725247422058595a2007e00001000100000000000061637370000000000000000000000000000000000000000000000000000000010000f6d6000100000000d32d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000964657363000000f0000000247258595a00000114000000146758595a00000128000000146258595a0000013c00000014777470740000015000000014725452430000016400000028675452430000016400000028625452430000016400000028637072740000018c0000003c6d6c756300000000000000010000000c656e5553000000080000001c007300520047004258595a200000000000006fa2000038f50000039058595a2000000000000062990000b785000018da58595a2000000000000024a000000f840000b6cf58595a20000000000000f6d6000100000000d32d706172610000000000040000000266660000f2a700000d59000013d000000a5b00000000000000006d6c756300000000000000010000000c656e5553000000200000001c0047006f006f0067006c006500200049006e0063002e00200032003000310036ffdb0043000503040404030504040405050506070c08070707070f0b0b090c110f1212110f111113161c1713141a1511111821181a1d1d1f1f1f13172224221e241c1e1f1effdb0043010505050706070e08080e1e1411141e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1e1effc00011080100010003012200021101031101ffc4001d000100010501010100000000000000000000050304060708020109ffc40048100001030202050707090704010500000001000203040506110712213151134161717281b1142232333491a1081523425273b2c1d1173537435362b32482a2e163258392c2f0ffc4001c0101000203010101000000000000000000000506020304070108ffc40037110001030300050b0303050101000000000100020304051112213141710613323451618191a1b1c11433d10752f015224272e1c2f1ffda000c03010002110311003f00ecb4444444444444444444444444546b6aa9a8a99f53573c7042c19b9f2380016bac4da53a784be0b0d3794386cf289810cee6ef3df92e9a7a49aa0e2319f65cf51571538cc871eeb6548f646c73e47b58c68ccb9c72002c5ef38ff0cdb4b99e5be5728fa94cdd7ff97a3f15a5ef77fbc5ea42eb957cd3b73cc479e4c1d4d1b145a9d82c2d1ae576782829efae3aa26e38ad9b74d2cd4b896db2d5146399f50f2e3ee1965ef58dd7690315d5123e72e41a7eac31b5b977e59fc562cab52d2d555bf52969a69dff006636171f82938edf4b10d4c1e3afdd463ebeaa53ade7c357b2baa9bdde6a49f28bb574b9f33ea1c478ab27c9248737c8e71e939a9ca5c198a6a4031d92a9b9ff005008ff00110afe3d1c62c70cdd41133a1d50cfc8acfea69a3d5a4d1e2161f4f5326bd171f02b148e596339c723d878b5c4290a5bfdf2948f27bc57c60730a8765eecf25372e8e716b066db7c727436a19f990a36b308e26a404cd64ac206f31b394fc39a7d4534bab49a7c42731531ebd123c0a92b7e9171552101f5b1d5347d59e207e2323f15935ab4b2c3936e969238be99f9ff00c5dfaad5f3452c1218e689f1bc6f6bda411dc5535ae4b752ca35b0786af65b23b8d545b1e7c75fbae86b2e32c39762d6d35ca264a7f9537d1bb3e033d87bb353eb9694f61fc5d7fb216b692b9ef847f226f3e3cb800777764a2a7b0ef85de07f2a520beee95be23f0ba1d16078634996ab816c17567cdd50766b939c4e3d7f57bf674acee37b2463648ded7b1c336b9a7304710a0e7a6960768c830a760a88a76e94672bea222d0b722222222222222222222222222222222222222c531b637b761d6ba9d9955dc08d9034ec674bcf3756ff00150fa49c782d864b459a40eaddd34e36887a07177875eed3f2bdf2c8e9247b9ef7125ce71cc9279c953b6eb49940926d9b876a83b8dd8444c70ededec52788aff74bfd572f71a973c03e644dd8c6750fcf7a8a54ea67869a074f512b2289833739c720160f8831c3dc5d05a19aadddcbbc6d3d91cddfee52b5d73a3b5c639c38ec0369e03e762e4b4582e37d948a76e7b5c760e27e064f72ccee170a2b7c5cad654c70b79b58ed3d437958a5d31e40c2596ea474a7fa929d56fb86d3f0589d3d15c2ed33aa2695ceccf9d2ca4927a94dd15968a9f22e672cfe2fddee5e7974e5d4ee25b00d01e67f017b1d93f4b286101f584c8ef26f90d67c4e3b9594d7dc4b75244534ac61e6806a3477eff8ab9a28310b581aebe5653b3ecb2a1e72f880a58000000000730454baabcd554bb2f793c492bd1a8ec54346cd08626b477003d95387e7067acbddda53d358f03e055dc7595d1fa370ad3daa97bbc4aa08b85d512bb6b8f9a9014b00d8c1e4af05d6e80642e5583aa777eabe8bbdd46eb9d68ffdf77eaac916be71fdab3e623fda3c95d4d72b8cc009abeaa40368d799c72f795560bad645902f120e0f1f9ab045d74b73aca4769412b9bc09f65c15b65b7d7b742a606bc7781e8768f0590535e69df9099ae88f1de148c6f648d0e8ded734f3839ac39548279607ebc523987a39d5d6d9fa8155110dac6e98ed1a8fe0fa715e6d7bfd26a29c17db9e6377ed3adbe7d21ebc165eb20c298baef87640da69b96a5273753487361eafb27a47c5613437863f265480c77db1bbbf82960410082083b885e914372a1bbc3a50b8386f1bc711bbf985e3375b25cac151a152c2c3b8ee3c0ec3c3cc2e87c258aad78929f5a924e4ea5a33929de7cf6f48e23a47c14f2e60a2aaa8a2aa8eaa9267c33467363d87220add5a3bc6f0dfe36d057964372637665b1b301cede0788ef1d11170b51833245adbedff001485beea27c472ea77bffd59aa222855328888888888888888888888888b09d2962df98a845be8241f38d437d21fc967daeb3cdef594df2e54f68b454dcaa4fd1c0c2e239dc7980e92721deb9caf170a9badcea2e156fd69a77973b80e007401b14c5a284543f4dfd11ea5445dab4c0cd06748fa056ae25ce2e71249399279d585eeeb4968a335354fe86307a4f3c02ad73ad82df432d654bb5638c667893cc07495a92f974a9bbd7baaea4e43746c07631bc07eabb39417c6db23d166b91db076779f8ed5bf91dc937df67324baa16ed3da7f68f93b8710aa5fef75b79a8e52a1fa90b4f99134f9adfd4f4af563b59ab7f2d282d81a7bde78752b6b4d1babaac47b446ddaf23982cc6363238db1b1a1ad68c801ccbc72e35f2c8f2e7bb2e3b4afd216cb7414d13628581ac6ec03f9ff00d5f58d6b1818c686b40c801b82fa88a154ca2222f8bea2222222222222222222222222bdb75c25a47069cdf173b4f3752b245d5475b3d14c2681da2e1fcf11dcb86e36da5b953ba9ea981cc3b8fb8ec3d846b597d3cd1cf1092276b34fc15782592099934323a3918e0e63da722d2371056276eac7d24dac332c3e9378ac9e29192c6d918736b8660af71e4df2863bcc07486246f487c8ee3e9e59fcc5cb2e484dc9ca91a24ba17745dff93de3d46b1bc0df7a37c58cc476d30d4b9adb8d3802668d9ca0e6781e3c0f585962e6ac3d75a9b25de0b9529f3e276d6e7b1ede769e8217465aaba9ee76da7afa576b433b03da78741e91b9725d687e9a4d26744fa772d76aaefa88f45fd21ebdeae511144a954444444444444444445ab74e77839d1d8e27eccbca27039f7868fc47dcb5629cc7b5e6e58bee553ad9b44c6367659e68f0cfbd63774aa6d15baa2addb445197e5c481b02bc51c6da5a51a5ab0327dcaa4d539f59565acd649c0f60b01d235d8d55c45ba277d0531f3f23e93ffeb77bd6264e6bd4f23e595f248ed67b9c5ce3c49de5216ebcac67da700bc6ee35afada87cefde7c86e1e4bf50d9ad71dae8a3a48ffc46bef3bcf8959661ea514d6f6b88f3e5f3ddf90f729140000001901b022aa3dc5ee2e2adac686b4008888b059222222222222222222222222222b2f9d28fcb7c97951aff006beae7c33e2af564e696ed0b10e0ed88888b1592297c3f565921a579f35db59d0782885ea37b98f6bda72734e60a93b3dca4b6d632a59b8ebef1bc7f37a85e50d9a2bd5be4a393fc86a3d8e1b0f9fa642cc56d7d06de4be1abb1ccfcf93fa7833e04e4e1efc8f795a960904d03251b9cd05643802e06db8c2db53ad931d3089fc355fe69f7679f72f7fac8db554a7475e4647b85f92a95cfa3ab0d7ea20e0fb1f25d0e888a8eaea8888888888888a955ca29e9269cee8d8e79ee19aaaacafed7bec5706c60b9e69a40d039cea9c964c19700562f386921734bdce7bcbdc73738e64f12a2718c264c1b779067f410c6fd9d3346dffeca5153c43138e8e715cc1a755b494ec2781357065e055c6f4ed1b7cc47ed3ecab3c996e95e2941fdedf70b482f513b5246bc7d520af28bc517ea759fb1cd7b1af69cdae1983d0bea82c3771698db4533b2737d593ce3829d5032c663768952f1bc3db908888b5ad888888888888888be3dcd634b9ee0d68de49c805135f7ea78416d38e59fc77347eab632373ce1a160f7b5832e2a566923863324af6b183792558db60bd62dba0b361ba49257bb6be4dc1ade7738fd56f8fc14fe05d18e26c672c75f767496cb51c9c2491993e41ff8d87f11d9d6ba230961ab3616b5b6dd66a46c116c2f79daf95df69cee73e1cd929ca2b4938748aa578e53c74e0c70eb77b71fc2e36beda2e563b9cb6dbb51cb495511f398f1cdc41dc41e2362bab55ee4a7022a9ce5886c07eb37f55d758cb09d8f16dbbc8ef34625d5cf92999e6cb11e2d773756e3ce173ae90744388b0dba4abb7b1d77b68dbca42cfa58c7f7b06def198e392eaaaa038d990b45af94314f86b8e8bfd0f0fc2b3a79e1a88c490c8d7b7885516094f3cd4f26bc323a3774299a3c44f0036aa1d6fee66c3ee50525139badbad5b23aa69e96a591228f8af56e78ccce587839a551adbed24719f27719a4cb66c200ebcd6810484e3456e33300ce5675607ebdb9a33f41c5bf9fe6a458e731ed7b4e4e69cc1e0541e028e5383e9aae40e3cb544c358f3e45bfaa9a5fa0b93c5c6d90696e681e5a97e49e57b1acbe55686c2f27cf59f52ba828e6151490d40dd2c6d78ef19aaaac70f35ecb05b99202d7b69620e0798ea0cd5f2a9bc61c4053ec396825111162b24444444546b2aa968e033d654c34f10def95e18d1de5565a1b4e171aaa9c672504923bc9e923608d99ec05cd0e272e3b72ee0bbadf47f5937379c6f5c95b55f4b169e33b96a2ba62db9d05cab5951402488d449c8c8e0599b758e5cd9119705bedd852db75d1f3f0fc8f9e082e4c865aa9222394739ae6bc0048232cc65bb8ad41594b0d6d33e967687324191e8e91d2ba1e363638db1b1a1ad6801a07300acfca3e6a68a3606e36e46e3b31f2a06d150fa791d2c7a9c3183bc705a7afda06b34946f364bad6c156066d1545b246e3c0eab411d7b7a9687bcdb6b2cf75a8b65c2130d5533cb2461e63f983bc1e70bb6d6b3d2a689d98c6e26f56fb8b68ee1c988dec9599c52eaee248dad396ccf6ee1b179d5d6d71b63e7216e0af52e4a72b2a1d5060ae7e9348d44ed07c3715cc8a5edf7da880064ede5d839c9c9c3bf9d4fdf74578ead2e76bd8e6ac8c6e928c8983bfdadf3bde02c4eb6dd70a176ad6d0d5531e1342e61f88556960c8c3c2f52a7ac8dfae2783c0ac969ef36f940ce6319e0f197c772bb655533c66ca885dd4f0b055e98c7bce4c639c7a066b89d42c3b0aee158e1b42ceccd08df2c63fdc15292be8a3f4aaa11d1ae0958e5930e5fef8ce52d166afae8b5b579482073980f02e0321ef598d9f42f8eee05a66a1a6b730fd6aaa86f83358fbc2cdb6b713bfc973cb79822197380f150b3df6823f41cf94ff006b7f551f51886790ea5340d667b013e715b970ff00c9fe8232d92fd7c9ea0ef315246231d5acecc91dc16ccc318230b61bd575a2cd4d0ccd1ebde39497ff009bb323bb62ee86cc36b879a82abe5740cd51e5c7bb50f33f85ceb8634638df15bd93d4c0fb7d1bb6f2f5b9b367f6b3d23ee03a56ebc09a25c2f860c755345f3adc1bb44f52d1aac3c58cdc3ace64715b0514b43471c5b02a9575faaeaf233a23b07c9da888a95554414b4efa8a99a38218c66f924706b5a38927605d4a1555454a96a20aaa7654534d1cf0c8336491b839ae1c411b0aaa88b0cc67a33c258a0be7aba0f25ac76d35549946f278b86593bac827a56a3c49a05c4148e74963b8d25ca2e68e5fa197ab6e6d3d7985d1e8b4494d1c9ac85294979aba51863b23b0eb5c7f2e8cf1dc5591d2c986eb039ef0c0f680e6024ef2e69200e9cf25b56c3a06b34744c37bbad6cf54479c294b638da780d66927af6752dd12fa3dea9290b7daa0d12f78cf15177de57dc1cf11447431b71b4f9e563163c1563b3e08930de553510c5349534f3bdcde5637380d9980011b382e7b8b165dabe4899476f2c6f28de51ec6979033dbcdb1755100820ed0573bd1d2c3454eca581a1ac8c643a7a4f4af41e4d98a08e4616e40c606e1b73f0bce6ef50ea9904d26b79ce4f6ecdabad28eaa96b2013d1d4c35111dcf89e1ed3de1565a1f41f71a9a6c66ca08e47793d5c4f12333d99b5a5c0e5c7665de56f8558b851fd1cdcde73bd4ed1557d545a78c6e44445c2bb1111111173de997f88770ecc5fe36ae845cf7a65fe21dc3b317f8daa7793fd64ffa9f70a1ef7d5c71f82b13a5f698bb63c56ff5a0297da62ed8f15bfd49def6b3c7e143d06c722ab0fa27ad525561f44f5aab57fd9563b4759f02bda2228356a545f4b4af76b3e9a171e2580ad15f2bec533da70ddbb0b5be4307ce6e7c955c9ec261664033a9ce3ff0cb9d6fb5ca1f2cde53f68369cf3e4fe6a6eaf5f2b267f9292b444d7d5373bb5a8dbc4ae6523b076ea50bf25cc575361d24d35a1d3bbe6fbc674f2c64f9a24c898dc071cfcdea715d92b80345dca7ed2f0bf259ebfcf149965f7cd5dfebaafd1b5b335c3785c96191ce81cd3b8a22b1bcde2d3668193de2e7456f8a4788d8faa9db135ce3b802e2332af410e0082083b410a130719539919c2fa88addb5b46eae750b6ae0356c66bba0120e51ade25bbc0e94c2670ae172efcb131654cd7fa1c214d339b494d0b6aaa98d390925713aa1dc755a331dbe85d44b8a3e53bca7edb6fbaf9e5ab4da9d5e4f1fe79a97b246d7d4e4ee195117c91cca5c0de40f9f859b7c8ef15d4c37eaec1f533b9d495109aaa5638e62395a46b06f0d669ccf63a5750ae28f930f29fb6db16a6796ad4ebf5793c9f9e4bb5d7cbdc6d654e46f194b1c8e7d2e0ee247cfca222288530bc4de88eb549559bd11d6a929ca0fb2aab76eb278045a02abda65ed9f15bfd680aaf6997b67c55a6cbb5fe1f2ab95fb1ab2cd0d7f10edfd997fc6e5d08b9ef435fc43b7f665ff001b974228ce507591fea3dca98b27573c7e022222825308888888b9ef4cbfc43b87662ff1b57422e7dd3446f66902b1ce690248e27349e71a8067ef07dca7793fd68f03ee143defab8e3f056234bed3176c78adfeb415be37cb5f4f146d2e7be56b5a06f2491b16fd5257adacf1f850f41b1c8aac3e89eb5495587d13d6aaf5ff006558ed1d63c0af6888a0d5a91685f961614a9b961eb7627a285d29b639f155868cc889f910f3d0d70cbfdfd0b7d2f2f6b5ec731ed0e6b864411982382e8a5a834f28906e5cf554e2a22319deb8dfe4bb852a6fda4aa5bb3a177cdf67ff00512c8479bca64446d078e7e77534aeca56d6fa0a1b753f93dbe8e9e921ccbb938226b1b99de72032572b6d7d61ab974f181b969a0a31491686727695adb4fda399748386606505408ae96e73e4a56bdd9472eb01acc7702754647988e04ad31a3fd32628d1c38e13c6767aaaba7a3fa38d921e4ea69dbcc013b1ece1d1b8e5905d60a2b10e1cb062185b0df2cd4371637d0f2881af2cec92331dcb653d6b5b1f3333749bea382c2a689ce939e85da2ef43c5683c5ff2981350ba9b09d8668aaa41aada8ae734f264f388db9eb1e199cba0ab9f93b68eb143b167ed1f17cd57054bc48e8219c9e5aa1d234b4be407d16e44e4d3b73c8ec0067b96c381306d86a4555a30cdae92a1a736ccda76991bd4e3991dcb2359c95d132331d3b3473b49d65611d0caf904952fd2c6c035045cbbf2c4c29530620a1c5f4f0b9d49530b69aa5ed19864ad27549e1acd390ec15d44a955d3d3d5d33e9aaa08aa209064f8e560735c38107615cd45546965120195d35b4a2aa2319385cc5f23bc29533dfebb17d442e6d25342ea5a6738641f2b88d623b2d191edaea254a929e9e929d94d4b04504118c991c4c0d6b470006c0aaa56d51aa94c846128a9452c4230728888b9175af137a23ad5255263e681d2a9a9ca0fb2aab77eb3e011680aaf6997b67c56ff005a0ae11be2afa88a4696bd92b9ae0778209568b2ed7f87caae57ec6acab435fc43b7f665ff001b97422e7dd0bc6f7e9028dcd692238e5738f01a8467ef2174128ce5075a1c07b953164eae78fc04444506a6111111114162cc2766c4d1c62e50bc4b18ca39a276abda3867b88e820a9d459c723e276930e0ac1f1b646e8b8642c470d68f30ed86bdb5d032a6a6a2339c6fa97876a1e2000067d255fdcad93325749030be371cf21bc7729f45b5d552bdda4f393deb49a4883341a31c16035775b6d256b686a2b2165539e18212ef3c38ee046f1deae2394b64d63b8ef0a0b4dd85e5943313dbd84c90b436ac337ea8f464eedc7a32e055b60cc4515e28db0ccf0dae89b93da7eb8fb43f3595ca99d252b2a223968e90ec3f85b6cb2451553e09461c7a27b47e5664082331b97d5674f36a1d577a3e0aec6d19855f072ac6f61695f51117d58a2222222222222222222222222222222f8e21a09272010900664e4159cf2990e43d11f15f09c2cd8c2e2be3e52e975f9b982ba8e9e79226c8c864731db88692ade8e9df5552c819bdc769e039cacce18db144d8d8326b40017750caf603d8a2ef14d1485bb9df0a0adb6c99f33649d8591b4e793b79e8c958625d1e61dbf57baba7654d354487391f4cf0dd73c48208cfa42cb914836aa563b498707b9450a48b4341c33c541613c2766c331c82db0bccb20ca49a576b3dc3867b80ea014ea22d5248f91c5cf392b73236c6dd168c04444582cd1111111111111111117c7b5af6163da1cd70c88233042d418f3471574152fbce16d7d469e51d4cc393e23c59c4746feb5b8117552d6494aecb361da3715cf514aca86e1db46c3bc2d1161c72e63852df222d734ea9998dc88ed37f4f72b6c4fa6dc2987eb4d0c02a6ed2b7d61a6039361e1ac48ccf567ef59969ab0b533f0a5e6f5494bfeaa9e8a6958e8b63dae6b091d6366e5c44769cca94a3b6505c5c650c2d23680757877792e4adbb57d030445e1e0ec246be07bfcd75b61cd37e04bb6ab2a2b2a2d531d9ab59164dcfb4dcdbef216c4b757515c6919576faba7aba77fa32c1207b1dd446c5c0ab62fc9ff14d758348141431ccf3417399b4d51067e692ed8d7e5c41cb6f0cc73ac6e1c9b8d91ba481c7235e0af96fe524af91b1ced1af5642ebd45f1ae0e19b483d4beaa72b8a222222222222222f2e735a337101117a5e647b5833715424a9e660ef2addce2e39b8e65625cb6b62276af734ae90f06f054d14dd82d85c5b5750df346d8da79fa57d630c8ec059cb2b20664abdb05079341cb4adca5906e3f547052688a518d0c180abd2c8e91c5ce4444592d6888888888888888888888888888888888888be3d8d918e63dad731c327348cc11c0ae63d277c9bab457d45cb04d653ba964717fcdf504b5d167f558ec8870e00e440e72ba75174d3564b4ae2633b573d452c5500090670bf3eef3a3fc69699b92acc3771273c83a188ccc3fee66616c5d05e8c6f31e22a7c498828a4a0a7a33af4f04cdd5925932d84b77b40dfb723980babee56aa7abcde3e8a5fb406feb0b1eadb7d55213cac64b3edb7685bab6ff5724263d1033a8919fe059dbac344d984ba44e358071b7e55b0241cc120f42a8da8907383d6a922abab79683b55c8aa3cecf715f454b79da55aa2fba4561cd355d1aa6f334af26a8f333de55ba26914e69aaaba791dcf9752a449273273288be2cc0036220049c80cc9577436eaaab20c6cd567db76c1ff006b22b75ae9e8f2765ca4bf6c8ddd5c16d8e073f82e69eb238b56d2ac2cf6739b67ac6f4b633f9fe8a751148c71860c050734cf99d9722222cd6a444444444444444444444444444444444444444444444444458a62dbbb9d23adf4cfc9add92b8739fb2a7af959e436d96707cfcb559da3bbf5ee5af492e2492493b492aadca3b8ba268a78ceb3b787678a96b653079e75dbb62ab1d44ace7d61d2ab32ada7d2691d4aeb0f52b6591f3c8d0e6b3cd008d849ff00f7c5494d6ba2976f25a878b0e5ff004ab74f5b551b7fb5dabbf5a9396a2363f44850e2a223f5f2eb5eb958ff00a8cf7abc92c511f573bdbda00fe8a3ee56e344c638ca1e1c72f4725dbfd6aa1a3fb9817d64b13ce01d6aa72b1ff51bef5e4d4443ebe7d4179b65b8d6b1ee1286069cbd1cd484762887ac9deeea007ea9fd66a1c3fb5a11f2c4c38275a8d7d5b47a2d27af62f31f95d53b561638f646cf7a9f86d94516d10879e2f39abb680d00340007305cb2d5554da9efc0eed4b43ab1a3a23cd7ac36ea9a6805355c8d70fe5f396f466a6942296a5939581ae3bf71eb568b0d697b79879d63670ff8a1aa865da7daaaa222b12e544444444444444444444444444444444444444444444444444444458c63a98ead35383b0973cf80fcd62cb20c727ff52847fe1fccac7d79a5f1e5f5d26787a2b4d034369dab28b24623b6c5c5d9b8f7abd542dfec14ff0076df055d6a68c3428c90e5e4a288c4dea21ed1f052ea23137a887b47c1632f40adb4bf742619f51376878297511867d44dda1e0a5d22e804aafba511116c5ce8af6d6edaf6751564aead9ed0e1fda7c4291b43cb6b198fe6a5ae51961522888afab8111111111111111111111111111111111111111111111111111111161f8e7f7943f723f1158fac831cfef287ee47e22b1f5e6578ebd27156aa1eaed5975bfd829fee9be0abaa16ff0060a7fba6f82aeb06ec0a29fd228a23137a887b47c14ba88c4dea21ed1f058cbd02b752fdd09867d44dda1e0a5d44619f5137687829748ba012abee944445b173a2bab67b41ec1f10ad55d5b3da0f60f885df6beb71f1584bd02a451115fd47a222222222222222222222222222222222222222222222222222222c3f1cfef287ee47e22b1f590639fde50fdc8fc4563ebccaf1d7a4e2ad543d5dab2eb7fb053fdd37c157542dfec14ff74df055d60dd81453fa45144626f510f68f829751189bd443da3e0b197a056ea5fba130cfa89bb43c14ba88c33ea26ed0f052e917402557dd28888b62e745756cf683d83e215aabab67b41ec1f10bbed7d6e3e2b097a0548a222bfa8f444444444444444444444444444444444444444444444444444444587e39fde50fdc8fc4563eb20c73fbca1fb91f88ac7d7995e3af49c55aa87abb565d6ff60a7fba6f82aea85bfd829fee9be0abac1bb028a7f48a288c4dea21ed1f052ea23137a887b47c1632f40add4bf742619f51376878297511867d44dda1e0a5d22e804aafba511116c5ce8aead9ed07b07c42b55756cf683d83e2177dafadc7c5612f40a9144457f51e888888888888888888888888bfffd9	image/jpeg	\N	\N
\.


--
-- Data for Name: work_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.work_sessions (id, issue_id, programmer_id, duration, created_at, started_at, ended_at) FROM stdin;
15	234	1	525	2026-10-28 13:46:59.410738+07	2026-10-28 13:46:59.409+07	2026-10-28 13:55:44.989+07
19	29	1	1981	2026-10-28 13:54:11.500824+07	2026-10-28 13:54:11.499+07	2026-10-28 14:27:12.996+07
20	29	1	6	2026-10-28 14:27:30.715815+07	2026-10-28 14:27:30.715+07	2026-10-28 14:27:36.849+07
21	91	13	544	2026-10-28 15:12:11.593813+07	2026-10-28 15:12:11.592+07	2026-10-28 15:21:15.96+07
22	256	1	0	2026-10-28 15:44:59.703807+07	2026-10-28 15:44:59.703+07	2026-10-28 15:44:59.814+07
23	82	1	3	2026-10-28 15:47:08.95169+07	2026-10-28 15:47:08.95+07	2026-10-28 15:47:11.983+07
24	235	13	43	2026-10-28 16:43:36.164881+07	2026-10-28 16:43:36.163+07	2026-10-28 16:44:19.811+07
25	235	13	84	2026-10-28 16:44:28.244368+07	2026-10-28 16:44:28.243+07	2026-10-28 16:45:52.605+07
26	235	13	12	2026-10-28 16:46:00.158952+07	2026-10-28 16:46:00.157+07	2026-10-28 16:46:12.468+07
27	234	1	3	2026-10-29 11:14:53.972502+07	2026-10-29 11:14:53.971+07	2026-10-29 11:14:57.035+07
16	83	13	174841	2026-10-28 13:52:03.405082+07	2026-10-28 13:52:03.403+07	2026-10-30 14:26:04.714+07
28	233	1	4761	2026-10-30 13:06:46.139912+07	2026-10-30 13:06:46.139+07	2026-10-30 14:26:07.972+07
18	35	1	174723	2026-10-28 13:54:07.330031+07	2026-10-28 13:54:07.328+07	2026-10-30 14:26:10.794+07
17	33	1	174729	2026-10-28 13:54:04.327262+07	2026-10-28 13:54:04.326+07	2026-10-30 14:26:13.539+07
29	203	23	1250	2026-11-02 09:37:51.329149+07	2026-11-02 09:37:51.328+07	2026-11-02 09:58:41.487+07
30	165	13	3	2026-11-02 13:07:25.418463+07	2026-11-02 13:07:25.417+07	2026-11-02 13:07:29.002+07
31	203	23	15	2026-11-03 10:33:03.382635+07	2026-11-03 10:33:03.381+07	2026-11-03 10:33:18.546+07
32	203	23	14	2026-11-03 10:33:51.874807+07	2026-11-03 10:33:51.873+07	2026-11-03 10:34:06.183+07
33	87	1	14	2026-11-03 10:33:54.474154+07	2026-11-03 10:33:54.473+07	2026-11-03 10:34:08.856+07
34	203	23	23	2026-11-03 13:13:15.318893+07	2026-11-03 13:13:15.318+07	2026-11-03 13:13:39.092+07
36	90	13	4	2026-11-03 13:15:13.954072+07	2026-11-03 13:15:13.952+07	2026-11-03 13:15:18.689+07
35	235	13	115	2026-11-03 13:13:43.808147+07	2026-11-03 13:13:43.807+07	2026-11-03 13:15:38.96+07
37	90	13	18	2026-11-03 13:15:23.577012+07	2026-11-03 13:15:23.575+07	2026-11-03 13:15:41.986+07
38	87	1	17	2026-11-03 13:15:26.540067+07	2026-11-03 13:15:26.538+07	2026-11-03 13:15:44.12+07
39	85	1	17	2026-11-03 13:15:29.460831+07	2026-11-03 13:15:29.459+07	2026-11-03 13:15:47.074+07
41	139	13	11	2026-11-03 15:26:49.160786+07	2026-11-03 15:26:49.159+07	2026-11-03 15:27:00.843+07
42	82	1	440290	2026-11-04 09:38:33.780478+07	2026-11-04 09:38:33.779+07	2026-11-09 11:56:44.423+07
40	84	1	513675	2026-11-03 13:15:32.289432+07	2026-11-03 13:15:32.288+07	2026-11-09 11:56:47.644+07
43	138	13	277468	2026-11-06 08:41:42.866575+07	2026-11-06 08:41:42.864+07	2026-11-09 13:46:11.042+07
45	277	1	7	2026-11-09 16:17:29.271552+07	2026-11-09 16:17:29.27+07	2026-11-09 16:17:36.755+07
46	281	13	3	2026-11-10 08:33:50.747731+07	2026-11-10 08:33:50.746+07	2026-11-10 08:33:54.129+07
47	235	13	0	2026-11-16 08:48:58.302074+07	2026-11-16 08:48:58.301+07	2026-11-16 08:48:58.38+07
48	235	13	83001	2026-11-16 09:25:02.619079+07	2026-11-16 09:25:02.617+07	2026-11-17 08:28:24.199+07
49	358	13	1	2026-11-19 16:36:58.82956+07	2026-11-19 16:36:58.828+07	2026-11-19 16:37:00.574+07
50	361	1	3	2026-11-20 08:51:39.059365+07	2026-11-20 08:51:39.057+07	2026-11-20 08:51:42.407+07
51	233	1	92	2026-11-20 09:15:50.169771+07	2026-11-20 09:15:50.168+07	2026-11-20 09:17:22.372+07
52	364	13	1	2026-11-23 09:14:47.559311+07	2026-11-23 09:14:47.557+07	2026-11-23 09:14:49.493+07
53	361	1	108483	2026-11-24 09:04:10.926118+07	2026-11-24 09:04:10.925+07	2026-11-25 15:12:14.045+07
54	371	1	7	2026-11-30 08:51:24.233041+07	2026-11-30 08:51:24.231+07	2026-11-30 08:51:31.939+07
55	371	1	4	2026-11-30 08:51:36.690185+07	2026-11-30 08:51:36.688+07	2026-11-30 08:51:40.7+07
56	370	1	1	2026-11-30 08:52:25.194519+07	2026-11-30 08:52:25.193+07	2026-11-30 08:52:26.897+07
\.


--
-- Name: activity_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.activity_logs_id_seq', 3320, true);


--
-- Name: app_companies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.app_companies_id_seq', 60, true);


--
-- Name: apps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.apps_id_seq', 22, true);


--
-- Name: attachments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.attachments_id_seq', 42, true);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categories_id_seq', 6, true);


--
-- Name: comments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.comments_id_seq', 170, true);


--
-- Name: companies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.companies_id_seq', 7, true);


--
-- Name: issue_priorities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.issue_priorities_id_seq', 6, true);


--
-- Name: issue_statuses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.issue_statuses_id_seq', 66, true);


--
-- Name: issues_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.issues_id_seq', 373, true);


--
-- Name: labels_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.labels_id_seq', 10, true);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.migrations_id_seq', 69, true);


--
-- Name: notification_repeats_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notification_repeats_id_seq', 31, true);


--
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_id_seq', 2247, true);


--
-- Name: password_reset_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.password_reset_tokens_id_seq', 9, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permissions_id_seq', 853, true);


--
-- Name: position_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.position_permissions_id_seq', 2253, true);


--
-- Name: positions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.positions_id_seq', 34, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 44, true);


--
-- Name: rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.rules_id_seq', 303, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 35, true);


--
-- Name: work_sessions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.work_sessions_id_seq', 56, true);


--
-- Name: migrations PK_8c82d7f526340ab734260ea46be; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT "PK_8c82d7f526340ab734260ea46be" PRIMARY KEY (id);


--
-- Name: categories UQ_8b0be371d28245da6e4f4b61878; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT "UQ_8b0be371d28245da6e4f4b61878" UNIQUE (name);


--
-- Name: users UQ_97672ac88f789774dd47f7c8be3; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "UQ_97672ac88f789774dd47f7c8be3" UNIQUE (email);


--
-- Name: activity_logs activity_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_pkey PRIMARY KEY (id);


--
-- Name: app_companies app_companies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.app_companies
    ADD CONSTRAINT app_companies_pkey PRIMARY KEY (id);


--
-- Name: apps apps_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.apps
    ADD CONSTRAINT apps_name_key UNIQUE (name);


--
-- Name: apps apps_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.apps
    ADD CONSTRAINT apps_pkey PRIMARY KEY (id);


--
-- Name: attachments attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attachments
    ADD CONSTRAINT attachments_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: comments comments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_pkey PRIMARY KEY (id);


--
-- Name: companies companies_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_name_key UNIQUE (name);


--
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- Name: help_center_settings help_center_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.help_center_settings
    ADD CONSTRAINT help_center_settings_pkey PRIMARY KEY (id);


--
-- Name: issue_labels issue_labels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_labels
    ADD CONSTRAINT issue_labels_pkey PRIMARY KEY (issue_id, label_id);


--
-- Name: issue_priorities issue_priorities_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_priorities
    ADD CONSTRAINT issue_priorities_name_key UNIQUE (name);


--
-- Name: issue_priorities issue_priorities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_priorities
    ADD CONSTRAINT issue_priorities_pkey PRIMARY KEY (id);


--
-- Name: issue_statuses issue_statuses_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_statuses
    ADD CONSTRAINT issue_statuses_name_key UNIQUE (name);


--
-- Name: issue_statuses issue_statuses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_statuses
    ADD CONSTRAINT issue_statuses_pkey PRIMARY KEY (id);


--
-- Name: issues issues_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT issues_pkey PRIMARY KEY (id);


--
-- Name: labels labels_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.labels
    ADD CONSTRAINT labels_pkey PRIMARY KEY (id);


--
-- Name: notification_repeats notification_repeats_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_repeats
    ADD CONSTRAINT notification_repeats_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_token_hash_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_token_hash_key UNIQUE (token_hash);


--
-- Name: permissions permissions_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_code_key UNIQUE (code);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: position_permissions position_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.position_permissions
    ADD CONSTRAINT position_permissions_pkey PRIMARY KEY (id);


--
-- Name: position_permissions position_permissions_position_id_permission_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.position_permissions
    ADD CONSTRAINT position_permissions_position_id_permission_key UNIQUE (position_id, permission);


--
-- Name: positions positions_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.positions
    ADD CONSTRAINT positions_name_key UNIQUE (name);


--
-- Name: positions positions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.positions
    ADD CONSTRAINT positions_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_role_permission_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_permission_key UNIQUE (role_id, permission);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: rules rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rules
    ADD CONSTRAINT rules_pkey PRIMARY KEY (id);


--
-- Name: users track_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT track_pkey PRIMARY KEY (id);


--
-- Name: work_sessions work_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_sessions
    ADD CONSTRAINT work_sessions_pkey PRIMARY KEY (id);


--
-- Name: idx_app_companies_app_company; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_app_companies_app_company ON public.app_companies USING btree (app_id, company_id);


--
-- Name: idx_app_companies_app_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_app_companies_app_id ON public.app_companies USING btree (app_id);


--
-- Name: idx_app_companies_company_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_app_companies_company_id ON public.app_companies USING btree (company_id);


--
-- Name: idx_issues_app_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_issues_app_id ON public.issues USING btree (app_id);


--
-- Name: idx_issues_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_issues_deleted_at ON public.issues USING btree (deleted_at);


--
-- Name: idx_issues_issue_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_issues_issue_number ON public.issues USING btree (issue_number);


--
-- Name: idx_notification_repeats_due; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notification_repeats_due ON public.notification_repeats USING btree (user_id, next_notify_at) WHERE (resolved_at IS NULL);


--
-- Name: idx_notifications_user_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notifications_user_created ON public.notifications USING btree (user_id, created_at DESC);


--
-- Name: idx_password_reset_tokens_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_password_reset_tokens_user ON public.password_reset_tokens USING btree (user_id);


--
-- Name: idx_rules_trigger; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_rules_trigger ON public.rules USING btree (trigger_key);


--
-- Name: idx_users_company_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_company_id ON public.users USING btree (company_id);


--
-- Name: app_companies app_companies_app_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.app_companies
    ADD CONSTRAINT app_companies_app_id_fkey FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE CASCADE;


--
-- Name: app_companies app_companies_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.app_companies
    ADD CONSTRAINT app_companies_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE CASCADE;


--
-- Name: activity_logs fk_activity_logs_actor; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT fk_activity_logs_actor FOREIGN KEY (actor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: attachments fk_attachments_issue; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attachments
    ADD CONSTRAINT fk_attachments_issue FOREIGN KEY (issue_id) REFERENCES public.issues(id) ON DELETE CASCADE;


--
-- Name: attachments fk_attachments_uploaded_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.attachments
    ADD CONSTRAINT fk_attachments_uploaded_by FOREIGN KEY (uploaded_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: comments fk_comments_issue; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT fk_comments_issue FOREIGN KEY (issue_id) REFERENCES public.issues(id) ON DELETE CASCADE;


--
-- Name: comments fk_comments_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT fk_comments_user FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: issue_labels fk_issue_labels_issue; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_labels
    ADD CONSTRAINT fk_issue_labels_issue FOREIGN KEY (issue_id) REFERENCES public.issues(id) ON DELETE CASCADE;


--
-- Name: issue_labels fk_issue_labels_label; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_labels
    ADD CONSTRAINT fk_issue_labels_label FOREIGN KEY (label_id) REFERENCES public.labels(id) ON DELETE CASCADE;


--
-- Name: issues fk_issue_priority; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT fk_issue_priority FOREIGN KEY (priority_id) REFERENCES public.issue_priorities(id);


--
-- Name: issues fk_issue_status; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT fk_issue_status FOREIGN KEY (status_id) REFERENCES public.issue_statuses(id);


--
-- Name: issues fk_issues_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT fk_issues_category FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE CASCADE;


--
-- Name: issues fk_issues_deleted_by; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT fk_issues_deleted_by FOREIGN KEY (deleted_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: issues fk_issues_programmer; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT fk_issues_programmer FOREIGN KEY (programmer_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: notifications fk_notifications_issue; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notifications_issue FOREIGN KEY (issue_id) REFERENCES public.issues(id) ON DELETE CASCADE;


--
-- Name: notifications fk_notifications_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users fk_user_position; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_user_position FOREIGN KEY (position_id) REFERENCES public.positions(id);


--
-- Name: work_sessions fk_work_sessions_issue; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_sessions
    ADD CONSTRAINT fk_work_sessions_issue FOREIGN KEY (issue_id) REFERENCES public.issues(id);


--
-- Name: work_sessions fk_work_sessions_programmer; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.work_sessions
    ADD CONSTRAINT fk_work_sessions_programmer FOREIGN KEY (programmer_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: issues issues_app_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT issues_app_id_fkey FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;


--
-- Name: issues issues_label_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issues
    ADD CONSTRAINT issues_label_id_fkey FOREIGN KEY (label_id) REFERENCES public.labels(id);


--
-- Name: notification_repeats notification_repeats_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_repeats
    ADD CONSTRAINT notification_repeats_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: password_reset_tokens password_reset_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: position_permissions position_permissions_position_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.position_permissions
    ADD CONSTRAINT position_permissions_position_id_fkey FOREIGN KEY (position_id) REFERENCES public.positions(id) ON DELETE CASCADE;


--
-- Name: positions positions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.positions
    ADD CONSTRAINT positions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: rules rules_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rules
    ADD CONSTRAINT rules_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: users users_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE RESTRICT;


--
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- PostgreSQL database dump complete
--

\unrestrict Cor2eikUSIvaEUkChrIYnBTZEFYB989isrtJKmqcckkxi76TuZX53lIW0BH30yZ

