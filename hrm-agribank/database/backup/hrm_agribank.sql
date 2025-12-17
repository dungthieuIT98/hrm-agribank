--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

-- Started on 2025-12-03 15:11:27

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
-- TOC entry 5 (class 2615 OID 19551)
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO postgres;

--
-- TOC entry 5125 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA public IS '';


--
-- TOC entry 872 (class 1247 OID 19578)
-- Name: AttendanceStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."AttendanceStatus" AS ENUM (
    'ON_TIME',
    'LATE',
    'ABSENT'
);


ALTER TYPE public."AttendanceStatus" OWNER TO postgres;

--
-- TOC entry 929 (class 1247 OID 28584)
-- Name: AuditAction; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."AuditAction" AS ENUM (
    'LOGIN',
    'LOGOUT',
    'ACTIVATE_ACCOUNT',
    'CREATE',
    'UPDATE',
    'DELETE',
    'CHECK_IN',
    'CHECK_OUT',
    'APPROVE',
    'REJECT',
    'GENERATE_PAYROLL',
    'UPDATE_STATUS',
    'PAY'
);


ALTER TYPE public."AuditAction" OWNER TO postgres;

--
-- TOC entry 926 (class 1247 OID 28560)
-- Name: AuditModule; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."AuditModule" AS ENUM (
    'AUTH',
    'EMPLOYEE',
    'DEPARTMENT',
    'POSITION',
    'ATTENDANCE',
    'WORKSCHEDULE',
    'SHIFT',
    'PAYROLL',
    'REWARD_PENALTY',
    'REQUEST',
    'NOTIFICATION',
    'CHAT'
);


ALTER TYPE public."AuditModule" OWNER TO postgres;

--
-- TOC entry 932 (class 1247 OID 28612)
-- Name: AuditStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."AuditStatus" AS ENUM (
    'SUCCESS',
    'FAILED'
);


ALTER TYPE public."AuditStatus" OWNER TO postgres;

--
-- TOC entry 938 (class 1247 OID 30236)
-- Name: ChatRoomType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ChatRoomType" AS ENUM (
    'COMPANY_WIDE',
    'DEPARTMENT_HRM',
    'DIRECT_MESSAGE'
);


ALTER TYPE public."ChatRoomType" OWNER TO postgres;

--
-- TOC entry 920 (class 1247 OID 19794)
-- Name: EmployeeType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."EmployeeType" AS ENUM (
    'FULL_TIME',
    'PART_TIME'
);


ALTER TYPE public."EmployeeType" OWNER TO postgres;

--
-- TOC entry 875 (class 1247 OID 19586)
-- Name: NotificationType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."NotificationType" AS ENUM (
    'SYSTEM',
    'PAYROLL',
    'ATTENDANCE',
    'REQUEST',
    'SHIFT',
    'CHAT'
);


ALTER TYPE public."NotificationType" OWNER TO postgres;

--
-- TOC entry 869 (class 1247 OID 19570)
-- Name: RequestStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."RequestStatus" AS ENUM (
    'PENDING',
    'APPROVED',
    'REJECTED'
);


ALTER TYPE public."RequestStatus" OWNER TO postgres;

--
-- TOC entry 878 (class 1247 OID 19598)
-- Name: RewardPenaltyType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."RewardPenaltyType" AS ENUM (
    'REWARD',
    'PENALTY'
);


ALTER TYPE public."RewardPenaltyType" OWNER TO postgres;

--
-- TOC entry 866 (class 1247 OID 19562)
-- Name: Role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."Role" AS ENUM (
    'ADMIN',
    'HR',
    'EMPLOYEE'
);


ALTER TYPE public."Role" OWNER TO postgres;

--
-- TOC entry 923 (class 1247 OID 19800)
-- Name: ShiftType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ShiftType" AS ENUM (
    'MORNING',
    'AFTERNOON',
    'FULL_DAY'
);


ALTER TYPE public."ShiftType" OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 218 (class 1259 OID 19603)
-- Name: Account; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Account" (
    id text NOT NULL,
    username text NOT NULL,
    password text NOT NULL,
    role public."Role" DEFAULT 'EMPLOYEE'::public."Role" NOT NULL,
    "employeeId" text,
    "isActive" boolean DEFAULT true NOT NULL,
    "lastLogin" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Account" OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 19657)
-- Name: Attendance; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Attendance" (
    id text NOT NULL,
    "employeeId" text NOT NULL,
    date timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "checkInTime" timestamp(3) without time zone,
    "checkOutTime" timestamp(3) without time zone,
    status public."AttendanceStatus" DEFAULT 'ON_TIME'::public."AttendanceStatus" NOT NULL,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "earlyMinutes" integer DEFAULT 0 NOT NULL,
    "lateMinutes" integer DEFAULT 0 NOT NULL
);


ALTER TABLE public."Attendance" OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 28617)
-- Name: AuditLog; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."AuditLog" (
    id text NOT NULL,
    "actorAccountId" text,
    "actorEmployeeId" text,
    "actorUsername" text,
    "actorRole" public."Role",
    module public."AuditModule" NOT NULL,
    action public."AuditAction" NOT NULL,
    "entityName" text,
    "entityId" text,
    description text,
    "beforeData" jsonb,
    "afterData" jsonb,
    "changedFields" jsonb,
    "ipAddress" text,
    "userAgent" text,
    status public."AuditStatus" DEFAULT 'SUCCESS'::public."AuditStatus" NOT NULL,
    "errorMessage" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."AuditLog" OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 30264)
-- Name: ChatMessage; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ChatMessage" (
    id text NOT NULL,
    "roomId" text NOT NULL,
    "senderId" text NOT NULL,
    content text NOT NULL,
    "isRead" boolean DEFAULT false NOT NULL,
    "readAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."ChatMessage" OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 30247)
-- Name: ChatRoom; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ChatRoom" (
    id text NOT NULL,
    "departmentId" text,
    name text NOT NULL,
    type public."ChatRoomType" DEFAULT 'DEPARTMENT_HRM'::public."ChatRoomType" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."ChatRoom" OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 30256)
-- Name: ChatRoomParticipant; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."ChatRoomParticipant" (
    id text NOT NULL,
    "roomId" text NOT NULL,
    "employeeId" text NOT NULL,
    "joinedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "lastReadAt" timestamp(3) without time zone
);


ALTER TABLE public."ChatRoomParticipant" OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 19623)
-- Name: Department; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Department" (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Department" OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 19613)
-- Name: Employee; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Employee" (
    id text NOT NULL,
    "fullName" text NOT NULL,
    gender text,
    "dateOfBirth" timestamp(3) without time zone,
    phone text,
    email text,
    address text,
    "positionId" text,
    "departmentId" text,
    "startDate" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP,
    status text DEFAULT 'working'::text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "employeeCode" text NOT NULL,
    "hourlyRate" double precision,
    "salaryCoefficient" double precision DEFAULT 1.0,
    type public."EmployeeType" DEFAULT 'FULL_TIME'::public."EmployeeType" NOT NULL
);


ALTER TABLE public."Employee" OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 19712)
-- Name: Notification; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Notification" (
    id text NOT NULL,
    "employeeId" text NOT NULL,
    type public."NotificationType" NOT NULL,
    title text NOT NULL,
    content text NOT NULL,
    "isRead" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Notification" OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 19678)
-- Name: Payment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Payment" (
    id text NOT NULL,
    "payrollId" text NOT NULL,
    "paidDate" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    amount double precision NOT NULL,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."Payment" OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 19667)
-- Name: Payroll; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Payroll" (
    id text NOT NULL,
    "employeeId" text NOT NULL,
    month integer NOT NULL,
    year integer NOT NULL,
    bonus double precision DEFAULT 0,
    "totalSalary" double precision NOT NULL,
    status text DEFAULT 'pending'::text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    allowance double precision DEFAULT 0,
    "baseSalary" double precision,
    "overtimeHours" double precision DEFAULT 0 NOT NULL,
    "salaryCoefficient" double precision,
    "standardWorkHours" double precision DEFAULT 0 NOT NULL,
    "totalOTAmount" double precision DEFAULT 0 NOT NULL,
    "totalWorkAmount" double precision DEFAULT 0 NOT NULL,
    "actualWorkDays" double precision DEFAULT 0,
    "insuranceDeduction" double precision DEFAULT 0,
    "otherDeduction" double precision DEFAULT 0,
    "salaryV1" double precision DEFAULT 0,
    "salaryV2" double precision DEFAULT 0,
    "taxDeduction" double precision DEFAULT 0
);


ALTER TABLE public."Payroll" OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 19631)
-- Name: Position; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Position" (
    id text NOT NULL,
    title text NOT NULL,
    "baseSalary" double precision NOT NULL,
    allowance double precision DEFAULT 0,
    "gradeLevel" integer,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    description text,
    "businessSalary" double precision DEFAULT 0
);


ALTER TABLE public."Position" OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 19695)
-- Name: Request; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Request" (
    id text NOT NULL,
    "employeeId" text NOT NULL,
    "requestTypeId" text NOT NULL,
    reason text,
    "startDate" timestamp(3) without time zone,
    "endDate" timestamp(3) without time zone,
    status public."RequestStatus" DEFAULT 'PENDING'::public."RequestStatus" NOT NULL,
    "approvedById" text,
    "approvedDate" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Request" OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 19704)
-- Name: RequestType; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RequestType" (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."RequestType" OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 19687)
-- Name: RewardPenalty; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."RewardPenalty" (
    id text NOT NULL,
    "employeeId" text NOT NULL,
    type public."RewardPenaltyType" NOT NULL,
    reason text,
    amount double precision NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."RewardPenalty" OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 19640)
-- Name: Shift; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."Shift" (
    id text NOT NULL,
    name text NOT NULL,
    "startTime" time without time zone NOT NULL,
    "endTime" time without time zone NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    type public."ShiftType" NOT NULL
);


ALTER TABLE public."Shift" OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 19648)
-- Name: WorkSchedule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."WorkSchedule" (
    id text NOT NULL,
    "employeeId" text NOT NULL,
    "shiftId" text,
    date timestamp(3) without time zone NOT NULL,
    status public."RequestStatus" DEFAULT 'PENDING'::public."RequestStatus" NOT NULL,
    "approvedById" text,
    "approvedDate" timestamp(3) without time zone,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."WorkSchedule" OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 19552)
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public._prisma_migrations OWNER TO postgres;

--
-- TOC entry 5103 (class 0 OID 19603)
-- Dependencies: 218
-- Data for Name: Account; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Account" (id, username, password, role, "employeeId", "isActive", "lastLogin", "createdAt", "updatedAt") FROM stdin;
118550e5-9c7e-47a6-bba9-12c4a2db4041	admin	$2b$10$K7L1OJ45/4Y2nIvhRVpCe.FGOgOXWi4QKKaRzGbHNyokqtyEW0Yie	ADMIN	\N	t	\N	2025-11-20 14:55:57.166	2025-11-20 14:55:57.166
5e70ac68-e03d-462e-ab09-ff67e4ee9642	admin@agribank.vn	$2a$10$yHVS6Iw7BJ241XbqwZbhGuskQQ0ysWtsRocXUVhLKXG/Nz751B0w.	ADMIN	\N	t	\N	2025-11-20 14:59:33.301	2025-11-20 14:59:33.301
3f80131e-8085-48b0-ac72-c8d9bec0c15c	a@agribank.com	$2b$10$hSVgcGeu9ezzGcceGNmrsuH2mJEvF222WWHGnBurQLxD/2tVYjdqa	EMPLOYEE	503d0ed0-78ce-49c4-becc-73cc90048568	t	\N	2025-11-21 13:54:34.617	2025-11-21 13:54:34.617
94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin@agribank.com	$2b$10$OkQP75wj1KJnlTdjzHcDmeEFrBtTUKL4/rwh4O2.HOvpeHdogeC4y	ADMIN	admin-employee-id-001	t	\N	2025-11-21 09:49:56.575	2025-11-21 14:42:52.56
2523bb73-d0c9-44a9-be60-0bb5c9fff632	b@agribank.com	$2b$10$V2p2IkLecQHHoeSlEiOPAeGe01ssAD0C/VJPRO/p8/KEynxQJzjb2	EMPLOYEE	51698869-f0f4-4f12-8035-4ec5e48e797e	t	\N	2025-11-25 02:46:35.155	2025-11-25 02:46:35.155
adf17864-6955-493c-9d2b-11ec6719f65a	c@agribank.com	$2b$10$yGzubyRQ535S0Ulgtzc.2.5epB/Pf4HRPA34cgt7XWZb0sv9vPr0C	EMPLOYEE	49f6605c-e52a-4e5f-9462-ad1d23b7a599	t	\N	2025-12-03 03:59:14.653	2025-12-03 03:59:14.653
\.


--
-- TOC entry 5109 (class 0 OID 19657)
-- Dependencies: 224
-- Data for Name: Attendance; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Attendance" (id, "employeeId", date, "checkInTime", "checkOutTime", status, note, "createdAt", "updatedAt", "earlyMinutes", "lateMinutes") FROM stdin;
7ced051c-0027-4399-8dd9-49ac7459204f	503d0ed0-78ce-49c4-becc-73cc90048568	2025-11-24 17:00:00	2025-11-25 08:53:24.513	2025-11-25 08:53:54.366	LATE	\N	2025-11-25 08:53:24.534	2025-11-25 08:53:54.378	126	443
8ae9ae70-f73e-4e2c-9524-9b615569353d	51698869-f0f4-4f12-8035-4ec5e48e797e	2025-11-24 17:00:00	2025-11-25 08:57:42.222	2025-11-25 08:57:47.061	LATE	\N	2025-11-25 08:57:42.238	2025-11-25 08:57:47.071	122	447
3168513f-6bdf-4cc2-b12c-22c968792f93	503d0ed0-78ce-49c4-becc-73cc90048568	2025-11-25 17:00:00	2025-11-26 08:14:24.602	\N	LATE	\N	2025-11-26 08:14:24.631	2025-11-26 08:14:24.631	0	404
c58062d4-55fe-4fb1-8ac2-a53b12a3ee83	admin-employee-id-001	2025-11-28 17:00:00	2025-11-29 11:11:10.483	2025-11-29 11:11:16.834	LATE	\N	2025-11-29 11:11:10.501	2025-11-29 11:11:16.849	0	581
8cbcd13f-718e-4ce3-88bd-8719ae2fb232	503d0ed0-78ce-49c4-becc-73cc90048568	2025-12-02 17:00:00	2025-12-03 01:26:38.463	\N	ON_TIME	\N	2025-12-03 01:26:38.486	2025-12-03 01:26:38.486	0	0
1466c554-5c51-4486-a042-96d5527fdb89	49f6605c-e52a-4e5f-9462-ad1d23b7a599	2025-12-02 17:00:00	2025-12-03 04:00:52.19	\N	LATE	\N	2025-12-03 04:00:52.201	2025-12-03 04:00:52.201	0	0
\.


--
-- TOC entry 5116 (class 0 OID 28617)
-- Dependencies: 231
-- Data for Name: AuditLog; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."AuditLog" (id, "actorAccountId", "actorEmployeeId", "actorUsername", "actorRole", module, action, "entityName", "entityId", description, "beforeData", "afterData", "changedFields", "ipAddress", "userAgent", status, "errorMessage", "createdAt") FROM stdin;
62353953-4c29-468b-a4e9-a92e2b01a8c8	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 05:03:53.018
93cc7549-60cf-4ea6-80b6-caf52cd11e51	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 05:05:05.063
d43852c1-fd63-4693-993d-8f5399bf0c55	\N	\N	\N	\N	POSITION	CREATE	Position	b9afe8ce-abc1-4a18-9531-47080b71eba0	Tạo chức danh Senior Developer	\N	{"id": "b9afe8ce-abc1-4a18-9531-47080b71eba0", "title": "Senior Developer", "allowance": 200, "createdAt": "2025-11-29T05:08:02.666Z", "updatedAt": "2025-11-29T05:08:02.666Z", "baseSalary": 1500, "gradeLevel": 3, "description": "Mô tả về chức vụ", "businessSalary": 0}	\N	\N	\N	SUCCESS	\N	2025-11-29 05:08:02.69
e02b51a5-28bc-4f5f-b05f-6d69e89774ee	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 05:11:26.321
28e7f4e6-0af6-4e22-bc31-4ffc651a2c94	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 07:36:21.797
89559545-5e81-4a11-a8e0-58385fcfd7ce	\N	\N	\N	\N	POSITION	UPDATE	Position	b9afe8ce-abc1-4a18-9531-47080b71eba0	Cập nhật chức danh Senior Developer NEW	{"id": "b9afe8ce-abc1-4a18-9531-47080b71eba0", "title": "Senior Developer", "allowance": 200, "createdAt": "2025-11-29T05:08:02.666Z", "updatedAt": "2025-11-29T05:08:02.666Z", "baseSalary": 1500, "gradeLevel": 3, "description": "Mô tả về chức vụ", "businessSalary": 0}	{"id": "b9afe8ce-abc1-4a18-9531-47080b71eba0", "title": "Senior Developer NEW", "allowance": 200, "createdAt": "2025-11-29T05:08:02.666Z", "updatedAt": "2025-11-29T07:37:00.556Z", "baseSalary": 1500, "gradeLevel": 3, "description": "Mô tả về chức vụ", "businessSalary": 0}	\N	\N	\N	SUCCESS	\N	2025-11-29 07:37:00.575
de8bdbc4-30b1-4712-8804-266aa8abfd01	\N	\N	\N	\N	POSITION	DELETE	Position	b9afe8ce-abc1-4a18-9531-47080b71eba0	Xóa chức danh với ID b9afe8ce-abc1-4a18-9531-47080b71eba0	{"id": "b9afe8ce-abc1-4a18-9531-47080b71eba0", "title": "Senior Developer NEW", "allowance": 200, "createdAt": "2025-11-29T05:08:02.666Z", "updatedAt": "2025-11-29T07:37:00.556Z", "baseSalary": 1500, "gradeLevel": 3, "description": "Mô tả về chức vụ", "businessSalary": 0}	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 07:41:01.237
9ddef8aa-a8cd-4329-954d-271552d4eeea	admin-employee-id-001	\N	admin@agribank.com	ADMIN	DEPARTMENT	CREATE	Department	89aada25-9b7a-4def-9b01-fd7f6876ea77	Tạo phòng ban dđ	null	{"id": "89aada25-9b7a-4def-9b01-fd7f6876ea77", "name": "dđ", "createdAt": "2025-11-29T07:52:01.242Z", "updatedAt": "2025-11-29T07:52:01.242Z", "description": "dđ"}	null	\N	\N	SUCCESS	\N	2025-11-29 07:52:01.272
285d2244-4b55-43ea-a095-bfaf12585515	admin-employee-id-001	\N	admin@agribank.com	ADMIN	DEPARTMENT	DELETE	Department	89aada25-9b7a-4def-9b01-fd7f6876ea77	Xóa phòng ban với ID 89aada25-9b7a-4def-9b01-fd7f6876ea77	{"id": "89aada25-9b7a-4def-9b01-fd7f6876ea77", "name": "dđ", "createdAt": "2025-11-29T07:52:01.242Z", "updatedAt": "2025-11-29T07:52:01.242Z", "description": "dđ"}	null	null	\N	\N	SUCCESS	\N	2025-11-29 07:52:19.36
dbff08d0-6157-4326-b93d-951c202131f1	admin-employee-id-001	\N	admin@agribank.com	ADMIN	DEPARTMENT	CREATE	Department	e5146c0c-4c52-48cc-96bd-597b46de0d80	Tạo phòng ban aaa	null	{"id": "e5146c0c-4c52-48cc-96bd-597b46de0d80", "name": "aaa", "createdAt": "2025-11-29T11:11:03.574Z", "updatedAt": "2025-11-29T11:11:03.574Z", "description": "aaaa"}	null	\N	\N	SUCCESS	\N	2025-11-29 11:11:03.598
1e6eabd4-2e49-4690-8c08-6567527480b3	\N	\N	\N	\N	ATTENDANCE	CHECK_IN	Attendance	c58062d4-55fe-4fb1-8ac2-a53b12a3ee83	Check-in tạo mới cho nhân sự admin-employee-id-001 ngày 2025-11-28	\N	{"id": "c58062d4-55fe-4fb1-8ac2-a53b12a3ee83", "date": "2025-11-28T17:00:00.000Z", "note": null, "status": "LATE", "employee": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "createdAt": "2025-11-29T11:11:10.501Z", "updatedAt": "2025-11-29T11:11:10.501Z", "employeeId": "admin-employee-id-001", "checkInTime": "2025-11-29T11:11:10.483Z", "lateMinutes": 581, "checkOutTime": null, "earlyMinutes": 0}	\N	\N	\N	SUCCESS	\N	2025-11-29 11:11:10.519
9035c61a-f29b-4262-8898-5cf0c4ec87eb	\N	\N	\N	\N	ATTENDANCE	CHECK_OUT	Attendance	c58062d4-55fe-4fb1-8ac2-a53b12a3ee83	Check-out cho nhân sự admin-employee-id-001 ngày 2025-11-28	{"id": "c58062d4-55fe-4fb1-8ac2-a53b12a3ee83", "date": "2025-11-28T17:00:00.000Z", "note": null, "status": "LATE", "createdAt": "2025-11-29T11:11:10.501Z", "updatedAt": "2025-11-29T11:11:10.501Z", "employeeId": "admin-employee-id-001", "checkInTime": "2025-11-29T11:11:10.483Z", "lateMinutes": 581, "checkOutTime": null, "earlyMinutes": 0}	{"id": "c58062d4-55fe-4fb1-8ac2-a53b12a3ee83", "date": "2025-11-28T17:00:00.000Z", "note": null, "status": "LATE", "employee": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "createdAt": "2025-11-29T11:11:10.501Z", "updatedAt": "2025-11-29T11:11:16.849Z", "employeeId": "admin-employee-id-001", "checkInTime": "2025-11-29T11:11:10.483Z", "lateMinutes": 581, "checkOutTime": "2025-11-29T11:11:16.834Z", "earlyMinutes": 0}	\N	\N	\N	SUCCESS	\N	2025-11-29 11:11:16.862
1baa4d00-058f-4818-8652-eb6db8667c09	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 11:12:39.769
dce04989-0c54-4388-adf4-09ee370738a1	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 14:09:25.406
e5cafb26-942e-4561-bdd0-ada51d8fb0c0	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 14:15:11.796
34c3566f-00bf-49fe-ba1e-a193ae47e9f5	admin-employee-id-001	\N	admin@agribank.com	ADMIN	REQUEST	CREATE	RequestType	2dd37f79-70fb-4865-8fd1-2f681a21fa94	Tạo loại đơn Nghỉ phép có lương	null	{"id": "2dd37f79-70fb-4865-8fd1-2f681a21fa94", "name": "Nghỉ phép có lương", "createdAt": "2025-11-29T14:15:47.424Z", "updatedAt": "2025-11-29T14:15:47.424Z", "description": "Đơn xin nghỉ phép có hưởng lương theo quy định"}	null	\N	\N	SUCCESS	\N	2025-11-29 14:15:47.435
dbbda172-3c12-49c6-a563-ba72a14b827b	3f80131e-8085-48b0-ac72-c8d9bec0c15c	503d0ed0-78ce-49c4-becc-73cc90048568	a@agribank.com	EMPLOYEE	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản a@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-29 15:00:12.236
fc33d8aa-517a-48e3-9205-d3277fbc8b13	\N	\N	\N	\N	AUTH	LOGIN	\N	\N	Đăng nhập thất bại cho username=admin@agribank.vn	\N	\N	\N	\N	\N	FAILED	\N	2025-11-30 02:57:18.675
4db96f92-277d-47fd-aa1c-06c3b2ab8f4b	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-30 02:57:25.943
7cb7dad2-ca4a-4547-ad8e-a41bd27ae753	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-30 03:21:11.496
1f5c8799-32fb-47df-bb17-67c7867c6db9	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-30 03:28:32.357
8c0b981d-11c6-43c5-afab-f849709bf846	3f80131e-8085-48b0-ac72-c8d9bec0c15c	503d0ed0-78ce-49c4-becc-73cc90048568	a@agribank.com	EMPLOYEE	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản a@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-30 03:30:39.784
f081db5b-c99c-4e80-a38a-d78d4686b647	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-30 03:31:16.408
3ef07b9e-84d4-4da5-af94-115180d3a60a	3f80131e-8085-48b0-ac72-c8d9bec0c15c	503d0ed0-78ce-49c4-becc-73cc90048568	a@agribank.com	EMPLOYEE	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản a@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-11-30 03:42:23.014
a936f8e8-b0fb-43a2-b051-6207364e1d15	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-12-02 13:38:44.386
8144f3d3-5d8c-4ae4-a87b-11c0d63f3e2c	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-12-02 13:52:13.321
3428bcea-e706-4cff-9432-7fcbe35e9674	admin-employee-id-001	\N	admin@agribank.com	ADMIN	DEPARTMENT	DELETE	Department	e5146c0c-4c52-48cc-96bd-597b46de0d80	Xóa phòng ban với ID e5146c0c-4c52-48cc-96bd-597b46de0d80	{"id": "e5146c0c-4c52-48cc-96bd-597b46de0d80", "name": "aaa", "createdAt": "2025-11-29T11:11:03.574Z", "updatedAt": "2025-11-29T11:11:03.574Z", "description": "aaaa"}	null	null	\N	\N	SUCCESS	\N	2025-12-02 14:05:42.661
0fe9aabc-7db7-4d86-abb8-cb9801690804	94e4bbd0-2df0-488b-b89b-fd793c5fe4d1	admin-employee-id-001	admin@agribank.com	ADMIN	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản admin@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-12-02 14:17:58.479
df2aacc2-7586-412e-b3bc-4f29191e3480	3f80131e-8085-48b0-ac72-c8d9bec0c15c	503d0ed0-78ce-49c4-becc-73cc90048568	a@agribank.com	EMPLOYEE	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản a@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-12-02 14:18:10.611
57b6ee91-7876-4b56-ac1b-e7be129fbf77	\N	\N	\N	\N	WORKSCHEDULE	APPROVE	WorkSchedule	001479da-7e81-4ecf-beda-88a0211ed1f4	Duyệt lịch làm việc 001479da-7e81-4ecf-beda-88a0211ed1f4 với trạng thái APPROVED	{"id": "001479da-7e81-4ecf-beda-88a0211ed1f4", "date": "2025-11-22T00:00:00.000Z", "note": "Đăng ký qua lịch", "status": "PENDING", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "createdAt": "2025-11-21T13:55:57.868Z", "updatedAt": "2025-11-24T15:02:04.824Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	{"id": "001479da-7e81-4ecf-beda-88a0211ed1f4", "date": "2025-11-22T00:00:00.000Z", "note": "Um", "shift": {"id": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "name": "Cả ngày", "type": "FULL_DAY", "endTime": "1970-01-01T10:00:00.000Z", "createdAt": "2025-11-24T14:59:38.533Z", "startTime": "1970-01-01T00:30:00.000Z", "updatedAt": "2025-11-24T14:59:38.533Z"}, "status": "APPROVED", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-11-21T13:55:57.868Z", "updatedAt": "2025-12-02T14:39:56.424Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-02T14:39:56.421Z"}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:39:56.452
edf9786c-6bfe-4f0d-8ef4-b3003d614019	\N	\N	\N	\N	WORKSCHEDULE	REJECT	WorkSchedule	69d25104-91b7-411c-a94d-613f8df992ac	Duyệt lịch làm việc 69d25104-91b7-411c-a94d-613f8df992ac với trạng thái REJECTED	{"id": "69d25104-91b7-411c-a94d-613f8df992ac", "date": "2025-11-10T00:00:00.000Z", "note": "Đăng ký qua lịch", "status": "PENDING", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "createdAt": "2025-11-26T09:08:30.925Z", "updatedAt": "2025-11-26T09:17:57.824Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "approvedById": null, "approvedDate": null}	{"id": "69d25104-91b7-411c-a94d-613f8df992ac", "date": "2025-11-10T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "name": "Cả ngày", "type": "FULL_DAY", "endTime": "1970-01-01T10:00:00.000Z", "createdAt": "2025-11-24T14:59:38.533Z", "startTime": "1970-01-01T00:30:00.000Z", "updatedAt": "2025-11-24T14:59:38.533Z"}, "status": "REJECTED", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "employee": {"id": "51698869-f0f4-4f12-8035-4ec5e48e797e", "email": "b@agribank.com", "fullName": "NVA", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "a4c0eac9-1d46-45dd-a7a1-6997986bb91f", "name": "Phòng Kế toán"}}, "createdAt": "2025-11-26T09:08:30.925Z", "updatedAt": "2025-12-02T14:41:01.430Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-02T14:41:01.426Z"}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:41:01.436
98a636af-a6fc-47e5-9088-00df6d92440b	\N	\N	\N	\N	WORKSCHEDULE	CREATE	WorkSchedule	f743d8f8-d094-4d84-ba2f-7c9d792d11c6	Tạo lịch làm việc cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568 ngày 2025-12-03	\N	{"id": "f743d8f8-d094-4d84-ba2f-7c9d792d11c6", "date": "2025-12-03T00:00:00.000Z", "note": null, "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:41:53.857Z", "updatedAt": "2025-12-02T14:41:53.857Z", "approvedBy": null, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:41:53.868
66e0d970-285f-4a32-83e2-a78f6a3a84f1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	45aa38d3-d2ef-49a1-97e7-8f0279bde518	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "45aa38d3-d2ef-49a1-97e7-8f0279bde518", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-04", "createdAt": "2025-12-03T01:42:08.622Z", "updatedAt": "2025-12-03T01:42:08.622Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.626
f47ef29e-238d-4f9e-b3c4-00c6a10311aa	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e497d5fb-6598-459b-91d2-0aca1f8fbd29	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "e497d5fb-6598-459b-91d2-0aca1f8fbd29", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-05", "createdAt": "2025-12-03T01:42:08.625Z", "updatedAt": "2025-12-03T01:42:08.625Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.63
55eb0901-207c-4233-87cb-af9127e626f9	\N	\N	\N	\N	WORKSCHEDULE	APPROVE	WorkSchedule	f743d8f8-d094-4d84-ba2f-7c9d792d11c6	Duyệt lịch làm việc f743d8f8-d094-4d84-ba2f-7c9d792d11c6 với trạng thái APPROVED	{"id": "f743d8f8-d094-4d84-ba2f-7c9d792d11c6", "date": "2025-12-03T00:00:00.000Z", "note": null, "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "createdAt": "2025-12-02T14:41:53.857Z", "updatedAt": "2025-12-02T14:41:53.857Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	{"id": "f743d8f8-d094-4d84-ba2f-7c9d792d11c6", "date": "2025-12-03T00:00:00.000Z", "note": null, "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "APPROVED", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:41:53.857Z", "updatedAt": "2025-12-02T14:42:13.823Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-02T14:42:13.821Z"}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:42:13.834
b3b965ec-676e-4652-9164-8da7150c97a8	\N	\N	\N	\N	WORKSCHEDULE	CREATE	WorkSchedule	5c2463f2-a231-43ec-90e6-19bfe555c600	Tạo lịch làm việc cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568 ngày 2025-12-17	\N	{"id": "5c2463f2-a231-43ec-90e6-19bfe555c600", "date": "2025-12-17T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:49:21.369Z", "updatedAt": "2025-12-02T14:49:21.369Z", "approvedBy": null, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:49:21.395
f80e5992-5671-4066-9df8-f6f0a4d82a5e	\N	\N	\N	\N	WORKSCHEDULE	UPDATE	WorkSchedule	5c2463f2-a231-43ec-90e6-19bfe555c600	Cập nhật lịch làm việc 5c2463f2-a231-43ec-90e6-19bfe555c600	{"id": "5c2463f2-a231-43ec-90e6-19bfe555c600", "date": "2025-12-17T00:00:00.000Z", "note": "Đăng ký qua lịch", "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "createdAt": "2025-12-02T14:49:21.369Z", "updatedAt": "2025-12-02T14:49:21.369Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	{"id": "5c2463f2-a231-43ec-90e6-19bfe555c600", "date": "2025-12-17T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "name": "Cả ngày", "type": "FULL_DAY", "endTime": "1970-01-01T10:00:00.000Z", "createdAt": "2025-11-24T14:59:38.533Z", "startTime": "1970-01-01T00:30:00.000Z", "updatedAt": "2025-11-24T14:59:38.533Z"}, "status": "PENDING", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:49:21.369Z", "updatedAt": "2025-12-02T14:49:46.554Z", "approvedBy": null, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:49:46.565
17c17b8d-8b75-47b0-a8f6-3af7501a1bcf	\N	\N	\N	\N	WORKSCHEDULE	CREATE	WorkSchedule	be2b1b5c-521a-413c-8858-beb11ba3a6bd	Tạo lịch làm việc cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568 ngày 2025-12-05	\N	{"id": "be2b1b5c-521a-413c-8858-beb11ba3a6bd", "date": "2025-12-05T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:53:28.301Z", "updatedAt": "2025-12-02T14:53:28.301Z", "approvedBy": null, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:53:28.309
ef96cedb-2dc2-4fdc-b156-6b6837b41243	\N	\N	\N	\N	WORKSCHEDULE	REJECT	WorkSchedule	5c2463f2-a231-43ec-90e6-19bfe555c600	Duyệt lịch làm việc 5c2463f2-a231-43ec-90e6-19bfe555c600 với trạng thái REJECTED	{"id": "5c2463f2-a231-43ec-90e6-19bfe555c600", "date": "2025-12-17T00:00:00.000Z", "note": "Đăng ký qua lịch", "status": "PENDING", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "createdAt": "2025-12-02T14:49:21.369Z", "updatedAt": "2025-12-02T14:49:46.554Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	{"id": "5c2463f2-a231-43ec-90e6-19bfe555c600", "date": "2025-12-17T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "name": "Cả ngày", "type": "FULL_DAY", "endTime": "1970-01-01T10:00:00.000Z", "createdAt": "2025-11-24T14:59:38.533Z", "startTime": "1970-01-01T00:30:00.000Z", "updatedAt": "2025-11-24T14:59:38.533Z"}, "status": "REJECTED", "shiftId": "6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:49:21.369Z", "updatedAt": "2025-12-02T14:54:17.159Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-02T14:54:17.156Z"}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:54:17.165
2fc6c410-0c9b-4a5c-b53f-99fb26d6b7f6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2eab43ce-9a6b-4154-983d-791c6d8693b0	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "2eab43ce-9a6b-4154-983d-791c6d8693b0", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-05", "createdAt": "2025-12-03T01:42:08.622Z", "updatedAt": "2025-12-03T01:42:08.622Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.629
4154d411-cff2-41ac-91ba-f46549233a5e	\N	\N	\N	\N	WORKSCHEDULE	REJECT	WorkSchedule	be2b1b5c-521a-413c-8858-beb11ba3a6bd	Duyệt lịch làm việc be2b1b5c-521a-413c-8858-beb11ba3a6bd với trạng thái REJECTED	{"id": "be2b1b5c-521a-413c-8858-beb11ba3a6bd", "date": "2025-12-05T00:00:00.000Z", "note": "Đăng ký qua lịch", "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "createdAt": "2025-12-02T14:53:28.301Z", "updatedAt": "2025-12-02T14:53:28.301Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": null, "approvedDate": null}	{"id": "be2b1b5c-521a-413c-8858-beb11ba3a6bd", "date": "2025-12-05T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "REJECTED", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}}, "createdAt": "2025-12-02T14:53:28.301Z", "updatedAt": "2025-12-02T14:54:19.391Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-02T14:54:19.388Z"}	\N	\N	\N	SUCCESS	\N	2025-12-02 14:54:19.403
9c7a49c7-9d9a-4ea9-8633-79a221545bcb	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-02T16:16:04.884Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-02 16:16:04.902
683c11fc-76f4-40c0-bf7d-fa49952cf26d	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	e197c444-bd19-4bc6-b893-813d54ce154c	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e197c444-bd19-4bc6-b893-813d54ce154c", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-02T16:16:04.884Z", "updatedAt": "2025-12-02T16:16:04.884Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": 21395850, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 160, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-02 16:16:04.902
e4f8a1f3-b4c8-452a-9623-661313bc792c	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	83b267a0-60b2-426e-8b58-b3922a0a8ce6	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự admin-employee-id-001	\N	{"id": "83b267a0-60b2-426e-8b58-b3922a0a8ce6", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-11-24T16:14:11.644Z", "updatedAt": "2025-12-02T16:16:04.884Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": 0, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 160, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-02 16:16:04.902
1060b356-4035-494d-abec-3502223524ba	\N	\N	\N	\N	PAYROLL	UPDATE_STATUS	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Cập nhật trạng thái bảng lương afde3310-5761-4d81-ba2b-506a971a6dd5 thành approved	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-02T16:16:04.884Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "approved", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T01:22:12.985Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:22:13.007
f0a25f77-e9ef-42ff-aab5-3d23c4ccb3f8	\N	\N	\N	\N	PAYROLL	PAY	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Thanh toán bảng lương 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "approved", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "type": "FULL_TIME", "email": "a@agribank.com", "phone": "0385151409", "gender": "Nam", "status": "working", "address": "Văn Lý", "fullName": "Thiều Tuấn Anh", "createdAt": "2025-11-21T13:54:34.514Z", "startDate": "2025-11-22T00:00:00.000Z", "updatedAt": "2025-11-21T13:54:34.514Z", "hourlyRate": null, "positionId": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "dateOfBirth": "2004-09-14T00:00:00.000Z", "departmentId": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "employeeCode": "EMP769044", "salaryCoefficient": 3}, "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T01:22:12.985Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "paid", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T01:22:16.339Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:22:16.343
51205959-3124-435a-8554-4f46a712533d	503d0ed0-78ce-49c4-becc-73cc90048568	\N	a@agribank.com	EMPLOYEE	REQUEST	CREATE	Request	c5d38e8d-0ad3-4a55-b24a-9a2934ba2777	Tạo đơn Nghỉ phép cho nhân viên Thiều Tuấn Anh	null	{"id": "c5d38e8d-0ad3-4a55-b24a-9a2934ba2777", "reason": "Em xin nghỉ phép", "status": "PENDING", "endDate": "2025-12-03T00:00:00.000Z", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}, "employeeCode": "EMP769044"}, "createdAt": "2025-12-03T01:23:07.306Z", "startDate": "2025-12-03T00:00:00.000Z", "updatedAt": "2025-12-03T01:23:07.306Z", "approvedBy": null, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "requestType": {"id": "0497621a-ef7e-44d0-88dd-0e94b31e3991", "name": "Nghỉ phép", "createdAt": "2025-11-27T04:29:12.853Z", "updatedAt": "2025-11-27T04:29:12.853Z", "description": "Annual Leave"}, "approvedById": null, "approvedDate": null, "requestTypeId": "0497621a-ef7e-44d0-88dd-0e94b31e3991"}	null	\N	\N	SUCCESS	\N	2025-12-03 01:23:07.32
bae8f96a-8c26-4068-bcfd-fe2fc9807cd6	\N	\N	\N	\N	REQUEST	APPROVE	Request	c5d38e8d-0ad3-4a55-b24a-9a2934ba2777	Duyệt đơn c5d38e8d-0ad3-4a55-b24a-9a2934ba2777 với trạng thái APPROVED	{"id": "c5d38e8d-0ad3-4a55-b24a-9a2934ba2777", "reason": "Em xin nghỉ phép", "status": "PENDING", "endDate": "2025-12-03T00:00:00.000Z", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}, "employeeCode": "EMP769044"}, "createdAt": "2025-12-03T01:23:07.306Z", "startDate": "2025-12-03T00:00:00.000Z", "updatedAt": "2025-12-03T01:23:07.306Z", "approvedBy": null, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "requestType": {"id": "0497621a-ef7e-44d0-88dd-0e94b31e3991", "name": "Nghỉ phép", "createdAt": "2025-11-27T04:29:12.853Z", "updatedAt": "2025-11-27T04:29:12.853Z", "description": "Annual Leave"}, "approvedById": null, "approvedDate": null, "requestTypeId": "0497621a-ef7e-44d0-88dd-0e94b31e3991"}	{"id": "c5d38e8d-0ad3-4a55-b24a-9a2934ba2777", "reason": "Em xin nghỉ phép", "status": "APPROVED", "endDate": "2025-12-03T00:00:00.000Z", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh", "position": {"id": "a7fe3dee-b043-4198-9f2e-66c239c00ff4", "title": "Nhân viên"}, "department": {"id": "ca99a3ea-7339-4f2b-8383-d9e049bccdfd", "name": "Phòng Công nghệ"}, "employeeCode": "EMP769044"}, "createdAt": "2025-12-03T01:23:07.306Z", "startDate": "2025-12-03T00:00:00.000Z", "updatedAt": "2025-12-03T01:23:21.602Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "requestType": {"id": "0497621a-ef7e-44d0-88dd-0e94b31e3991", "name": "Nghỉ phép", "createdAt": "2025-11-27T04:29:12.853Z", "updatedAt": "2025-11-27T04:29:12.853Z", "description": "Annual Leave"}, "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-03T01:23:21.600Z", "requestTypeId": "0497621a-ef7e-44d0-88dd-0e94b31e3991"}	null	\N	\N	SUCCESS	\N	2025-12-03 01:23:21.61
460e8328-e06a-4333-8642-bac5d2d57288	\N	\N	\N	\N	ATTENDANCE	CHECK_IN	Attendance	8cbcd13f-718e-4ce3-88bd-8719ae2fb232	Check-in tạo mới cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568 ngày 2025-12-02	\N	{"id": "8cbcd13f-718e-4ce3-88bd-8719ae2fb232", "date": "2025-12-02T17:00:00.000Z", "note": null, "status": "ON_TIME", "employee": {"id": "503d0ed0-78ce-49c4-becc-73cc90048568", "email": "a@agribank.com", "fullName": "Thiều Tuấn Anh"}, "createdAt": "2025-12-03T01:26:38.486Z", "updatedAt": "2025-12-03T01:26:38.486Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "checkInTime": "2025-12-03T01:26:38.463Z", "lateMinutes": 0, "checkOutTime": null, "earlyMinutes": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:26:38.498
56be5e99-9c89-4deb-98a1-3978b24b2df2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	91033710-62fb-4883-8341-d7170f62291a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "91033710-62fb-4883-8341-d7170f62291a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-02", "createdAt": "2025-12-03T01:42:08.537Z", "updatedAt": "2025-12-03T01:42:08.537Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.556
6da3b289-754d-405d-a382-d9b715154ad6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3e7b65f1-2e0f-4fcd-9c6f-c048e31ee54b	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3e7b65f1-2e0f-4fcd-9c6f-c048e31ee54b", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-02", "createdAt": "2025-12-03T01:42:08.536Z", "updatedAt": "2025-12-03T01:42:08.536Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.556
416d3966-567f-427c-8e06-27180763d928	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fe39a3d4-ea2e-4101-bee8-f10ecea6c09a	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "fe39a3d4-ea2e-4101-bee8-f10ecea6c09a", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-03", "createdAt": "2025-12-03T01:42:08.590Z", "updatedAt": "2025-12-03T01:42:08.590Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.591
93b62a74-b0e1-4b86-a2ed-185b8a5dc9c7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	19c9a617-99ee-4bf4-a5f0-eb4cbe3617a4	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "19c9a617-99ee-4bf4-a5f0-eb4cbe3617a4", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-02", "createdAt": "2025-12-03T01:42:08.588Z", "updatedAt": "2025-12-03T01:42:08.588Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.598
028b3ac8-4103-4610-a8ea-e3fb120fe539	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a28087f1-7998-4b2c-bff3-578675faead6	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "a28087f1-7998-4b2c-bff3-578675faead6", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-03", "createdAt": "2025-12-03T01:42:08.591Z", "updatedAt": "2025-12-03T01:42:08.591Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.596
76a5e1c4-159d-4e29-b8b2-2d4ea0f2d8ac	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e1b41393-8595-4f8f-842c-72e6fe0c0f0a	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "e1b41393-8595-4f8f-842c-72e6fe0c0f0a", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-04", "createdAt": "2025-12-03T01:42:08.604Z", "updatedAt": "2025-12-03T01:42:08.604Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.606
69a517d6-1e26-4870-84cc-e5b25792d500	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2e25e58f-6a21-4aef-bc1b-b72b315d13c1	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "2e25e58f-6a21-4aef-bc1b-b72b315d13c1", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-03", "createdAt": "2025-12-03T01:42:08.606Z", "updatedAt": "2025-12-03T01:42:08.606Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.61
a3e9df8e-237e-43ee-b2e2-a3cd42b5c97f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2e5445ab-a4c1-433f-982e-62c5e2f21ba9	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "2e5445ab-a4c1-433f-982e-62c5e2f21ba9", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-04", "createdAt": "2025-12-03T01:42:08.609Z", "updatedAt": "2025-12-03T01:42:08.609Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.613
c34a44be-2fea-4eb7-b59f-e058d222b38f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9bf7befe-4592-4d20-a3b8-420b8279885d	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "9bf7befe-4592-4d20-a3b8-420b8279885d", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-06", "createdAt": "2025-12-03T01:42:08.640Z", "updatedAt": "2025-12-03T01:42:08.640Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.644
4b02d8ae-368f-4952-aa77-7ca1863fae0a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ecf1d90b-7a27-423f-85b8-0c082d1be696	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "ecf1d90b-7a27-423f-85b8-0c082d1be696", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-09", "createdAt": "2025-12-03T01:42:08.657Z", "updatedAt": "2025-12-03T01:42:08.657Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.662
cfe6a234-a9bb-4ef4-8e61-3327d10cdadd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c42eabe5-21f4-4cba-b403-31d957cedd08	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "c42eabe5-21f4-4cba-b403-31d957cedd08", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-11", "createdAt": "2025-12-03T01:42:08.722Z", "updatedAt": "2025-12-03T01:42:08.722Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.724
7990cd8d-7073-460d-ac26-f7e15dc184ee	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	02c05ffc-dfa1-4609-97b5-ad340b748b89	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "02c05ffc-dfa1-4609-97b5-ad340b748b89", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-13", "createdAt": "2025-12-03T01:42:08.741Z", "updatedAt": "2025-12-03T01:42:08.741Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.747
7f0a16de-65ac-4b32-836a-2f827e86ee3c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	14faeabf-61af-4479-9660-39f80c4414fa	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "14faeabf-61af-4479-9660-39f80c4414fa", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-12", "createdAt": "2025-12-03T01:42:08.747Z", "updatedAt": "2025-12-03T01:42:08.747Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.751
06916b51-a78d-4bb9-b197-59a19c2022dd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	704b1390-a94b-4acb-920c-69daab720d98	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "704b1390-a94b-4acb-920c-69daab720d98", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-13", "createdAt": "2025-12-03T01:42:08.785Z", "updatedAt": "2025-12-03T01:42:08.785Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.789
e0082b52-a2ec-46b9-8290-ee601d8d8826	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3f95be86-97bb-4e31-ba42-63588672bc61	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "3f95be86-97bb-4e31-ba42-63588672bc61", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-19", "createdAt": "2025-12-03T01:42:08.842Z", "updatedAt": "2025-12-03T01:42:08.842Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.847
3f32e486-4e21-4b2e-82e0-54ee3623a97f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	aec9934a-dd21-4819-8791-b0fe6cd53a22	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "aec9934a-dd21-4819-8791-b0fe6cd53a22", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-18", "createdAt": "2025-12-03T01:42:08.844Z", "updatedAt": "2025-12-03T01:42:08.844Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.85
55b76c9e-b4c3-40a3-9c1d-a2ed36829176	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0f849a53-bfd3-4722-8d62-de246159c02f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "0f849a53-bfd3-4722-8d62-de246159c02f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-25", "createdAt": "2025-12-03T01:42:08.916Z", "updatedAt": "2025-12-03T01:42:08.916Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.921
1f08cfa7-2e0e-465c-bbaa-603d0aeb05d6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	783e858a-96c3-4788-b36b-0769728f2ea3	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "783e858a-96c3-4788-b36b-0769728f2ea3", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-26", "createdAt": "2025-12-03T01:42:08.932Z", "updatedAt": "2025-12-03T01:42:08.932Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.935
39f9f656-7844-450f-b68f-2257433f2f34	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	72b375e7-1827-41e9-b1ad-600fb89570c7	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "72b375e7-1827-41e9-b1ad-600fb89570c7", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-05", "createdAt": "2025-12-03T01:42:08.640Z", "updatedAt": "2025-12-03T01:42:08.640Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.644
3e0c3a71-9da1-4903-a279-0e22cbc216ef	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	eb4b4828-cb2d-4c4c-9b71-2b042f5baae9	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "eb4b4828-cb2d-4c4c-9b71-2b042f5baae9", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-09", "createdAt": "2025-12-03T01:42:08.657Z", "updatedAt": "2025-12-03T01:42:08.657Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.661
70101e3c-1df5-49ae-bdfc-8cb53aceca83	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	4c74947b-2d3a-4fa9-9452-f62d2f66a633	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "4c74947b-2d3a-4fa9-9452-f62d2f66a633", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-10", "createdAt": "2025-12-03T01:42:08.674Z", "updatedAt": "2025-12-03T01:42:08.674Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.679
f6a831c3-7bb9-400b-a603-8b88c41cf860	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9273471f-e174-4488-b3e8-1c3475668a1f	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "9273471f-e174-4488-b3e8-1c3475668a1f", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-10", "createdAt": "2025-12-03T01:42:08.699Z", "updatedAt": "2025-12-03T01:42:08.699Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.702
cccde46c-ab1a-470a-a2cf-3ecdce9873cb	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a23158ff-fbe2-4f67-b875-694c8352c903	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "a23158ff-fbe2-4f67-b875-694c8352c903", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-11", "createdAt": "2025-12-03T01:42:08.700Z", "updatedAt": "2025-12-03T01:42:08.700Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.703
1ecdd35b-cd69-4d0b-8df2-19fd2ae33144	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	065fde63-812a-4b70-8965-8a8cce79ae6a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "065fde63-812a-4b70-8965-8a8cce79ae6a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-12", "createdAt": "2025-12-03T01:42:08.719Z", "updatedAt": "2025-12-03T01:42:08.719Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.723
7604d02a-6b93-47a7-8fd2-c0ac7e32628e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	732f96fa-b8be-4e71-8560-b45cfd9e2df1	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "732f96fa-b8be-4e71-8560-b45cfd9e2df1", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-12", "createdAt": "2025-12-03T01:42:08.730Z", "updatedAt": "2025-12-03T01:42:08.730Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.735
f515a17b-0f9a-4864-bef5-c7421fbc3d21	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	47c1c6ed-4330-434d-882a-1756dbc237c3	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "47c1c6ed-4330-434d-882a-1756dbc237c3", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-13", "createdAt": "2025-12-03T01:42:08.763Z", "updatedAt": "2025-12-03T01:42:08.763Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.771
46e89498-fe5a-411e-aca7-a4b59a8581b3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	5e65135b-c952-480e-aae2-85482ef93e2a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "5e65135b-c952-480e-aae2-85482ef93e2a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-16", "createdAt": "2025-12-03T01:42:08.788Z", "updatedAt": "2025-12-03T01:42:08.788Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.793
2d7d77a9-b0cc-4a89-8ff3-ec5b0f45e410	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d8161467-9fd4-4b53-8285-5710d3ba986e	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "d8161467-9fd4-4b53-8285-5710d3ba986e", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-16", "createdAt": "2025-12-03T01:42:08.796Z", "updatedAt": "2025-12-03T01:42:08.796Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.802
ad56ad5b-e8e3-4f40-9c1c-fb5d0fe8f4ce	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d582af02-8859-42c4-bccf-62123b060eb9	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "d582af02-8859-42c4-bccf-62123b060eb9", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-17", "createdAt": "2025-12-03T01:42:08.807Z", "updatedAt": "2025-12-03T01:42:08.807Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.811
7dc44bc7-b99d-4701-af59-8b76adc998c2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3db19e3c-c36b-42e7-879f-fc57e7e243de	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3db19e3c-c36b-42e7-879f-fc57e7e243de", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-17", "createdAt": "2025-12-03T01:42:08.819Z", "updatedAt": "2025-12-03T01:42:08.819Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.821
046ca378-3259-4a92-a2a6-e87987f07e18	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	747e6084-fe00-42f1-b0fd-81e80e8a5a2e	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "747e6084-fe00-42f1-b0fd-81e80e8a5a2e", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-18", "createdAt": "2025-12-03T01:42:08.823Z", "updatedAt": "2025-12-03T01:42:08.823Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.827
d3e1a3a0-8e82-4b37-9fe6-5c509022375a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	70c56f1a-80e9-49f7-ab96-49a1fdd86c6d	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "70c56f1a-80e9-49f7-ab96-49a1fdd86c6d", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-18", "createdAt": "2025-12-03T01:42:08.836Z", "updatedAt": "2025-12-03T01:42:08.836Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.839
3b59ce5d-c294-4db2-95de-9debd0975176	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	be3eb826-7a74-4be9-9d4f-743de03b0e54	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "be3eb826-7a74-4be9-9d4f-743de03b0e54", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-19", "createdAt": "2025-12-03T01:42:08.855Z", "updatedAt": "2025-12-03T01:42:08.855Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.858
d05946fe-fc0d-4f03-aa8e-2f66bf1e7066	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0a4ceaed-ee2c-45a9-9b5f-c3ff30c14629	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "0a4ceaed-ee2c-45a9-9b5f-c3ff30c14629", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-20", "createdAt": "2025-12-03T01:42:08.858Z", "updatedAt": "2025-12-03T01:42:08.858Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.861
2b9b2c28-7f00-4939-a090-e502e2825486	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2f6105e9-37cd-4110-a1d9-77056a644c6e	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "2f6105e9-37cd-4110-a1d9-77056a644c6e", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-06", "createdAt": "2025-12-03T01:42:08.640Z", "updatedAt": "2025-12-03T01:42:08.640Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.644
d1b53f41-ac97-40f1-a96f-3a16267e8304	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6826a2d7-5775-4110-9363-af80548fa8f1	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6826a2d7-5775-4110-9363-af80548fa8f1", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-06", "createdAt": "2025-12-03T01:42:08.657Z", "updatedAt": "2025-12-03T01:42:08.657Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.662
5a4f522b-0d5b-420b-9e0b-d11dc26d3774	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	5080d8c2-6099-4a9a-b751-8ac509b9b749	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "5080d8c2-6099-4a9a-b751-8ac509b9b749", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-10", "createdAt": "2025-12-03T01:42:08.675Z", "updatedAt": "2025-12-03T01:42:08.675Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.678
7b6a8e64-c5a4-4527-b7a1-4da85543e299	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0072a181-6c0b-4031-a3f0-6251976e223d	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "0072a181-6c0b-4031-a3f0-6251976e223d", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-09", "createdAt": "2025-12-03T01:42:08.677Z", "updatedAt": "2025-12-03T01:42:08.677Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.682
8d5feebc-f25b-4f24-9d88-5ffcd44695cd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	864c3706-081d-46b8-a484-70b5785a493e	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "864c3706-081d-46b8-a484-70b5785a493e", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-11", "createdAt": "2025-12-03T01:42:08.698Z", "updatedAt": "2025-12-03T01:42:08.698Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.701
a90321eb-363f-4122-aac7-972eeef752a6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	af2e060b-a498-4b82-b87f-4a5a61ab38db	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "af2e060b-a498-4b82-b87f-4a5a61ab38db", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-16", "createdAt": "2025-12-03T01:42:08.807Z", "updatedAt": "2025-12-03T01:42:08.807Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.812
4ecb7f5a-ec44-4176-bd61-740db17f76b1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	994b350b-3a44-491c-924f-0e860eccee17	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "994b350b-3a44-491c-924f-0e860eccee17", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-17", "createdAt": "2025-12-03T01:42:08.823Z", "updatedAt": "2025-12-03T01:42:08.823Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.827
b22b2b06-c7d5-47e2-a6d7-74a65be9af18	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a560201a-54d3-4f85-8568-6ea2c7fc6a8c	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "a560201a-54d3-4f85-8568-6ea2c7fc6a8c", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-20", "createdAt": "2025-12-03T01:42:08.879Z", "updatedAt": "2025-12-03T01:42:08.879Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.884
d60147ae-c4d9-4f91-a4bf-67c1c295b4fd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	4c64d2f8-2cff-44e6-ac4e-e8cbfaf31bb3	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "4c64d2f8-2cff-44e6-ac4e-e8cbfaf31bb3", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-20", "createdAt": "2025-12-03T01:42:08.888Z", "updatedAt": "2025-12-03T01:42:08.888Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.892
642ec79a-7d5a-472b-9c60-8e58528e25a6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	60152cc5-1fe4-4e0b-8c08-be7cbd65554f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "60152cc5-1fe4-4e0b-8c08-be7cbd65554f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-24", "createdAt": "2025-12-03T01:42:08.899Z", "updatedAt": "2025-12-03T01:42:08.899Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.902
44984729-161d-49c8-92ef-3411e0ac1b64	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	e197c444-bd19-4bc6-b893-813d54ce154c	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e197c444-bd19-4bc6-b893-813d54ce154c", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-02T16:16:04.884Z", "updatedAt": "2025-12-03T01:42:08.975Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": 21395850, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 160, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.981
23c3dc29-51c0-4cd8-9825-c679bd5b226b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	bcbfb28b-b1d6-48f1-8103-5925ba8fb0bd	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "bcbfb28b-b1d6-48f1-8103-5925ba8fb0bd", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-19", "createdAt": "2025-12-03T01:42:08.862Z", "updatedAt": "2025-12-03T01:42:08.862Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.869
a3c006fc-d302-4821-a950-cfa36c6cfbc3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	35370045-8d21-4487-9c5a-eaf1d10d463b	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "35370045-8d21-4487-9c5a-eaf1d10d463b", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-23", "createdAt": "2025-12-03T01:42:08.883Z", "updatedAt": "2025-12-03T01:42:08.883Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.886
61fb4ca9-26a1-4506-b109-9861a82fe22d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	28605272-4a45-4290-ada2-8982d9fda276	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "28605272-4a45-4290-ada2-8982d9fda276", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-23", "createdAt": "2025-12-03T01:42:08.899Z", "updatedAt": "2025-12-03T01:42:08.899Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.901
7ca1fe35-c08b-49cb-87bf-a6a067e6c9a6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	063dcdb7-4fd6-4a10-bc24-13b48fe2970e	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "063dcdb7-4fd6-4a10-bc24-13b48fe2970e", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-23", "createdAt": "2025-12-03T01:42:08.904Z", "updatedAt": "2025-12-03T01:42:08.904Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.908
c3aa574e-fc8e-4625-a17a-cb595acd7a16	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1c9340a6-818a-4bf4-bbd7-c86a61b3bf3a	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "1c9340a6-818a-4bf4-bbd7-c86a61b3bf3a", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-26", "createdAt": "2025-12-03T01:42:08.916Z", "updatedAt": "2025-12-03T01:42:08.916Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.921
46c7f273-da01-4cd5-9303-be78ce782370	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2ffbe443-75eb-424a-960e-162735937e98	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "2ffbe443-75eb-424a-960e-162735937e98", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-25", "createdAt": "2025-12-03T01:42:08.921Z", "updatedAt": "2025-12-03T01:42:08.921Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.923
83aea92a-e09f-43f3-944c-b0e2ac691ec6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2f45101e-9823-4f7b-9888-48f296897dd0	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "2f45101e-9823-4f7b-9888-48f296897dd0", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-27", "createdAt": "2025-12-03T01:42:08.933Z", "updatedAt": "2025-12-03T01:42:08.933Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.935
09eb12cf-4eb5-49d0-8e61-849dec51cfa4	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a22b9215-19a2-4a9e-8c89-2ae6f82e7fc9	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "a22b9215-19a2-4a9e-8c89-2ae6f82e7fc9", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-26", "createdAt": "2025-12-03T01:42:08.934Z", "updatedAt": "2025-12-03T01:42:08.934Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.936
70d04bec-4af5-4326-944e-4a79dafb5ee0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	500ab48d-eead-4c8a-aea8-ff3ffb98ff36	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "500ab48d-eead-4c8a-aea8-ff3ffb98ff36", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-27", "createdAt": "2025-12-03T01:42:08.945Z", "updatedAt": "2025-12-03T01:42:08.945Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.948
229b744d-5ff8-4e8c-ac81-66fc1e71f59e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1205bedb-bc13-4811-b6f3-55e5158c6103	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "1205bedb-bc13-4811-b6f3-55e5158c6103", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-27", "createdAt": "2025-12-03T01:42:08.948Z", "updatedAt": "2025-12-03T01:42:08.948Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.952
2076041a-1264-41cf-9c2d-6a5b004b7fe5	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T01:42:08.956Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.974
c96170ee-07be-48db-b64b-d8fe4fc58fb4	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	83b267a0-60b2-426e-8b58-b3922a0a8ce6	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự admin-employee-id-001	\N	{"id": "83b267a0-60b2-426e-8b58-b3922a0a8ce6", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-11-24T16:14:11.644Z", "updatedAt": "2025-12-03T01:42:08.975Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": 0, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 160, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:42:08.981
e928fd42-15ce-4dbe-b33a-5b30d820f909	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T01:55:10.986Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:55:10.999
af476f83-3ad6-4649-ac22-963a48c68771	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	83b267a0-60b2-426e-8b58-b3922a0a8ce6	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự admin-employee-id-001	\N	{"id": "83b267a0-60b2-426e-8b58-b3922a0a8ce6", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-11-24T16:14:11.644Z", "updatedAt": "2025-12-03T01:55:10.986Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": 0, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 160, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:55:10.999
b8e43986-7261-454d-b0e5-6ef53f4f3845	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	e197c444-bd19-4bc6-b893-813d54ce154c	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e197c444-bd19-4bc6-b893-813d54ce154c", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-02T16:16:04.884Z", "updatedAt": "2025-12-03T01:55:10.986Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": 21395850, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 160, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:55:11
4a715f55-d31d-48c8-b078-cd6591f67d09	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	38c785f1-98f3-4cdf-8b84-833700f6d7ab	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "38c785f1-98f3-4cdf-8b84-833700f6d7ab", "type": "PENALTY", "amount": 581000, "reason": "Đi muộn 581 phút ngày 2025-11-28", "createdAt": "2025-12-03T01:57:45.321Z", "updatedAt": "2025-12-03T01:57:45.321Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.329
9f67414c-4d53-48c1-8e14-146ac245ec36	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b1a8a59b-03c4-49dd-895c-9d1089d853e5	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "b1a8a59b-03c4-49dd-895c-9d1089d853e5", "type": "PENALTY", "amount": 447000, "reason": "Đi muộn 447 phút ngày 2025-11-24", "createdAt": "2025-12-03T01:57:45.321Z", "updatedAt": "2025-12-03T01:57:45.321Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.329
9b4650ea-2a02-40b6-a8c7-a6b273f6ac22	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a0e0dee8-79ca-499b-8767-f7af7abb9152	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "a0e0dee8-79ca-499b-8767-f7af7abb9152", "type": "PENALTY", "amount": 443000, "reason": "Đi muộn 443 phút ngày 2025-11-24", "createdAt": "2025-12-03T01:57:45.321Z", "updatedAt": "2025-12-03T01:57:45.321Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.329
034757bd-f779-4274-9ebf-60d67ef18d88	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	93c537cb-651e-4c1c-82a5-c3d8dda9ca0b	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "93c537cb-651e-4c1c-82a5-c3d8dda9ca0b", "type": "PENALTY", "amount": 126000, "reason": "Về sớm 126 phút ngày 2025-11-24", "createdAt": "2025-12-03T01:57:45.346Z", "updatedAt": "2025-12-03T01:57:45.346Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.347
a756924b-6439-4e85-b8a5-226aeae627b8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b30c7f68-5202-4524-b7b1-8eb73114465d	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "b30c7f68-5202-4524-b7b1-8eb73114465d", "type": "PENALTY", "amount": 122000, "reason": "Về sớm 122 phút ngày 2025-11-24", "createdAt": "2025-12-03T01:57:45.346Z", "updatedAt": "2025-12-03T01:57:45.346Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.348
21bfd2e7-d59f-44a8-aa0c-c3325c38b00d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	5ca7aa5d-0923-4cf8-9698-40dfc941d294	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5ca7aa5d-0923-4cf8-9698-40dfc941d294", "type": "PENALTY", "amount": 404000, "reason": "Đi muộn 404 phút ngày 2025-11-25", "createdAt": "2025-12-03T01:57:45.354Z", "updatedAt": "2025-12-03T01:57:45.354Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.356
3c065f39-ee08-4553-8072-3db76581bade	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	83b267a0-60b2-426e-8b58-b3922a0a8ce6	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự admin-employee-id-001	\N	{"id": "83b267a0-60b2-426e-8b58-b3922a0a8ce6", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-11-24T16:14:11.644Z", "updatedAt": "2025-12-03T01:57:45.372Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": 0, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 160, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.376
46d581ad-9efe-4f74-b29a-517b8afd027b	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	e197c444-bd19-4bc6-b893-813d54ce154c	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e197c444-bd19-4bc6-b893-813d54ce154c", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-02T16:16:04.884Z", "updatedAt": "2025-12-03T01:57:45.378Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": 21395850, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 160, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.381
aa760775-9975-4f8f-b722-cf6d2a964f44	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T01:57:45.384Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 27007500, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 0, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 01:57:45.386
f77676ff-d601-44e5-ae0e-3c376a4b81db	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T02:00:51.149Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 670862, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 26336638, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 02:00:51.169
9e1c6d4e-03d7-45f7-bcb6-7e9bb5b63565	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	83b267a0-60b2-426e-8b58-b3922a0a8ce6	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự admin-employee-id-001	\N	{"id": "83b267a0-60b2-426e-8b58-b3922a0a8ce6", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-11-24T16:14:11.644Z", "updatedAt": "2025-12-03T02:00:51.150Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": -581000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 581000, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 160, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 02:00:51.169
31dd1fb1-2249-475f-ba54-a44e271c7a33	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	e197c444-bd19-4bc6-b893-813d54ce154c	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e197c444-bd19-4bc6-b893-813d54ce154c", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-02T16:16:04.884Z", "updatedAt": "2025-12-03T02:00:51.214Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -245879, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 21641729, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 160, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 02:00:51.217
68e8d5ab-72b8-497c-a289-461e9b0cf7c4	adf17864-6955-493c-9d2b-11ec6719f65a	49f6605c-e52a-4e5f-9462-ad1d23b7a599	c@agribank.com	EMPLOYEE	AUTH	LOGIN	\N	\N	Đăng nhập thành công cho tài khoản c@agribank.com	\N	\N	\N	\N	\N	SUCCESS	\N	2025-12-03 03:59:34.836
b449bc8d-6249-4762-bcf4-080feab434f2	\N	\N	\N	\N	WORKSCHEDULE	CREATE	WorkSchedule	22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a	Tạo lịch làm việc cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599 ngày 2025-12-03	\N	{"id": "22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a", "date": "2025-12-03T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "email": "c@agribank.com", "fullName": "Tuan Anh Thieu", "position": {"id": "89329dfc-095c-4328-8528-3008e35fa5d3", "title": "Thực tập sinh"}, "department": {"id": "a4c0eac9-1d46-45dd-a7a1-6997986bb91f", "name": "Phòng Kế toán"}}, "createdAt": "2025-12-03T04:00:10.850Z", "updatedAt": "2025-12-03T04:00:10.850Z", "approvedBy": null, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "approvedById": null, "approvedDate": null}	\N	\N	\N	SUCCESS	\N	2025-12-03 04:00:10.872
33dddd70-9e9d-4053-96df-fe2b5b9376bf	\N	\N	\N	\N	WORKSCHEDULE	APPROVE	WorkSchedule	22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a	Duyệt lịch làm việc 22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a với trạng thái APPROVED	{"id": "22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a", "date": "2025-12-03T00:00:00.000Z", "note": "Đăng ký qua lịch", "status": "PENDING", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "createdAt": "2025-12-03T04:00:10.850Z", "updatedAt": "2025-12-03T04:00:10.850Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "approvedById": null, "approvedDate": null}	{"id": "22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a", "date": "2025-12-03T00:00:00.000Z", "note": "Đăng ký qua lịch", "shift": {"id": "273cb566-9ddc-4892-9de4-aa73ac985997", "name": "Ca chiều", "type": "AFTERNOON", "endTime": "1970-01-01T09:00:00.000Z", "createdAt": "2025-11-21T08:27:49.978Z", "startTime": "1970-01-01T05:00:00.000Z", "updatedAt": "2025-11-21T08:34:17.192Z"}, "status": "APPROVED", "shiftId": "273cb566-9ddc-4892-9de4-aa73ac985997", "employee": {"id": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "email": "c@agribank.com", "fullName": "Tuan Anh Thieu", "position": {"id": "89329dfc-095c-4328-8528-3008e35fa5d3", "title": "Thực tập sinh"}, "department": {"id": "a4c0eac9-1d46-45dd-a7a1-6997986bb91f", "name": "Phòng Kế toán"}}, "createdAt": "2025-12-03T04:00:10.850Z", "updatedAt": "2025-12-03T04:00:39.493Z", "approvedBy": {"id": "admin-employee-id-001", "email": "admin@agribank.com", "fullName": "Administrator"}, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "approvedById": "admin-employee-id-001", "approvedDate": "2025-12-03T04:00:39.491Z"}	\N	\N	\N	SUCCESS	\N	2025-12-03 04:00:39.51
533beaba-e716-46a7-8901-6998aa71fa06	\N	\N	\N	\N	ATTENDANCE	CHECK_IN	Attendance	1466c554-5c51-4486-a042-96d5527fdb89	Check-in tạo mới cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599 ngày 2025-12-02	\N	{"id": "1466c554-5c51-4486-a042-96d5527fdb89", "date": "2025-12-02T17:00:00.000Z", "note": null, "status": "LATE", "employee": {"id": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "email": "c@agribank.com", "fullName": "Tuan Anh Thieu"}, "createdAt": "2025-12-03T04:00:52.201Z", "updatedAt": "2025-12-03T04:00:52.201Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "checkInTime": "2025-12-03T04:00:52.190Z", "lateMinutes": 0, "checkOutTime": null, "earlyMinutes": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 04:00:52.206
6e3f1c72-cf37-4808-a059-e47a265f27a6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	12caab4e-23b8-46cd-bc43-b84ac5ae3be4	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "12caab4e-23b8-46cd-bc43-b84ac5ae3be4", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-30", "createdAt": "2025-12-03T07:01:12.390Z", "updatedAt": "2025-12-03T07:01:12.390Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.411
a9c83195-a3fd-4bb7-9395-18cd8568808c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	286c20a1-a787-417d-81b2-3b5d92f0fe5a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "286c20a1-a787-417d-81b2-3b5d92f0fe5a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-30", "createdAt": "2025-12-03T07:01:12.391Z", "updatedAt": "2025-12-03T07:01:12.391Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.411
7b2fcfae-bdb2-497c-ad9a-7878b6e697b0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9b367f7b-ed23-4ff1-8d39-f27e35923d80	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "9b367f7b-ed23-4ff1-8d39-f27e35923d80", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-30", "createdAt": "2025-12-03T07:01:12.390Z", "updatedAt": "2025-12-03T07:01:12.390Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.411
7ac3aa94-acdc-48b7-b54f-46fe4d95ae06	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ec4089f7-d91d-45ac-8245-04596887ef37	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "ec4089f7-d91d-45ac-8245-04596887ef37", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-11-30", "createdAt": "2025-12-03T07:01:12.390Z", "updatedAt": "2025-12-03T07:01:12.390Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.411
9aca2de7-9765-4728-9569-9e5f856aad1a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7e756d3c-7fa3-48f1-8460-5e749210c233	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "7e756d3c-7fa3-48f1-8460-5e749210c233", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:01:12.494Z", "updatedAt": "2025-12-03T07:01:12.494Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.496
0613b1d1-78b5-4437-8a72-5e6522a7198d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ecfca85d-6c05-4620-baa1-9034685430e2	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "ecfca85d-6c05-4620-baa1-9034685430e2", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:01:12.494Z", "updatedAt": "2025-12-03T07:01:12.494Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.496
8798c832-bc2d-4c2b-900e-4c74d4e5bc61	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	680b7bab-e553-4404-841e-d6ae12953ba9	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "680b7bab-e553-4404-841e-d6ae12953ba9", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:01:12.494Z", "updatedAt": "2025-12-03T07:01:12.494Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.497
d224e7e9-e323-4c24-8ea4-9c867ace4443	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	88b583ce-3bec-4a44-b47a-3b7720408d18	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "88b583ce-3bec-4a44-b47a-3b7720408d18", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:01:12.508Z", "updatedAt": "2025-12-03T07:01:12.508Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.51
44e903b2-4090-4c93-9557-d570fce12d00	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	656fc290-7512-46e3-b890-be7f5e4be5f6	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "656fc290-7512-46e3-b890-be7f5e4be5f6", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:01:12.517Z", "updatedAt": "2025-12-03T07:01:12.517Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.521
c7ecbc72-f3c5-45e0-98ea-0f673dd5944b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	93a1e08c-4397-4c71-8343-47b1ca27e450	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "93a1e08c-4397-4c71-8343-47b1ca27e450", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:01:12.530Z", "updatedAt": "2025-12-03T07:01:12.530Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.533
27a37831-9ddc-4bae-8ac8-7340fd1e7de7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a213446d-2906-4297-8dfb-f49e1804a168	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "a213446d-2906-4297-8dfb-f49e1804a168", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:01:12.560Z", "updatedAt": "2025-12-03T07:01:12.560Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.562
c14f36ce-0603-4aa5-99ec-7729b8dec909	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	89b1fa5f-f155-4417-803f-ab64bd6b26b6	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "89b1fa5f-f155-4417-803f-ab64bd6b26b6", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:01:12.562Z", "updatedAt": "2025-12-03T07:01:12.562Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.564
03b243ab-2f99-4aa8-8e0a-fa01360bc7f6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	77e1e33a-acbd-4aee-a965-8de3ecd736e2	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "77e1e33a-acbd-4aee-a965-8de3ecd736e2", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:01:12.573Z", "updatedAt": "2025-12-03T07:01:12.573Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.575
b6c03875-f316-4f5c-8318-d2a37980d73d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6c974987-608d-4019-9156-a0260ff28859	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6c974987-608d-4019-9156-a0260ff28859", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:01:12.587Z", "updatedAt": "2025-12-03T07:01:12.587Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.589
6a274488-1937-49f3-87b1-178daea4a701	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	17ed2e05-be5b-4134-8d82-20dabe027d6e	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "17ed2e05-be5b-4134-8d82-20dabe027d6e", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:01:12.601Z", "updatedAt": "2025-12-03T07:01:12.601Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.603
3946c567-a2c8-48ff-aedf-e5beb5082331	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	793e0d98-5248-4669-aca7-20a0dd883469	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "793e0d98-5248-4669-aca7-20a0dd883469", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:01:12.603Z", "updatedAt": "2025-12-03T07:01:12.603Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.605
b4a0751c-7938-4a90-b191-87dbdef1e662	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	49105085-1c0f-47fe-aebc-0520082687d6	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "49105085-1c0f-47fe-aebc-0520082687d6", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:01:12.609Z", "updatedAt": "2025-12-03T07:01:12.609Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.611
9a825ca6-7ca1-4d3d-95ce-aa1902272ac3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	be0db116-8f14-4ba6-8d37-ab4cd565a1d6	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "be0db116-8f14-4ba6-8d37-ab4cd565a1d6", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:01:12.618Z", "updatedAt": "2025-12-03T07:01:12.618Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.626
0d72bf46-fdb3-43a5-97f8-998096c02c53	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	dc92270c-5fe2-4710-aed7-d8e5a9932272	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "dc92270c-5fe2-4710-aed7-d8e5a9932272", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:01:12.674Z", "updatedAt": "2025-12-03T07:01:12.674Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.676
225d8992-7da7-4dd0-ac6c-f1a4be3d5e56	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	25ef0d43-5a5a-4398-848a-c7c71f06ec65	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "25ef0d43-5a5a-4398-848a-c7c71f06ec65", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:01:12.688Z", "updatedAt": "2025-12-03T07:01:12.688Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.69
39764d07-16f3-4d7b-b118-59c2373156ce	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	00e4be82-972d-40ab-a284-768e1a88d6c2	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "00e4be82-972d-40ab-a284-768e1a88d6c2", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:01:12.755Z", "updatedAt": "2025-12-03T07:01:12.755Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.757
6d44f69a-f29e-449b-81b3-87c37d78efef	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7b2bcac0-8396-48a2-a38b-eceb1c2531f1	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "7b2bcac0-8396-48a2-a38b-eceb1c2531f1", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:01:12.756Z", "updatedAt": "2025-12-03T07:01:12.756Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.758
82ec18d7-1ce3-4546-ae98-bda3844a05ef	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d6ef6b78-0b70-4bb9-92a0-748cd6dee374	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "d6ef6b78-0b70-4bb9-92a0-748cd6dee374", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:01:12.496Z", "updatedAt": "2025-12-03T07:01:12.496Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.498
66e3391a-57c4-4a6c-933c-868eaf455b7e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c9e2578a-e27d-462d-8f5f-c70ea5011e5f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "c9e2578a-e27d-462d-8f5f-c70ea5011e5f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-02", "createdAt": "2025-12-03T07:01:12.507Z", "updatedAt": "2025-12-03T07:01:12.507Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.509
2426818c-7a05-40af-b7fa-ccace75b54c5	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	979f1cb0-69c5-47a7-b4e5-e368c6f593fd	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "979f1cb0-69c5-47a7-b4e5-e368c6f593fd", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-02", "createdAt": "2025-12-03T07:01:12.508Z", "updatedAt": "2025-12-03T07:01:12.508Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.51
8b7c5175-5bb4-4dba-831f-982ab56b168e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	502aba51-8101-4990-895e-79629a5e00ad	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "502aba51-8101-4990-895e-79629a5e00ad", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:01:12.517Z", "updatedAt": "2025-12-03T07:01:12.517Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.521
0c13d472-43a2-467a-8a40-94f613b6096c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	153bac10-502b-4e53-aa7f-50a64df312a9	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "153bac10-502b-4e53-aa7f-50a64df312a9", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:01:12.562Z", "updatedAt": "2025-12-03T07:01:12.562Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.564
6284ca5f-2cfe-4566-8dba-87542b60d3de	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	dfb51c82-c76c-4b6a-982b-9d32556d5ba1	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "dfb51c82-c76c-4b6a-982b-9d32556d5ba1", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:01:12.573Z", "updatedAt": "2025-12-03T07:01:12.573Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.576
54aff10f-229a-4f07-8e4d-809ffec56780	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	35e35a7c-8b23-4774-aba3-6d12d8642e59	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "35e35a7c-8b23-4774-aba3-6d12d8642e59", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:01:12.586Z", "updatedAt": "2025-12-03T07:01:12.586Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.588
b98ccf87-e75c-45c0-943e-5c2cc7419d70	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	bdda1000-61fb-4c7c-9a5c-a2cb056e932f	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "bdda1000-61fb-4c7c-9a5c-a2cb056e932f", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:01:12.609Z", "updatedAt": "2025-12-03T07:01:12.609Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.61
27c30ad7-812a-471b-aeb6-e938f287bde2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	5d418808-4863-4d46-b146-e723f19bd1b4	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5d418808-4863-4d46-b146-e723f19bd1b4", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:01:12.635Z", "updatedAt": "2025-12-03T07:01:12.635Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.658
1a173dac-d32b-42bc-a9ec-b8fe28aff683	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f432aea6-21a4-4840-a245-6c51fc2af032	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "f432aea6-21a4-4840-a245-6c51fc2af032", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:01:12.674Z", "updatedAt": "2025-12-03T07:01:12.674Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.676
4335b88b-2b5a-4fad-a132-64b39398d982	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6c664bf0-42d2-40ac-b6d3-50de3dbece05	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6c664bf0-42d2-40ac-b6d3-50de3dbece05", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:01:12.675Z", "updatedAt": "2025-12-03T07:01:12.675Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.677
77f16e67-b626-4556-be6f-919712c263b1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	4ae5a248-6d62-4f74-b48e-637445e47f06	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "4ae5a248-6d62-4f74-b48e-637445e47f06", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:01:12.694Z", "updatedAt": "2025-12-03T07:01:12.694Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.696
d2594a73-428b-47d8-b7d2-10e8a92523f9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9f61fecf-4322-4310-bceb-4a030d07aaf1	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "9f61fecf-4322-4310-bceb-4a030d07aaf1", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:01:12.708Z", "updatedAt": "2025-12-03T07:01:12.708Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.71
0c39f048-13c6-40e2-a2ad-6ec775e85e48	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6b88129c-8c9a-46b9-b8e4-196876aac828	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6b88129c-8c9a-46b9-b8e4-196876aac828", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:01:12.714Z", "updatedAt": "2025-12-03T07:01:12.714Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.716
ccf7dc8f-bbd0-419d-9309-e961ee5d6403	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c77aa761-f215-42ca-bc86-781e201c10ce	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "c77aa761-f215-42ca-bc86-781e201c10ce", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:01:12.724Z", "updatedAt": "2025-12-03T07:01:12.724Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.725
3acc4258-a520-45f3-9427-4597e54820c0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	bdaabb4f-a4e1-4be5-bbdd-eb5351b0c897	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "bdaabb4f-a4e1-4be5-bbdd-eb5351b0c897", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:01:12.731Z", "updatedAt": "2025-12-03T07:01:12.731Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.733
3a92f69a-cb92-43f3-b486-35eb30419489	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fd915c51-9c74-499b-87f3-e4f4a82f339b	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "fd915c51-9c74-499b-87f3-e4f4a82f339b", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:01:12.505Z", "updatedAt": "2025-12-03T07:01:12.505Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.508
ccb1adf8-2cce-4881-8852-32598b16256d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9d002a8e-68f6-4103-8111-a32011ca8f18	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "9d002a8e-68f6-4103-8111-a32011ca8f18", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:01:12.514Z", "updatedAt": "2025-12-03T07:01:12.514Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.516
fb0d51d0-7075-44f1-87ab-67fc9a6c5c3e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a5380922-442b-4220-842b-2a4dbcea6669	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "a5380922-442b-4220-842b-2a4dbcea6669", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:01:12.561Z", "updatedAt": "2025-12-03T07:01:12.561Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.564
2dc2f2f0-b414-4b62-9549-7848d51a9874	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fd65c934-5c59-4b5d-abc8-a63b1bd41e93	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "fd65c934-5c59-4b5d-abc8-a63b1bd41e93", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:01:12.573Z", "updatedAt": "2025-12-03T07:01:12.573Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.576
2eafd02d-3d1d-467e-a2b0-1f7f0aabdd21	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d008f109-0d68-4c60-b21d-55fa70983141	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "d008f109-0d68-4c60-b21d-55fa70983141", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:01:12.587Z", "updatedAt": "2025-12-03T07:01:12.587Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.589
6aae3a87-ff55-4b54-bb41-26c1142eec89	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1d0c7481-e0bd-4101-b590-077c0a29edea	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "1d0c7481-e0bd-4101-b590-077c0a29edea", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:01:12.599Z", "updatedAt": "2025-12-03T07:01:12.599Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.603
3383b015-4fd2-47e1-be2a-e25dbbf8da12	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	066b654e-2fc3-46ce-a26d-0b6680722a0a	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "066b654e-2fc3-46ce-a26d-0b6680722a0a", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:01:12.637Z", "updatedAt": "2025-12-03T07:01:12.637Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.659
0ee5043b-ca7c-487f-84ed-d28358bbbd6e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ca1bd9f6-2aef-45f8-91c0-2f13ed22907c	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "ca1bd9f6-2aef-45f8-91c0-2f13ed22907c", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:01:12.661Z", "updatedAt": "2025-12-03T07:01:12.661Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.668
434ed9d1-610b-4dec-90ec-737790718af8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3d0ff6d7-59c4-440c-96b7-a9ddad3add04	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3d0ff6d7-59c4-440c-96b7-a9ddad3add04", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:01:12.689Z", "updatedAt": "2025-12-03T07:01:12.689Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.691
7c4c6de5-3110-4838-a40c-1b418724a674	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	96f488bd-6921-4c07-94d2-536c8c6b2916	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "96f488bd-6921-4c07-94d2-536c8c6b2916", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:01:12.708Z", "updatedAt": "2025-12-03T07:01:12.708Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.71
ce48ba9b-669e-4e3c-a285-73be578596b8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	39025973-6890-41d1-b1b4-e00fd5d7f0bc	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "39025973-6890-41d1-b1b4-e00fd5d7f0bc", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:01:12.715Z", "updatedAt": "2025-12-03T07:01:12.715Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.717
d5d21207-33ac-4583-b64e-db06d95e0cde	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	079e3d28-3b70-4931-a779-b80110df6108	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "079e3d28-3b70-4931-a779-b80110df6108", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:01:12.724Z", "updatedAt": "2025-12-03T07:01:12.724Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.725
83df9b38-c189-4ac0-8c33-ce56e89098e8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	107b69d2-5697-4a8a-89a9-91c42b6d66e0	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "107b69d2-5697-4a8a-89a9-91c42b6d66e0", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:01:12.726Z", "updatedAt": "2025-12-03T07:01:12.726Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.727
75a89372-8dd0-442c-8beb-1758d8a7712f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	795a72f4-ab5c-4e9a-9fb9-0d1b20ee4a62	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "795a72f4-ab5c-4e9a-9fb9-0d1b20ee4a62", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:01:12.732Z", "updatedAt": "2025-12-03T07:01:12.732Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.736
4f2a243e-ac51-48eb-9f60-40eb90873369	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d2aaff3d-c2b7-4ed1-9a5b-b3b23b0a15e6	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "d2aaff3d-c2b7-4ed1-9a5b-b3b23b0a15e6", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:01:12.765Z", "updatedAt": "2025-12-03T07:01:12.765Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.767
a93715e4-24eb-4ed0-a10d-8901831e00e6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	176f7bf6-d339-4f8a-b9c7-979cb33c714c	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "176f7bf6-d339-4f8a-b9c7-979cb33c714c", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:01:12.801Z", "updatedAt": "2025-12-03T07:01:12.801Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.803
7b2ae782-ada7-4150-8bba-cfecbe130f03	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9e834b22-1a90-4135-952e-eb2b9dc39176	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "9e834b22-1a90-4135-952e-eb2b9dc39176", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:01:12.517Z", "updatedAt": "2025-12-03T07:01:12.517Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.52
d6d5fec8-911b-4c6d-8873-81405ed543a2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	57921c3e-5dff-49c5-b2b0-440c0f4975c3	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "57921c3e-5dff-49c5-b2b0-440c0f4975c3", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:01:12.529Z", "updatedAt": "2025-12-03T07:01:12.529Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.531
f16ba8a4-4cb8-447d-a3d8-ff34bf9fa9d0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c59e7aed-d272-41cc-8014-785cbc00f910	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c59e7aed-d272-41cc-8014-785cbc00f910", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:01:12.531Z", "updatedAt": "2025-12-03T07:01:12.531Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.534
b465cce1-86f7-40d5-a552-63c57c10cdec	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7e95ad12-f8ce-4884-b0aa-212e8d18b596	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "7e95ad12-f8ce-4884-b0aa-212e8d18b596", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:01:12.531Z", "updatedAt": "2025-12-03T07:01:12.531Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.536
47772e86-0807-4352-be4d-9620a1928c00	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e4b02082-b207-4cff-988e-56b653a701f4	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "e4b02082-b207-4cff-988e-56b653a701f4", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:01:12.574Z", "updatedAt": "2025-12-03T07:01:12.574Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.576
7d81435e-1ba6-4ff1-a2ca-03c1b3a04814	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ac8ed80f-5c5b-4b04-bbc3-86da478e4000	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "ac8ed80f-5c5b-4b04-bbc3-86da478e4000", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:01:12.587Z", "updatedAt": "2025-12-03T07:01:12.587Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.589
d3d50a01-ea6f-4c43-8633-8a63464836a3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	598ad242-3856-487a-8336-d6271e857c04	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "598ad242-3856-487a-8336-d6271e857c04", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:01:12.602Z", "updatedAt": "2025-12-03T07:01:12.602Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.604
889c5a6d-d3fa-4e74-b389-42afc0223d17	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	35cac843-9e73-4880-8741-26013484c435	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "35cac843-9e73-4880-8741-26013484c435", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:01:12.609Z", "updatedAt": "2025-12-03T07:01:12.609Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.61
558e5edf-7414-49db-9ec9-fc10b9142d8e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	62e48dcf-502a-44f4-852a-133e3a2c8260	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "62e48dcf-502a-44f4-852a-133e3a2c8260", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:01:12.635Z", "updatedAt": "2025-12-03T07:01:12.635Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.658
9f1c8d08-4445-457b-9978-25092f09fa34	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a4278986-ae5f-4a99-9e86-6e4a7ac6ca3f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "a4278986-ae5f-4a99-9e86-6e4a7ac6ca3f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:01:12.678Z", "updatedAt": "2025-12-03T07:01:12.678Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.68
4337fa7d-c142-47ca-874d-a84b863c9e95	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6bcf9934-5900-4c28-823c-315b9b042e14	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "6bcf9934-5900-4c28-823c-315b9b042e14", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:01:12.688Z", "updatedAt": "2025-12-03T07:01:12.688Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.69
ae6d096c-65be-4afc-8bae-d3a91e38c3f3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	52b47ba6-8734-44fc-aabc-870619291729	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "52b47ba6-8734-44fc-aabc-870619291729", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:01:12.707Z", "updatedAt": "2025-12-03T07:01:12.707Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.71
39b7cbb2-c190-44b7-85ad-977e1b24b049	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3d5d524b-4efd-453b-97af-c2ad273d35aa	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "3d5d524b-4efd-453b-97af-c2ad273d35aa", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:01:12.711Z", "updatedAt": "2025-12-03T07:01:12.711Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.712
b19ffab2-8ac7-40e3-812d-c9e5cfad2698	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	4020f72b-fce3-4105-9cc4-e972c8adc0a2	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "4020f72b-fce3-4105-9cc4-e972c8adc0a2", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:01:12.714Z", "updatedAt": "2025-12-03T07:01:12.714Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.717
31f2295b-84db-4434-b9da-3ec619a11f50	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3b7ae9e1-6efa-4026-933c-d24c7c1e3653	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "3b7ae9e1-6efa-4026-933c-d24c7c1e3653", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:01:12.718Z", "updatedAt": "2025-12-03T07:01:12.718Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.721
36b6ec7e-df1d-4e9d-82a7-8de81f65a07d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0dc2d9a6-0b21-44f9-a6e3-56fa5020e8da	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "0dc2d9a6-0b21-44f9-a6e3-56fa5020e8da", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:01:12.724Z", "updatedAt": "2025-12-03T07:01:12.724Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.726
05d0b06d-ab72-4cc7-b28d-074de11e2a3e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7eb25ac6-cd08-40d9-bd12-5deda3397481	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "7eb25ac6-cd08-40d9-bd12-5deda3397481", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:01:12.731Z", "updatedAt": "2025-12-03T07:01:12.731Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.735
44b438fe-7466-40db-89e5-d224899de4a7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6f5935c9-234d-41ab-8eaf-e861a40fc8e1	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "6f5935c9-234d-41ab-8eaf-e861a40fc8e1", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:01:12.735Z", "updatedAt": "2025-12-03T07:01:12.735Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.747
ecfc86be-7ec5-4886-ae06-5ea5adcaf65f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3e060560-0ee8-4c8e-89fa-c66e6457e9fa	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "3e060560-0ee8-4c8e-89fa-c66e6457e9fa", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:01:12.781Z", "updatedAt": "2025-12-03T07:01:12.781Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.787
56821174-abb7-46fd-8853-1cd1d542117c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e6359abb-8f84-44c6-adde-2bc054a29afb	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e6359abb-8f84-44c6-adde-2bc054a29afb", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:01:12.787Z", "updatedAt": "2025-12-03T07:01:12.787Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.788
41484eef-0b24-461e-8033-1d8c4e797281	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	2bb2dd6d-ca74-466d-8073-8e8650c905a2	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự admin-employee-id-001	\N	{"id": "2bb2dd6d-ca74-466d-8073-8e8650c905a2", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-12-03T07:01:12.824Z", "updatedAt": "2025-12-03T07:01:12.824Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": -581000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 581000, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.828
1789e3b8-1e2a-4f33-895d-3c036a9caab8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d5eb6839-b05e-4cc8-96eb-6e29d6a93e3e	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "d5eb6839-b05e-4cc8-96eb-6e29d6a93e3e", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:01:12.749Z", "updatedAt": "2025-12-03T07:01:12.749Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.752
ed521a31-993c-4b70-9dfb-f9d6fdb60059	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6a33697c-8775-45e6-bf4e-927910d431c8	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "6a33697c-8775-45e6-bf4e-927910d431c8", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:01:12.755Z", "updatedAt": "2025-12-03T07:01:12.755Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.757
d9e78b49-fa99-48ba-8a39-18881c733cdf	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f584ee92-5b92-4ef4-a8c8-802f40414d44	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "f584ee92-5b92-4ef4-a8c8-802f40414d44", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:01:12.759Z", "updatedAt": "2025-12-03T07:01:12.759Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.761
66fe024f-fc4b-440f-ae06-bb657dc36b9f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e18895c1-f27f-44f9-beba-52b6f1d365dd	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "e18895c1-f27f-44f9-beba-52b6f1d365dd", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:01:12.766Z", "updatedAt": "2025-12-03T07:01:12.766Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.77
8906956f-0c01-4da6-a1ed-ffef16ae9104	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fdf5f2c2-a527-43c8-b070-cb44d3eea3b4	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "fdf5f2c2-a527-43c8-b070-cb44d3eea3b4", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:01:12.771Z", "updatedAt": "2025-12-03T07:01:12.771Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.774
987955db-cf7f-47f4-9205-faf369327d65	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f71ea462-5997-4043-b661-af6b90a725be	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "f71ea462-5997-4043-b661-af6b90a725be", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:01:12.790Z", "updatedAt": "2025-12-03T07:01:12.790Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.791
d99a0d76-5f5d-4bcd-b597-7304f489bbc0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e902175e-3722-44dc-b688-71b583c78207	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e902175e-3722-44dc-b688-71b583c78207", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:01:12.794Z", "updatedAt": "2025-12-03T07:01:12.794Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.795
068617e8-c91b-463a-9352-419a583466b3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	5fefb99c-4bf3-465e-8644-892f97014c2d	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "5fefb99c-4bf3-465e-8644-892f97014c2d", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:01:12.798Z", "updatedAt": "2025-12-03T07:01:12.798Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.802
1d225243-3c44-44f7-a649-94c75a8a25d5	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8b9b6868-0171-43cc-b646-79086df64904	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "8b9b6868-0171-43cc-b646-79086df64904", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:01:12.811Z", "updatedAt": "2025-12-03T07:01:12.811Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.812
416c78b5-02ce-4f5d-9033-9d261f02b10f	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	6093da84-992e-439a-b6c5-019feb84d2b3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6093da84-992e-439a-b6c5-019feb84d2b3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:01:12.820Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -25754972, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 47150822, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 184, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.828
7a038e90-2b2d-4d6c-8341-f6a403a22227	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d76d02a8-b88f-4f45-a908-db0b01ee55b5	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "d76d02a8-b88f-4f45-a908-db0b01ee55b5", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:01:12.765Z", "updatedAt": "2025-12-03T07:01:12.765Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.769
ab8aa839-8077-4527-8e93-e2cc70161fdc	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c72af507-63ce-495c-9cc3-036fbaa30a58	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "c72af507-63ce-495c-9cc3-036fbaa30a58", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:01:12.779Z", "updatedAt": "2025-12-03T07:01:12.779Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.781
ab5f14b7-9930-457b-8684-d82a0df74761	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6fe72a0b-7eee-42ba-b77e-f584ccda4090	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "6fe72a0b-7eee-42ba-b77e-f584ccda4090", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:01:12.781Z", "updatedAt": "2025-12-03T07:01:12.781Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.787
00420983-deae-45b8-8a3a-2d2f7ea4adbe	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8836828c-b91f-4b46-84af-8066a3a45d22	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "8836828c-b91f-4b46-84af-8066a3a45d22", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:01:12.792Z", "updatedAt": "2025-12-03T07:01:12.792Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.793
169aeec7-bce8-4058-b3ac-1db8dd0ec5fb	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7b81a398-d0e6-424b-be17-46d8ee343b59	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "7b81a398-d0e6-424b-be17-46d8ee343b59", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:01:12.793Z", "updatedAt": "2025-12-03T07:01:12.793Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.794
34e27c43-bd1b-4992-b603-85760f9898f2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d3576501-8b01-4a15-b69a-f0ee332a20a5	Tạo thưởng/phạt cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "d3576501-8b01-4a15-b69a-f0ee332a20a5", "type": "PENALTY", "amount": 204545, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:01:12.797Z", "updatedAt": "2025-12-03T07:01:12.797Z", "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.798
59b35792-a347-4261-9856-80787a0679ec	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	941baace-9dd4-4d1d-805c-41852305db0e	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "941baace-9dd4-4d1d-805c-41852305db0e", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:01:12.798Z", "updatedAt": "2025-12-03T07:01:12.798Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.802
791d77ea-f6a7-4bb3-ae78-170160d20042	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.821Z", "updatedAt": "2025-12-03T07:01:12.821Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": -30329140, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 57336640, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 184, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.828
5c48233a-5e29-4e8c-b082-ad7428b03a3d	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	3c808570-fc2d-4c88-aa10-80439487da0d	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "3c808570-fc2d-4c88-aa10-80439487da0d", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 500000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:01:12.820Z", "baseSalary": 4000000, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "totalSalary": -4499990, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:01:12.829
359a0f2a-0ce6-48fd-ac65-a65a3a5ca572	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	3c808570-fc2d-4c88-aa10-80439487da0d	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "3c808570-fc2d-4c88-aa10-80439487da0d", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 500000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:10:58.184Z", "baseSalary": 4000000, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "totalSalary": -4499990, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:10:58.212
f3eee9bb-6eeb-4a70-9da8-ed6dcc1bf173	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.821Z", "updatedAt": "2025-12-03T07:10:58.217Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": -30329140, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 57336640, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 184, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:10:58.225
abb26a78-9c15-4e23-8c23-2a19dd2eae28	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	2bb2dd6d-ca74-466d-8073-8e8650c905a2	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự admin-employee-id-001	\N	{"id": "2bb2dd6d-ca74-466d-8073-8e8650c905a2", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-12-03T07:01:12.824Z", "updatedAt": "2025-12-03T07:10:58.224Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": -581000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 581000, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:10:58.316
710b01bd-d7d8-4a98-9482-45e6aa51e1a4	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	6093da84-992e-439a-b6c5-019feb84d2b3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6093da84-992e-439a-b6c5-019feb84d2b3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:10:58.224Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -25754972, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 47150822, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 184, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:10:58.316
d7e7879c-4b5c-43c1-88b0-5eb67061d048	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	3c808570-fc2d-4c88-aa10-80439487da0d	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "3c808570-fc2d-4c88-aa10-80439487da0d", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 500000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:23:50.215Z", "baseSalary": 4000000, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "totalSalary": -4499990, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:23:50.244
427bf6bc-8c7c-4cf4-8b0c-2b5a91ff166c	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.821Z", "updatedAt": "2025-12-03T07:23:50.253Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": -30329140, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 57336640, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 184, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:23:50.259
2a3876c7-3931-4e4a-bfb1-0f3e0f29e276	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	2bb2dd6d-ca74-466d-8073-8e8650c905a2	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự admin-employee-id-001	\N	{"id": "2bb2dd6d-ca74-466d-8073-8e8650c905a2", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-12-03T07:01:12.824Z", "updatedAt": "2025-12-03T07:23:50.259Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": -581000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 581000, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:23:50.323
b156f5fa-fbf8-4b35-88ed-921a749dd468	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	422fae0e-319f-4fdd-8ea0-ab04dd262799	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "422fae0e-319f-4fdd-8ea0-ab04dd262799", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:34:50.029Z", "updatedAt": "2025-12-03T07:34:50.029Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.03
b06664ca-9ce1-4074-b8af-17221833311a	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	6093da84-992e-439a-b6c5-019feb84d2b3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6093da84-992e-439a-b6c5-019feb84d2b3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:23:50.350Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -25754972, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 47150822, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 184, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:23:50.354
d69b3f26-d7b4-4797-9262-72fca2e3b93a	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	3c808570-fc2d-4c88-aa10-80439487da0d	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "3c808570-fc2d-4c88-aa10-80439487da0d", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 500000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:34:49.931Z", "baseSalary": 4000000, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "totalSalary": 295455, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 204545, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 0, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:49.942
2ec724b5-868a-47b6-a98f-d13c49a0aba2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1222fa42-c020-4da1-8630-0457f6c33b1f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "1222fa42-c020-4da1-8630-0457f6c33b1f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:34:49.930Z", "updatedAt": "2025-12-03T07:34:49.930Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:49.944
93b75ada-4e3d-4198-b493-f94d3b03f4dc	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	615a79e9-a450-4f86-b0c5-98d8d48cc513	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "615a79e9-a450-4f86-b0c5-98d8d48cc513", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:34:49.930Z", "updatedAt": "2025-12-03T07:34:49.930Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:49.944
5fe412ed-a6e5-4770-94fb-35d81eee5296	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	451d8a78-eb19-449a-89f3-0682a6923de0	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "451d8a78-eb19-449a-89f3-0682a6923de0", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-02", "createdAt": "2025-12-03T07:34:50.001Z", "updatedAt": "2025-12-03T07:34:50.001Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.003
02f784e4-5959-4f32-b316-375b1d4fd873	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2c7697dc-ee05-4d93-ad09-2ff9d87bf5d5	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "2c7697dc-ee05-4d93-ad09-2ff9d87bf5d5", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:34:49.994Z", "updatedAt": "2025-12-03T07:34:49.994Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.002
bf7e7b0b-8b58-41ac-bf81-706f92b536d4	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	78187dc7-da73-4020-97be-23d6a3de3d85	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "78187dc7-da73-4020-97be-23d6a3de3d85", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:34:50.001Z", "updatedAt": "2025-12-03T07:34:50.001Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.004
3c7218a8-841c-40f3-87b0-b1dff5496f51	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d31ee2a7-55d9-45dc-8344-6d137144770c	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "d31ee2a7-55d9-45dc-8344-6d137144770c", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:34:50.013Z", "updatedAt": "2025-12-03T07:34:50.013Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.014
2e0d5e13-40b8-4d19-8e7a-c3d4b2fb9322	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c444c980-3346-4917-9203-39aa81de16aa	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c444c980-3346-4917-9203-39aa81de16aa", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:34:50.013Z", "updatedAt": "2025-12-03T07:34:50.013Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.015
9ba2cc15-6038-4405-80f9-b8197b6d13b8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	207322fc-f4e2-4730-bdf0-7445a498b61b	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "207322fc-f4e2-4730-bdf0-7445a498b61b", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-02", "createdAt": "2025-12-03T07:34:50.016Z", "updatedAt": "2025-12-03T07:34:50.016Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.018
8df37611-6d71-4896-98ca-09fc0c8c4ef6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3b6a442e-bdd6-42ef-be0d-f405e4729e7f	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3b6a442e-bdd6-42ef-be0d-f405e4729e7f", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:34:50.020Z", "updatedAt": "2025-12-03T07:34:50.020Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.021
3ec7c96f-d723-4dd0-acc5-3e0528b82ff3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6971bc88-46d4-4a19-ad68-62727a4c790f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "6971bc88-46d4-4a19-ad68-62727a4c790f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:34:50.020Z", "updatedAt": "2025-12-03T07:34:50.020Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.021
fa90886e-c802-45b2-a21e-2d83d2d49940	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a8e78e2a-4c08-4454-926e-5fdc988c11c9	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "a8e78e2a-4c08-4454-926e-5fdc988c11c9", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:34:50.023Z", "updatedAt": "2025-12-03T07:34:50.023Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.027
781eb082-88de-4cdf-8111-9bb938319916	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	57b0142d-a55a-404f-b4b9-65951b2c5587	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "57b0142d-a55a-404f-b4b9-65951b2c5587", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:34:50.029Z", "updatedAt": "2025-12-03T07:34:50.029Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.03
9ad0977c-39cc-458f-8e96-eb87f226080c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c902e7f6-1ee0-4a69-8b39-dde1493fb52d	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "c902e7f6-1ee0-4a69-8b39-dde1493fb52d", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:34:50.034Z", "updatedAt": "2025-12-03T07:34:50.034Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.035
a945cb80-3a3a-42a4-8387-b368a4234f40	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7edaa8b5-ff01-444b-a0be-33fadef6a5de	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "7edaa8b5-ff01-444b-a0be-33fadef6a5de", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:34:50.036Z", "updatedAt": "2025-12-03T07:34:50.036Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.037
ba3b7b2a-f474-4093-a9b2-8f550d311fe1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	63e7899f-9520-4ef3-bb66-cd68511eeea9	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "63e7899f-9520-4ef3-bb66-cd68511eeea9", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:34:50.046Z", "updatedAt": "2025-12-03T07:34:50.046Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.048
cda431ac-6c17-4c90-a476-1366538159a8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f4cba239-a5e1-4412-aeae-f357840644c2	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "f4cba239-a5e1-4412-aeae-f357840644c2", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:34:50.052Z", "updatedAt": "2025-12-03T07:34:50.052Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.053
dbf1b169-bbc4-4a78-a0fc-89422301a325	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8635da13-6072-49ce-b8b9-44c5bf7ecc41	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "8635da13-6072-49ce-b8b9-44c5bf7ecc41", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:34:50.053Z", "updatedAt": "2025-12-03T07:34:50.053Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.054
0467b502-4267-45f6-8cb9-433113d59be5	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f04da666-161e-4c81-a077-bc86a1b24bd0	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "f04da666-161e-4c81-a077-bc86a1b24bd0", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:34:50.068Z", "updatedAt": "2025-12-03T07:34:50.068Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.07
cce19b82-66eb-44b6-ad3d-d07b7969d90c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	44c5dd45-2bfd-461d-92b4-5dd5f80fbb19	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "44c5dd45-2bfd-461d-92b4-5dd5f80fbb19", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:34:50.080Z", "updatedAt": "2025-12-03T07:34:50.080Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.081
6a2b933c-421a-450e-b645-aec8141b0e9e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c1a1e9ef-fa5d-45ab-8f33-fb01fddd641e	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "c1a1e9ef-fa5d-45ab-8f33-fb01fddd641e", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:34:50.085Z", "updatedAt": "2025-12-03T07:34:50.085Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.086
2aabd397-87df-44a0-ac5b-fdeed663de6a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c79f885f-4a24-4467-80d7-b26440c5b3bd	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "c79f885f-4a24-4467-80d7-b26440c5b3bd", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:34:50.110Z", "updatedAt": "2025-12-03T07:34:50.110Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.112
d23e2491-9fe0-4621-9bab-3cd074a4f72f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ce7e9c8d-6c6f-402b-bf73-d963be73b36e	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "ce7e9c8d-6c6f-402b-bf73-d963be73b36e", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:34:50.113Z", "updatedAt": "2025-12-03T07:34:50.113Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.115
eb7fb66c-7624-4582-a654-e8702da39b05	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	52e3e002-2f6c-47f1-870f-663fd63baa26	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "52e3e002-2f6c-47f1-870f-663fd63baa26", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:34:50.119Z", "updatedAt": "2025-12-03T07:34:50.119Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.121
c0423bf7-7b9a-4c89-a3b3-32e5d89ddc8b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	84e28396-922a-4bd2-95a8-4121ddf4edd0	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "84e28396-922a-4bd2-95a8-4121ddf4edd0", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:34:50.122Z", "updatedAt": "2025-12-03T07:34:50.122Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.127
9f0020a1-8044-4739-acb2-5e5dc3d9dcbd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c75a0391-3a8e-4cbe-8e00-8b87bb292e0f	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c75a0391-3a8e-4cbe-8e00-8b87bb292e0f", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:34:50.127Z", "updatedAt": "2025-12-03T07:34:50.127Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.13
ce9f3777-aaee-4ba4-8593-85719f108f28	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	33b42f88-d80b-4e84-9fa5-57ec494160a4	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "33b42f88-d80b-4e84-9fa5-57ec494160a4", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:34:50.133Z", "updatedAt": "2025-12-03T07:34:50.133Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.135
f56cce72-f813-49da-b877-bdea81284f6c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d1270598-ce9b-4f0a-8e09-8b9bed0007f8	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "d1270598-ce9b-4f0a-8e09-8b9bed0007f8", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:34:50.142Z", "updatedAt": "2025-12-03T07:34:50.142Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.145
9196f215-df4e-485c-b033-c9e1423bf51f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	574e692c-4496-4f34-b70b-70e1dd11e017	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "574e692c-4496-4f34-b70b-70e1dd11e017", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:34:50.157Z", "updatedAt": "2025-12-03T07:34:50.157Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.16
e26626b6-2a06-4093-ac2e-8ead1b963959	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8a5423c1-c606-42b7-be2a-08d5654c6807	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "8a5423c1-c606-42b7-be2a-08d5654c6807", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:34:50.035Z", "updatedAt": "2025-12-03T07:34:50.035Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.037
2dc74168-eadc-4ca1-af2f-c05e00432902	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	18e9c10c-0e9b-40eb-8d70-d1a042fe2ca6	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "18e9c10c-0e9b-40eb-8d70-d1a042fe2ca6", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:34:50.062Z", "updatedAt": "2025-12-03T07:34:50.062Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.063
8882e988-b1dd-44db-ad8b-11ed5c9dbb23	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9349c7ca-f5a2-4a56-8da0-3c5167a13175	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "9349c7ca-f5a2-4a56-8da0-3c5167a13175", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:34:50.069Z", "updatedAt": "2025-12-03T07:34:50.069Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.07
4958c4d5-c36a-492c-a2c5-0ab0ca270616	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	178f298a-35fd-4ae9-b3b1-9e1fc5578957	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "178f298a-35fd-4ae9-b3b1-9e1fc5578957", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:34:50.078Z", "updatedAt": "2025-12-03T07:34:50.078Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.08
bd60751d-96f1-4bc4-934d-af85a08ee9f9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	01d37a7d-4079-47b3-b26a-93f9b398b916	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "01d37a7d-4079-47b3-b26a-93f9b398b916", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:34:50.086Z", "updatedAt": "2025-12-03T07:34:50.086Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.106
71fc9f0e-56f9-48ff-9078-bcb61eeb1892	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	191eab5f-7021-4759-8cbb-6770a411e1dd	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "191eab5f-7021-4759-8cbb-6770a411e1dd", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:34:50.137Z", "updatedAt": "2025-12-03T07:34:50.137Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.139
9b788fd6-f108-44dd-b448-a8ce6904db3e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e57da104-515f-417a-84a8-d13281e28f2a	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e57da104-515f-417a-84a8-d13281e28f2a", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:34:50.149Z", "updatedAt": "2025-12-03T07:34:50.149Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.151
ee6b4ace-90fb-4786-ae09-cce3ecb519b0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	edd421f8-5e42-43c6-b2f0-c6ca4a788f54	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "edd421f8-5e42-43c6-b2f0-c6ca4a788f54", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:34:50.151Z", "updatedAt": "2025-12-03T07:34:50.151Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.153
70c72ccd-350e-4daa-9365-a093d7964f83	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	32e5d001-5e77-45be-b9fd-df1b86df57bd	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "32e5d001-5e77-45be-b9fd-df1b86df57bd", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:34:50.162Z", "updatedAt": "2025-12-03T07:34:50.162Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.164
6b1e0ca9-5bce-42c5-be5a-64e70771455f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c8a5591d-53e0-4a11-b0f8-af156e33844f	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c8a5591d-53e0-4a11-b0f8-af156e33844f", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:34:50.169Z", "updatedAt": "2025-12-03T07:34:50.169Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.17
564f0d6c-71cd-467c-be7b-c00813a913df	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	48b44b89-3f55-4dea-a2b2-6f8eda331670	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "48b44b89-3f55-4dea-a2b2-6f8eda331670", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:34:50.173Z", "updatedAt": "2025-12-03T07:34:50.173Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.175
f338ba21-26ac-477e-9ca3-a97553398402	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f742fee5-ab88-4550-a0bf-5a13feef9e2e	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "f742fee5-ab88-4550-a0bf-5a13feef9e2e", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:34:50.182Z", "updatedAt": "2025-12-03T07:34:50.182Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.184
5f41e6b7-cf52-4f24-9862-119327ed441c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0d93e8d3-20d2-44a5-8fa0-959bcf0983ff	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "0d93e8d3-20d2-44a5-8fa0-959bcf0983ff", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:34:50.185Z", "updatedAt": "2025-12-03T07:34:50.185Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.186
57c5570d-7584-4767-a8f2-08d1bea2cf6b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1f05973f-75b5-4937-9096-a0ca627f625b	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "1f05973f-75b5-4937-9096-a0ca627f625b", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:34:50.188Z", "updatedAt": "2025-12-03T07:34:50.188Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.19
0669776e-5679-4dc4-b486-99482b688fd8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	dcb0e4d6-66ed-4cb8-a570-bce7aa72138c	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "dcb0e4d6-66ed-4cb8-a570-bce7aa72138c", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:34:50.198Z", "updatedAt": "2025-12-03T07:34:50.198Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.2
fa3e8927-640c-4fb5-ae66-884dc32986e3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1cde93e7-6f24-4b88-9310-96f36892f6cf	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "1cde93e7-6f24-4b88-9310-96f36892f6cf", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:44:33.012Z", "updatedAt": "2025-12-03T07:44:33.012Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.014
23423f93-7e34-461b-8b53-afa0f428316d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	80aca039-d99d-4c57-b0b3-058b5eae5246	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "80aca039-d99d-4c57-b0b3-058b5eae5246", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:34:50.040Z", "updatedAt": "2025-12-03T07:34:50.040Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.045
c4a9aa73-ae81-4712-9d2c-4c363cd0ff5d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	56a310a8-3cd5-43ae-bd8e-f2303ab8dd3a	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "56a310a8-3cd5-43ae-bd8e-f2303ab8dd3a", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:34:50.045Z", "updatedAt": "2025-12-03T07:34:50.045Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.047
61e7f829-9824-46ca-b51a-840ae0792326	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d62d078d-08a3-4574-ae87-c54d043a1698	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "d62d078d-08a3-4574-ae87-c54d043a1698", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:34:50.053Z", "updatedAt": "2025-12-03T07:34:50.053Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.053
66d41ab5-93a9-4d0a-8a1c-3beaaf3520e9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	638f6593-f467-4de8-ab19-2bc3f12f9461	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "638f6593-f467-4de8-ab19-2bc3f12f9461", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:34:50.059Z", "updatedAt": "2025-12-03T07:34:50.059Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.061
e8edb44d-61e4-4df0-b1a3-6d6c2a1fc6a3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e5db8c4b-18bd-4ffd-9617-253a2d885e30	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "e5db8c4b-18bd-4ffd-9617-253a2d885e30", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:34:50.061Z", "updatedAt": "2025-12-03T07:34:50.061Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.063
c4c0b1cd-49dc-494f-809f-d1622631aaf3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	239e3c16-6986-4820-88f4-17140a6231c0	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "239e3c16-6986-4820-88f4-17140a6231c0", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:34:50.069Z", "updatedAt": "2025-12-03T07:34:50.069Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.07
3e2fae14-3bcf-47b2-86ef-429e3e15c84a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	320396f8-0309-42af-b93e-002477971031	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "320396f8-0309-42af-b93e-002477971031", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:34:50.078Z", "updatedAt": "2025-12-03T07:34:50.078Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.079
9963d41e-0e41-4349-ad69-21d22cc2e882	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ed1894f8-95c9-42ff-8f71-67cddbc870e3	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "ed1894f8-95c9-42ff-8f71-67cddbc870e3", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:34:50.085Z", "updatedAt": "2025-12-03T07:34:50.085Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.086
e44958b5-89ae-4cbf-b36a-411b45a17b9e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	33f03302-964b-46a3-97e4-b813586b543b	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "33f03302-964b-46a3-97e4-b813586b543b", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:34:50.116Z", "updatedAt": "2025-12-03T07:34:50.116Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.117
63801f47-74b6-46c4-be86-e937661e33cb	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f4124b38-0095-4f3d-9aae-8bbad410648a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "f4124b38-0095-4f3d-9aae-8bbad410648a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:34:50.131Z", "updatedAt": "2025-12-03T07:34:50.131Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.132
66e27024-faa2-46ff-b304-49acf196071e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2a817e23-b045-46a2-b6b2-b02ff9be313a	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "2a817e23-b045-46a2-b6b2-b02ff9be313a", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:34:50.135Z", "updatedAt": "2025-12-03T07:34:50.135Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.137
6c525fd3-5059-4869-8996-fdfc643a8b9a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	390829b9-fe82-4176-8992-6ed5c34f9a6c	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "390829b9-fe82-4176-8992-6ed5c34f9a6c", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:34:50.146Z", "updatedAt": "2025-12-03T07:34:50.146Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.147
bfd1e5fc-d9c5-4cc7-88e6-00bbc3fee6db	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e7745902-25de-487f-b0db-7142115ff0c8	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "e7745902-25de-487f-b0db-7142115ff0c8", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:34:50.147Z", "updatedAt": "2025-12-03T07:34:50.147Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.148
cd587b1f-988c-4bc8-8abc-89301bd04436	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7620c201-6905-48db-85e6-82d1637b78e4	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "7620c201-6905-48db-85e6-82d1637b78e4", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:34:50.154Z", "updatedAt": "2025-12-03T07:34:50.154Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.156
be15765b-d87e-4dbd-8dc9-e0f56eb177d0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	595ebd09-7573-4f13-9c79-a8b253661a40	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "595ebd09-7573-4f13-9c79-a8b253661a40", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:34:50.163Z", "updatedAt": "2025-12-03T07:34:50.163Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.164
cfbf1c3a-f9c4-4d61-8515-f8bbe9bf196b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ec45c1f4-a9e5-42dc-a02b-754cdfa94809	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "ec45c1f4-a9e5-42dc-a02b-754cdfa94809", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:34:50.166Z", "updatedAt": "2025-12-03T07:34:50.166Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.167
7281e5fc-dbe8-4acd-a886-991b002a9337	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f67b6b48-0678-4c57-a610-79087a862baf	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "f67b6b48-0678-4c57-a610-79087a862baf", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:34:50.169Z", "updatedAt": "2025-12-03T07:34:50.169Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.17
61f75fe8-76df-494f-965a-80ef6e8787f9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0ec036ed-1d67-45fe-8ede-31e42cb726ce	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "0ec036ed-1d67-45fe-8ede-31e42cb726ce", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:34:50.178Z", "updatedAt": "2025-12-03T07:34:50.178Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.18
74ac86ed-88ab-4b0e-9044-08116f436a8c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c862dc0e-7b9e-4bc7-b219-47b6dd52fc90	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c862dc0e-7b9e-4bc7-b219-47b6dd52fc90", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:34:50.186Z", "updatedAt": "2025-12-03T07:34:50.186Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.187
1d2cdc07-ec8b-451a-a449-c5896373d100	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	2bb2dd6d-ca74-466d-8073-8e8650c905a2	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự admin-employee-id-001	\N	{"id": "2bb2dd6d-ca74-466d-8073-8e8650c905a2", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-12-03T07:01:12.824Z", "updatedAt": "2025-12-03T07:34:50.199Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": -581000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 581000, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.202
cbdc3e7c-b352-4f09-80e7-615ca7b0b5b5	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ea8dd588-8fdc-4d86-add9-3dad2ecddbaa	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "ea8dd588-8fdc-4d86-add9-3dad2ecddbaa", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:34:50.178Z", "updatedAt": "2025-12-03T07:34:50.178Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.18
c977cc4d-8f39-4f48-8207-19da407b2435	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8dfe2ec7-5334-4f73-9343-ef28d8e926ad	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "8dfe2ec7-5334-4f73-9343-ef28d8e926ad", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:34:50.205Z", "updatedAt": "2025-12-03T07:34:50.205Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.207
a5435d7e-ced9-4fad-973b-8cfb7c9977ac	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	6093da84-992e-439a-b6c5-019feb84d2b3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6093da84-992e-439a-b6c5-019feb84d2b3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:34:50.217Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -25754972, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 47150822, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 184, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.219
d0ecffdb-8797-4505-9648-f605607717e5	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.821Z", "updatedAt": "2025-12-03T07:34:50.198Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": -30329140, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 57336640, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 184, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:34:50.203
36ee6d25-58f8-411f-9ce2-78b605e83a06	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	10dd887c-c576-40d4-8c93-c38383b689a5	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "10dd887c-c576-40d4-8c93-c38383b689a5", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:44:32.928Z", "updatedAt": "2025-12-03T07:44:32.928Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.941
7c13064e-557b-446d-b524-0649da438d6c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9a298819-a258-40d8-b3ec-95eed3cfd191	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "9a298819-a258-40d8-b3ec-95eed3cfd191", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:44:32.928Z", "updatedAt": "2025-12-03T07:44:32.928Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.94
4101b808-1be8-43f3-8f50-bc7d705a463c	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	3c808570-fc2d-4c88-aa10-80439487da0d	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "3c808570-fc2d-4c88-aa10-80439487da0d", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 500000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:44:32.928Z", "baseSalary": 4000000, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "totalSalary": 500000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 0, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.94
f3c1d66e-7f63-4b0d-a4c2-424cada2b735	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	bf553a4d-b335-4f06-9aad-e39ba8df5d4e	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "bf553a4d-b335-4f06-9aad-e39ba8df5d4e", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-01", "createdAt": "2025-12-03T07:44:32.928Z", "updatedAt": "2025-12-03T07:44:32.928Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.94
7b97189c-64cb-4580-967b-ae3410cf279d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	844627b5-9453-4fcf-9de1-c7e219bbfcea	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "844627b5-9453-4fcf-9de1-c7e219bbfcea", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-02", "createdAt": "2025-12-03T07:44:32.974Z", "updatedAt": "2025-12-03T07:44:32.974Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.976
276997f7-5fef-4d85-a6de-e44c8d0b4100	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	200ce2ad-b782-4240-af46-2a9ce7915890	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "200ce2ad-b782-4240-af46-2a9ce7915890", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:44:32.974Z", "updatedAt": "2025-12-03T07:44:32.974Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.977
a437a871-5565-4d1e-af68-e66d3f7560e7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e23296c4-7808-448b-9312-e23ad5beda92	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e23296c4-7808-448b-9312-e23ad5beda92", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-02", "createdAt": "2025-12-03T07:44:32.976Z", "updatedAt": "2025-12-03T07:44:32.976Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.978
7f1775e0-124b-4a5e-9fdc-1c3dea46fec1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	44ea59a2-feed-48a5-980f-b3804a295822	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "44ea59a2-feed-48a5-980f-b3804a295822", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:44:32.986Z", "updatedAt": "2025-12-03T07:44:32.986Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.989
79c82afb-3ff7-4d4d-ae13-3ebb69d8568f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ea249b48-99e4-4242-9ec9-c8281b503f09	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "ea249b48-99e4-4242-9ec9-c8281b503f09", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:44:32.986Z", "updatedAt": "2025-12-03T07:44:32.986Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.989
978ecab8-e386-4936-8905-3f098ec0a969	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3d1a9fa5-5bd0-45dc-993a-da8932e66074	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "3d1a9fa5-5bd0-45dc-993a-da8932e66074", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-03", "createdAt": "2025-12-03T07:44:32.986Z", "updatedAt": "2025-12-03T07:44:32.986Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:32.99
149c830c-0f81-4000-8711-ff5d9b0c52bb	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	61d575af-8b39-4efa-866e-2f26b2ca7073	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "61d575af-8b39-4efa-866e-2f26b2ca7073", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:44:33.000Z", "updatedAt": "2025-12-03T07:44:33.000Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.002
eeda585d-1137-40ab-9fa7-1c2883011084	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c8d4b24b-769d-4942-97ca-b08927b756e8	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c8d4b24b-769d-4942-97ca-b08927b756e8", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:44:33.000Z", "updatedAt": "2025-12-03T07:44:33.000Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.002
91d47d44-34cf-4d9c-95f1-df63939cce84	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e31f441a-5d34-4516-8fe1-9aa91099dd38	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "e31f441a-5d34-4516-8fe1-9aa91099dd38", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-04", "createdAt": "2025-12-03T07:44:32.999Z", "updatedAt": "2025-12-03T07:44:32.999Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.002
adae8f2a-87f1-4110-aa5b-a6394db7a117	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	916f3644-71be-4280-a4ff-dafb9c4a7caa	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "916f3644-71be-4280-a4ff-dafb9c4a7caa", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:44:33.012Z", "updatedAt": "2025-12-03T07:44:33.012Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.014
077aac78-8fdb-46ad-980a-3845f3ca0754	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b69fbe96-3d25-4da3-931b-1eceea2bb276	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "b69fbe96-3d25-4da3-931b-1eceea2bb276", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:44:33.030Z", "updatedAt": "2025-12-03T07:44:33.030Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.031
c774d5b9-ec92-4c9b-b00d-c3ce2ec195c6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e4206cd6-9a8c-4833-9832-a11dc12b5053	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e4206cd6-9a8c-4833-9832-a11dc12b5053", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:44:33.031Z", "updatedAt": "2025-12-03T07:44:33.031Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.033
9da55457-9e42-4ef1-a1d4-4818b95274d7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ff9ae4f5-06ae-4bce-9c4b-0585037cb606	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "ff9ae4f5-06ae-4bce-9c4b-0585037cb606", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:44:33.037Z", "updatedAt": "2025-12-03T07:44:33.037Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.038
9ae87dd9-5600-4516-97be-54af6a05715c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3cfccaf2-381a-4e85-b799-1cf2225245a8	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3cfccaf2-381a-4e85-b799-1cf2225245a8", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:44:33.045Z", "updatedAt": "2025-12-03T07:44:33.045Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.046
b133b8e8-ffd1-42f0-b94d-06cdd4e8cdcf	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1eb1a166-37a5-43cf-8d80-179a94474373	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "1eb1a166-37a5-43cf-8d80-179a94474373", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:44:33.052Z", "updatedAt": "2025-12-03T07:44:33.052Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.053
d011d418-5c91-4e36-9853-5896c0919246	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6442c831-1e01-45ab-9016-f8846141253a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "6442c831-1e01-45ab-9016-f8846141253a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:44:33.059Z", "updatedAt": "2025-12-03T07:44:33.059Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.061
27e07799-71ad-4f7d-b35d-ed0e5c5c2c8d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c4e70b6c-bea8-49fa-a957-1011ebbcb7b2	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "c4e70b6c-bea8-49fa-a957-1011ebbcb7b2", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:44:33.062Z", "updatedAt": "2025-12-03T07:44:33.062Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.064
f36ae9af-77a0-48bd-a70f-9d7824cc12b4	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f8667c86-72c9-45c4-8f28-822f86a3c9fe	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "f8667c86-72c9-45c4-8f28-822f86a3c9fe", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:44:33.077Z", "updatedAt": "2025-12-03T07:44:33.077Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.079
69225fbd-75fb-4eb6-bf70-f7cdf860834a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b5d74c46-0b96-493c-aea7-275569a8f2db	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "b5d74c46-0b96-493c-aea7-275569a8f2db", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:44:33.080Z", "updatedAt": "2025-12-03T07:44:33.080Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.081
6b8a7890-c1a1-4c23-9980-5a910eeb4789	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	aa1a7186-715c-4abc-b299-651c906f4a45	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "aa1a7186-715c-4abc-b299-651c906f4a45", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:44:33.083Z", "updatedAt": "2025-12-03T07:44:33.083Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.085
f6415884-280f-4b23-ba19-7e3ca0a74841	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f82e509a-7e65-44d1-9c1a-a89792d3e118	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "f82e509a-7e65-44d1-9c1a-a89792d3e118", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:44:33.095Z", "updatedAt": "2025-12-03T07:44:33.095Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.096
6a0b0c38-3d1c-4c8a-be9a-faf125d7ae54	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	29489cb4-2d11-4f6d-b3f1-d0bb17d7873c	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "29489cb4-2d11-4f6d-b3f1-d0bb17d7873c", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:44:33.098Z", "updatedAt": "2025-12-03T07:44:33.098Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.1
9f93dc45-c757-494f-aa25-2768b92b4c1b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7ed10a78-95b3-44a5-ad3b-6e158de46907	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "7ed10a78-95b3-44a5-ad3b-6e158de46907", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:44:33.100Z", "updatedAt": "2025-12-03T07:44:33.100Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.101
6fef7288-b034-4ebe-a64d-aea6eba8953b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9561b045-a103-4d71-9abc-77f59374d484	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "9561b045-a103-4d71-9abc-77f59374d484", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:44:33.107Z", "updatedAt": "2025-12-03T07:44:33.107Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.11
1a755151-1d06-40ba-96e3-5366c13e9ada	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	10d6728c-f2be-4b03-a101-f3b96967ab56	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "10d6728c-f2be-4b03-a101-f3b96967ab56", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:44:33.115Z", "updatedAt": "2025-12-03T07:44:33.115Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.116
ba49c067-9eb6-4163-85a9-c3c9f5d04cd7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	01f446c3-b64b-41b3-80fb-bec71c02cd26	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "01f446c3-b64b-41b3-80fb-bec71c02cd26", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-07", "createdAt": "2025-12-03T07:44:33.012Z", "updatedAt": "2025-12-03T07:44:33.012Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.014
8a14c105-7b4a-4aca-ba9c-0a0e49fd6782	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	25166773-b461-4da7-9f73-3b919b5a2ba7	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "25166773-b461-4da7-9f73-3b919b5a2ba7", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:44:33.020Z", "updatedAt": "2025-12-03T07:44:33.020Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.022
09d75a2c-f672-48d2-8b6a-185ad3438ed7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	33963d36-b0c9-47d8-be92-11f5e9445f18	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "33963d36-b0c9-47d8-be92-11f5e9445f18", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:44:33.023Z", "updatedAt": "2025-12-03T07:44:33.023Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.025
6e1e14be-ac21-406e-ac23-dfb5e2fe8fad	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	38e66ffc-07b4-431c-9a25-85519ee27077	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "38e66ffc-07b4-431c-9a25-85519ee27077", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-09", "createdAt": "2025-12-03T07:44:33.031Z", "updatedAt": "2025-12-03T07:44:33.031Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.032
51bbb82f-b0ef-414d-84cd-652c37c61c61	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fa841ea8-6180-4985-b610-18f158d87a8a	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "fa841ea8-6180-4985-b610-18f158d87a8a", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:44:33.037Z", "updatedAt": "2025-12-03T07:44:33.037Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.04
11234b21-7c77-496e-8b73-385cead1a7c8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e20ec6a2-9295-47d0-8d4c-3dead665e197	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e20ec6a2-9295-47d0-8d4c-3dead665e197", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:44:33.045Z", "updatedAt": "2025-12-03T07:44:33.045Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.046
f5bee221-f0a3-4e72-ab93-fd30a0258ed0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f9dce08e-74bc-4796-aa97-606c6c0e0b9b	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "f9dce08e-74bc-4796-aa97-606c6c0e0b9b", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:44:33.068Z", "updatedAt": "2025-12-03T07:44:33.068Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.069
fe5e5db3-7ef8-4ee4-9b9f-4ae083ae1a3f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	cd302e1f-c681-4fc8-8528-7f56c5693f3c	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "cd302e1f-c681-4fc8-8528-7f56c5693f3c", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:44:33.070Z", "updatedAt": "2025-12-03T07:44:33.070Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.072
7210b12e-94ff-456c-92b3-62e75e1154a3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	a2f02293-a5f6-408c-9687-f61192e10531	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "a2f02293-a5f6-408c-9687-f61192e10531", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-17", "createdAt": "2025-12-03T07:44:33.078Z", "updatedAt": "2025-12-03T07:44:33.078Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.079
3c2f60d7-9942-418b-8754-65fcb4a905c9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	5d94a515-af5d-4121-bbde-f3ef218dfa37	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "5d94a515-af5d-4121-bbde-f3ef218dfa37", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-18", "createdAt": "2025-12-03T07:44:33.083Z", "updatedAt": "2025-12-03T07:44:33.083Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.084
6c22db59-903b-41a4-9e61-eeeca4ade8ee	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	71cc12d4-467a-4de0-8891-8e674d2a7c75	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "71cc12d4-467a-4de0-8891-8e674d2a7c75", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:44:33.093Z", "updatedAt": "2025-12-03T07:44:33.093Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.094
b7c2c065-c658-4980-84d4-fdf6a1d2a0bf	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e9317731-62bd-47cc-973d-afaa14f76277	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e9317731-62bd-47cc-973d-afaa14f76277", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:44:33.093Z", "updatedAt": "2025-12-03T07:44:33.093Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.095
aeac684e-8648-486b-9a5c-8572e7009339	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	12cfd742-4bc0-4266-b0d5-82e9ceafa436	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "12cfd742-4bc0-4266-b0d5-82e9ceafa436", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:44:33.107Z", "updatedAt": "2025-12-03T07:44:33.107Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.11
2902ffdf-e013-4bea-8808-49c9813bc6c0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f8f5abab-0f01-4c55-a32b-50d7adc4e02a	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "f8f5abab-0f01-4c55-a32b-50d7adc4e02a", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:44:33.115Z", "updatedAt": "2025-12-03T07:44:33.115Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.116
1fc95f9a-66ef-449a-8448-399bf228009d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e727d755-91fe-44f1-8dd9-9b5475f041d0	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "e727d755-91fe-44f1-8dd9-9b5475f041d0", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:44:33.118Z", "updatedAt": "2025-12-03T07:44:33.118Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.119
6b5c70a1-5ca3-401c-b67d-916006915ec8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	712d4eff-b7cc-4e72-ab68-6eb5a27df5c3	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "712d4eff-b7cc-4e72-ab68-6eb5a27df5c3", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-25", "createdAt": "2025-12-03T07:44:33.120Z", "updatedAt": "2025-12-03T07:44:33.120Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.12
246c8533-12a6-4936-9b90-6996ccb3f876	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	03a43d18-74c4-4fa7-bb31-4241ac958302	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "03a43d18-74c4-4fa7-bb31-4241ac958302", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-08", "createdAt": "2025-12-03T07:44:33.023Z", "updatedAt": "2025-12-03T07:44:33.023Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.025
baf8653e-d3ae-4fca-a17c-c1e6c879e736	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	75f32310-e08d-4744-8641-e0203508bbb2	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "75f32310-e08d-4744-8641-e0203508bbb2", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-10", "createdAt": "2025-12-03T07:44:33.037Z", "updatedAt": "2025-12-03T07:44:33.037Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.039
0dd7fbbb-3f6f-4680-9a8b-92e961eb6854	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fba870fe-0e59-43d8-857c-fd8590216653	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "fba870fe-0e59-43d8-857c-fd8590216653", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-11", "createdAt": "2025-12-03T07:44:33.045Z", "updatedAt": "2025-12-03T07:44:33.045Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.046
21f0ace5-5946-4b02-8634-46e764294b6f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7e0227e3-321c-432a-b70c-711f3e57d370	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "7e0227e3-321c-432a-b70c-711f3e57d370", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-14", "createdAt": "2025-12-03T07:44:33.052Z", "updatedAt": "2025-12-03T07:44:33.052Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.053
0d185816-2637-4ea9-90e3-0737600dac9d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3afeba7b-0f13-4a7d-bc06-e8358b36510f	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3afeba7b-0f13-4a7d-bc06-e8358b36510f", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:44:33.053Z", "updatedAt": "2025-12-03T07:44:33.053Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.054
a342e2f8-c819-47ea-9694-89b44ab2178f	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c19207c8-3f4c-4e86-97bf-7bd5c3a336f2	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "c19207c8-3f4c-4e86-97bf-7bd5c3a336f2", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-15", "createdAt": "2025-12-03T07:44:33.060Z", "updatedAt": "2025-12-03T07:44:33.060Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.061
9dc84ace-2813-4ffb-a9ed-768a95c4608e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	809e09a7-1062-4c7d-a7db-6a045226e1a9	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "809e09a7-1062-4c7d-a7db-6a045226e1a9", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-16", "createdAt": "2025-12-03T07:44:33.068Z", "updatedAt": "2025-12-03T07:44:33.068Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.069
943ce326-9d17-42ac-9ef5-89b3e5abbf67	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9e48c106-5c8f-4d79-b14c-0d3e9dd9be13	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "9e48c106-5c8f-4d79-b14c-0d3e9dd9be13", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-21", "createdAt": "2025-12-03T07:44:33.085Z", "updatedAt": "2025-12-03T07:44:33.085Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.087
5a85ba59-c3f8-4eaf-ad41-eb3375a90e19	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	54aca797-e23c-40db-b1d7-835e85542b35	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "54aca797-e23c-40db-b1d7-835e85542b35", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-22", "createdAt": "2025-12-03T07:44:33.098Z", "updatedAt": "2025-12-03T07:44:33.098Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.099
1d42f074-ab82-435e-a714-3d243fe0f117	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	95f124cb-cc1b-4dd8-a115-981af3f9c133	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "95f124cb-cc1b-4dd8-a115-981af3f9c133", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-23", "createdAt": "2025-12-03T07:44:33.103Z", "updatedAt": "2025-12-03T07:44:33.103Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.106
921b2403-9992-4b99-b1e9-ed484f6a0457	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	858e5a44-faf8-438f-91b4-06060768b371	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "858e5a44-faf8-438f-91b4-06060768b371", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-24", "createdAt": "2025-12-03T07:44:33.112Z", "updatedAt": "2025-12-03T07:44:33.112Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.113
4809efb6-fceb-4b1e-a645-6f26378efaff	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	77369a91-4cfb-4685-8d17-41cea948f494	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "77369a91-4cfb-4685-8d17-41cea948f494", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:44:33.119Z", "updatedAt": "2025-12-03T07:44:33.119Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.12
b2385fea-e7b6-405e-b27a-05be57c137a3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9a5805ca-af2c-4c4f-b730-136087a86ff4	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "9a5805ca-af2c-4c4f-b730-136087a86ff4", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:44:33.136Z", "updatedAt": "2025-12-03T07:44:33.136Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.137
7b7fd9db-cfc9-4514-94d5-a12d300f0195	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b8a2b003-c738-49b4-86d8-e3c606b30c29	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "b8a2b003-c738-49b4-86d8-e3c606b30c29", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-02", "createdAt": "2025-12-03T07:44:48.792Z", "updatedAt": "2025-12-03T07:44:48.792Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.795
172ca708-91e7-4f7f-9462-8c659229612d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	377dc0b8-305a-4e85-8a84-1f6baa0073f7	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "377dc0b8-305a-4e85-8a84-1f6baa0073f7", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-02", "createdAt": "2025-12-03T07:44:48.796Z", "updatedAt": "2025-12-03T07:44:48.796Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.798
beef67c1-f8e2-41c3-903e-0ff72d1051ed	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	73275c55-be42-4a8c-a43f-0f044c96d534	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "73275c55-be42-4a8c-a43f-0f044c96d534", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-04", "createdAt": "2025-12-03T07:44:48.817Z", "updatedAt": "2025-12-03T07:44:48.817Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.818
ea43209e-1161-4f2f-bb66-f45be4b05ad4	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e15c87c2-e4d8-40fa-a5f2-272807b92a42	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "e15c87c2-e4d8-40fa-a5f2-272807b92a42", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:44:33.124Z", "updatedAt": "2025-12-03T07:44:33.124Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.125
39a36fe2-19c0-457a-b546-aee44a218c55	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	783a1da2-f781-4c73-8796-a2cf572bf7d3	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "783a1da2-f781-4c73-8796-a2cf572bf7d3", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-28", "createdAt": "2025-12-03T07:44:33.126Z", "updatedAt": "2025-12-03T07:44:33.126Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.127
cac983e5-157c-49e9-adf6-d0e3e2470aea	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	caca239f-5b94-48c1-bd2c-812745edc64c	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "caca239f-5b94-48c1-bd2c-812745edc64c", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:44:33.130Z", "updatedAt": "2025-12-03T07:44:33.130Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.131
0dc991c6-ce7e-4c96-a6dd-d6ddccce64da	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	31c4d252-cb36-4282-89e1-b87b857964b4	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "31c4d252-cb36-4282-89e1-b87b857964b4", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:44:33.131Z", "updatedAt": "2025-12-03T07:44:33.131Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.132
c2fb4697-4524-4dda-8dc0-8161eda4bf1e	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d19c9010-e189-48d8-b945-4f0d2cd9286d	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "d19c9010-e189-48d8-b945-4f0d2cd9286d", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-12-30", "createdAt": "2025-12-03T07:44:33.134Z", "updatedAt": "2025-12-03T07:44:33.134Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.136
c4816e62-254c-4531-a791-afd3121192b1	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	2bb2dd6d-ca74-466d-8073-8e8650c905a2	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự admin-employee-id-001	\N	{"id": "2bb2dd6d-ca74-466d-8073-8e8650c905a2", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-12-03T07:01:12.824Z", "updatedAt": "2025-12-03T07:44:33.148Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": 0, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 184, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.15
5d3fffa5-61a1-4e5a-b3b1-4f16704aeb6c	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	6093da84-992e-439a-b6c5-019feb84d2b3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6093da84-992e-439a-b6c5-019feb84d2b3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.820Z", "updatedAt": "2025-12-03T07:44:33.149Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -3004152, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 24400002, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 184, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.151
cc650660-e2d7-4c05-a7d9-c6e9d70cc952	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	16a49284-f15c-48f7-b73a-88d9a1b02286	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "16a49284-f15c-48f7-b73a-88d9a1b02286", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-02", "createdAt": "2025-12-03T07:44:48.797Z", "updatedAt": "2025-12-03T07:44:48.797Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.8
b82eddcb-2897-4691-b7be-ee11cf95ff62	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d28c2dc7-2bd1-445f-b92f-bf2a6054e05f	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "d28c2dc7-2bd1-445f-b92f-bf2a6054e05f", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-03", "createdAt": "2025-12-03T07:44:48.803Z", "updatedAt": "2025-12-03T07:44:48.803Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.808
83b34b48-66bc-43e9-9ec9-e8f1974cccdd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8c7f0af1-257e-4996-8d68-713b5d1619c4	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "8c7f0af1-257e-4996-8d68-713b5d1619c4", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:44:33.126Z", "updatedAt": "2025-12-03T07:44:33.126Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.127
a4ae0b2f-1f57-40ac-a906-01ce06ac8109	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7c1f8763-f2a4-45b2-804d-ffc891011e5d	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "7c1f8763-f2a4-45b2-804d-ffc891011e5d", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-12-29", "createdAt": "2025-12-03T07:44:33.131Z", "updatedAt": "2025-12-03T07:44:33.131Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.132
47adb014-644e-49b5-b7a3-6b74c55e8740	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3	Tạo/cập nhật bảng lương tháng 12/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3", "year": 2025, "bonus": 0, "month": 12, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-03T07:01:12.821Z", "updatedAt": "2025-12-03T07:44:33.144Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": -2583411, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 29590911, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 184, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:33.147
fa69ba5e-593a-4027-9956-3c62b4386bce	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	cb3e9b2c-5593-4720-bf8b-d3c8a604082d	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 49f6605c-e52a-4e5f-9462-ad1d23b7a599	\N	{"id": "cb3e9b2c-5593-4720-bf8b-d3c8a604082d", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 500000, "createdAt": "2025-12-03T07:44:48.794Z", "updatedAt": "2025-12-03T07:44:48.794Z", "baseSalary": 4000000, "employeeId": "49f6605c-e52a-4e5f-9462-ad1d23b7a599", "totalSalary": 500000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 0, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 0, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.811
9cc8348a-8e31-4c1b-bcd7-2f18b79132b3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	247332b5-593f-4955-b35b-f50d0e92cccc	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "247332b5-593f-4955-b35b-f50d0e92cccc", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-04", "createdAt": "2025-12-03T07:44:48.814Z", "updatedAt": "2025-12-03T07:44:48.814Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.815
5d72d9ac-9239-4a96-84fc-b46d6952ccc4	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	4a9ffbef-5d7a-4b8b-8430-c107917a7b2b	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "4a9ffbef-5d7a-4b8b-8430-c107917a7b2b", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-10", "createdAt": "2025-12-03T07:44:48.843Z", "updatedAt": "2025-12-03T07:44:48.843Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.845
78fd9845-5b3b-4e9f-b683-5510712a8465	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	75db7393-1944-41ad-b5eb-4805579af3c0	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "75db7393-1944-41ad-b5eb-4805579af3c0", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-12", "createdAt": "2025-12-03T07:44:48.861Z", "updatedAt": "2025-12-03T07:44:48.861Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.862
fcd2b99f-5faa-4ef3-9ae9-90e20f346e49	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b62e7773-38d0-45ed-ac7a-86ce2df7ebac	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "b62e7773-38d0-45ed-ac7a-86ce2df7ebac", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-12", "createdAt": "2025-12-03T07:44:48.862Z", "updatedAt": "2025-12-03T07:44:48.862Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.863
8d237699-0d6c-4416-9be3-60a694daebd0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e1b8a8ef-3109-4e00-a273-59496b325d1d	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "e1b8a8ef-3109-4e00-a273-59496b325d1d", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-16", "createdAt": "2025-12-03T07:44:48.875Z", "updatedAt": "2025-12-03T07:44:48.875Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.876
76dd2002-eb4b-4de3-ba15-78cf617764c9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	beb67e1c-cc02-42c4-aec0-61fd348daf46	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "beb67e1c-cc02-42c4-aec0-61fd348daf46", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-17", "createdAt": "2025-12-03T07:44:48.877Z", "updatedAt": "2025-12-03T07:44:48.877Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.878
bdd0d8d0-1d8b-4ab4-804c-ff4a066238c9	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d9917af9-7c16-47fa-a29c-4d3245128caf	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "d9917af9-7c16-47fa-a29c-4d3245128caf", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-17", "createdAt": "2025-12-03T07:44:48.879Z", "updatedAt": "2025-12-03T07:44:48.879Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.88
97edfe8b-98b8-4507-8b17-3ec140fcacd4	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	af86c41e-c98e-4cbd-9624-f9864565b5b6	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "af86c41e-c98e-4cbd-9624-f9864565b5b6", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-19", "createdAt": "2025-12-03T07:44:48.891Z", "updatedAt": "2025-12-03T07:44:48.891Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.892
9cfb880f-6751-4a57-a443-ada4686ebdd7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3a9d4223-3c63-4e27-a2ae-dd213d7105be	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "3a9d4223-3c63-4e27-a2ae-dd213d7105be", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-19", "createdAt": "2025-12-03T07:44:48.892Z", "updatedAt": "2025-12-03T07:44:48.892Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.894
99a968b0-dd0c-4c1a-a038-5eafc16359f0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f1b1948e-f353-4ff5-9e7b-1f916fc0edea	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "f1b1948e-f353-4ff5-9e7b-1f916fc0edea", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-26", "createdAt": "2025-12-03T07:44:48.914Z", "updatedAt": "2025-12-03T07:44:48.914Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.915
2aceba5a-c457-46a8-90af-d2445a25c85a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3d3bbc17-f49a-42cc-9841-10c2c82de0be	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "3d3bbc17-f49a-42cc-9841-10c2c82de0be", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-03", "createdAt": "2025-12-03T07:44:48.805Z", "updatedAt": "2025-12-03T07:44:48.805Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.808
6b44d825-f4e7-4959-aa99-33eef2b3a0d8	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	78793379-11f3-49b6-af5c-13901ebc97bc	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "78793379-11f3-49b6-af5c-13901ebc97bc", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-03", "createdAt": "2025-12-03T07:44:48.811Z", "updatedAt": "2025-12-03T07:44:48.811Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.813
5bab058a-9ffe-47d0-a155-ee40c86b2bd2	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	0e557255-1d1e-468d-a11e-acaa062df3c4	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "0e557255-1d1e-468d-a11e-acaa062df3c4", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-04", "createdAt": "2025-12-03T07:44:48.814Z", "updatedAt": "2025-12-03T07:44:48.814Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.815
65aba725-57df-4872-a412-388dbde76eed	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	347c0827-29e6-4f8f-9445-f41acf225fb3	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "347c0827-29e6-4f8f-9445-f41acf225fb3", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-05", "createdAt": "2025-12-03T07:44:48.823Z", "updatedAt": "2025-12-03T07:44:48.823Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.824
6ab3bdf1-45f6-4178-9da5-9f2aaac93ee1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	b5d2d73a-361b-4da1-8236-661cae31a54a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "b5d2d73a-361b-4da1-8236-661cae31a54a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-06", "createdAt": "2025-12-03T07:44:48.827Z", "updatedAt": "2025-12-03T07:44:48.827Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.828
13a18407-578d-499f-80d6-eebbc02f41bf	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	1cbc4b4f-0656-4baa-9cc6-39e42cf710d7	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "1cbc4b4f-0656-4baa-9cc6-39e42cf710d7", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-06", "createdAt": "2025-12-03T07:44:48.829Z", "updatedAt": "2025-12-03T07:44:48.829Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.83
f29a0bf3-fd47-4306-ad52-0894220e476d	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2f68616a-72b8-40a3-8a34-4216c568481b	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "2f68616a-72b8-40a3-8a34-4216c568481b", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-06", "createdAt": "2025-12-03T07:44:48.831Z", "updatedAt": "2025-12-03T07:44:48.831Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.833
3429ab03-c28a-40ba-81a6-58b1b619e72c	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	41a673eb-093e-4596-92ff-9a228ea2093c	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "41a673eb-093e-4596-92ff-9a228ea2093c", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-09", "createdAt": "2025-12-03T07:44:48.833Z", "updatedAt": "2025-12-03T07:44:48.833Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.834
36e9107d-5ab5-4d79-a760-55fd2f6164f5	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7cbb8a7f-f813-49bb-b565-ef3b2ba822b9	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "7cbb8a7f-f813-49bb-b565-ef3b2ba822b9", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-11", "createdAt": "2025-12-03T07:44:48.850Z", "updatedAt": "2025-12-03T07:44:48.850Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.851
bf1b3e21-0fe7-435d-a57a-cbee3d828feb	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6aec761d-7ed3-4542-8743-562015cd7eeb	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "6aec761d-7ed3-4542-8743-562015cd7eeb", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-11", "createdAt": "2025-12-03T07:44:48.851Z", "updatedAt": "2025-12-03T07:44:48.851Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.852
44b851ed-e3fc-4169-94e0-397c5d7a7639	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	19840474-2892-4679-b3d5-0ff00965747c	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "19840474-2892-4679-b3d5-0ff00965747c", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-13", "createdAt": "2025-12-03T07:44:48.864Z", "updatedAt": "2025-12-03T07:44:48.864Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.865
dfb58c1c-1383-4d1b-997d-c8de5fc6f09a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	688f01e9-1c80-454e-97c2-9ee05d065132	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "688f01e9-1c80-454e-97c2-9ee05d065132", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-13", "createdAt": "2025-12-03T07:44:48.866Z", "updatedAt": "2025-12-03T07:44:48.866Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.867
f3f32b63-ee94-463c-b530-51fb5045aeae	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	afba634d-fdbc-4f52-a353-a6407aa5792d	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afba634d-fdbc-4f52-a353-a6407aa5792d", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-13", "createdAt": "2025-12-03T07:44:48.867Z", "updatedAt": "2025-12-03T07:44:48.867Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.868
ac831d6b-9973-4d0d-9679-bbc61cef77ea	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	f37e15c1-977b-421f-a6df-a9f37e952e53	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "f37e15c1-977b-421f-a6df-a9f37e952e53", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-16", "createdAt": "2025-12-03T07:44:48.869Z", "updatedAt": "2025-12-03T07:44:48.869Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.87
40d913f4-95af-4eb6-99e9-d3037006fdc3	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7004f5b4-43c9-44b1-bc07-13bcaa7afab3	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "7004f5b4-43c9-44b1-bc07-13bcaa7afab3", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-17", "createdAt": "2025-12-03T07:44:48.880Z", "updatedAt": "2025-12-03T07:44:48.880Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.881
44edc4a3-f158-40db-b6c0-6dccd6358ddd	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fcfd8684-92e1-4cab-9722-a96023c5f738	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "fcfd8684-92e1-4cab-9722-a96023c5f738", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-18", "createdAt": "2025-12-03T07:44:48.882Z", "updatedAt": "2025-12-03T07:44:48.882Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.883
ba3f09ff-b307-4c1f-9c08-51c272ad1ee7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	18b854fd-98d3-4fe4-a84b-924b9bf5f3b5	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "18b854fd-98d3-4fe4-a84b-924b9bf5f3b5", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-05", "createdAt": "2025-12-03T07:44:48.819Z", "updatedAt": "2025-12-03T07:44:48.819Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.821
42dbac74-9446-462c-9b67-2a4f9319ad23	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7aa5be40-cac9-4078-9907-488f6995bf5f	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "7aa5be40-cac9-4078-9907-488f6995bf5f", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-05", "createdAt": "2025-12-03T07:44:48.825Z", "updatedAt": "2025-12-03T07:44:48.825Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.827
f4725d8f-5bfe-4e62-9077-ebe2e8f3d32a	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	232b31a3-69d0-490b-acf2-5d4ae0fc309a	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "232b31a3-69d0-490b-acf2-5d4ae0fc309a", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-09", "createdAt": "2025-12-03T07:44:48.835Z", "updatedAt": "2025-12-03T07:44:48.835Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.836
01cff026-fc34-4752-afd8-332181efad27	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	68b3b72a-e599-40af-8859-7e07937cb6b6	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "68b3b72a-e599-40af-8859-7e07937cb6b6", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-09", "createdAt": "2025-12-03T07:44:48.836Z", "updatedAt": "2025-12-03T07:44:48.836Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.839
95262c30-73ba-4e37-8638-336e76a810ce	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	569315f7-a1c1-454d-9afe-0bf14c0642d6	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "569315f7-a1c1-454d-9afe-0bf14c0642d6", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-10", "createdAt": "2025-12-03T07:44:48.841Z", "updatedAt": "2025-12-03T07:44:48.841Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.843
e6f18627-5a67-4ea9-8b8c-2571aaba096b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	7e2f4f6f-aaeb-44f0-a8cd-ec2acbcce686	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "7e2f4f6f-aaeb-44f0-a8cd-ec2acbcce686", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-10", "createdAt": "2025-12-03T07:44:48.848Z", "updatedAt": "2025-12-03T07:44:48.848Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.849
c47d0a92-ae84-4006-b8ed-a530bc1484b7	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	d0469237-ec9f-430a-a1b6-b967bbf4da85	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "d0469237-ec9f-430a-a1b6-b967bbf4da85", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-11", "createdAt": "2025-12-03T07:44:48.853Z", "updatedAt": "2025-12-03T07:44:48.853Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.855
47c40f40-7782-4d15-aefe-877b46ef57ba	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	3ebd0e58-a567-459c-ba43-04f051dd75bd	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "3ebd0e58-a567-459c-ba43-04f051dd75bd", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-12", "createdAt": "2025-12-03T07:44:48.858Z", "updatedAt": "2025-12-03T07:44:48.858Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.86
34db2dba-9c42-4adf-ac34-97923e5fab15	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	ddb00c0a-5882-4e01-ac43-e5dc8f64d89f	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "ddb00c0a-5882-4e01-ac43-e5dc8f64d89f", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-16", "createdAt": "2025-12-03T07:44:48.873Z", "updatedAt": "2025-12-03T07:44:48.873Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.875
bc97da22-478d-45c3-a0d5-d3ba2cfb83d6	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	48009ad2-e360-4dbd-9cd5-a66c56a3a43c	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "48009ad2-e360-4dbd-9cd5-a66c56a3a43c", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-19", "createdAt": "2025-12-03T07:44:48.886Z", "updatedAt": "2025-12-03T07:44:48.886Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.889
abb35bf1-edff-41c0-a3d9-a298119c1c54	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	2edaef98-cd38-49b9-a02c-dbcfdbd45464	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "2edaef98-cd38-49b9-a02c-dbcfdbd45464", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-20", "createdAt": "2025-12-03T07:44:48.896Z", "updatedAt": "2025-12-03T07:44:48.896Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.897
07e13146-622d-4e8e-aaef-41476e379333	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	aa8563ce-e11f-46a0-8a55-5bcc3d0def30	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "aa8563ce-e11f-46a0-8a55-5bcc3d0def30", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-23", "createdAt": "2025-12-03T07:44:48.901Z", "updatedAt": "2025-12-03T07:44:48.901Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.902
a4581d3b-5388-4979-abd3-e136325e4518	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	bdfa6f99-667d-424f-a3a2-10dc7ad90404	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "bdfa6f99-667d-424f-a3a2-10dc7ad90404", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-23", "createdAt": "2025-12-03T07:44:48.902Z", "updatedAt": "2025-12-03T07:44:48.902Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.904
2f829379-4305-4844-a25f-da8ca3ec4532	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	126e9502-e1d8-48f7-b48d-b995fb25396a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "126e9502-e1d8-48f7-b48d-b995fb25396a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-24", "createdAt": "2025-12-03T07:44:48.906Z", "updatedAt": "2025-12-03T07:44:48.906Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.908
f63f46b9-639c-4474-877c-da85e13727c0	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	37e8010c-768c-4c96-b234-b0f493ff47d3	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "37e8010c-768c-4c96-b234-b0f493ff47d3", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-27", "createdAt": "2025-12-03T07:44:48.916Z", "updatedAt": "2025-12-03T07:44:48.916Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.917
0ea35542-b5f2-43df-a346-3ca1e8065158	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	64bf10bc-307b-4895-b357-d176c96fa81d	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "64bf10bc-307b-4895-b357-d176c96fa81d", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-27", "createdAt": "2025-12-03T07:44:48.920Z", "updatedAt": "2025-12-03T07:44:48.920Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.922
b95822a2-fad0-4f71-9eed-3f97b47a3429	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c24b8b52-baa0-461c-a1ad-c876bf588826	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "c24b8b52-baa0-461c-a1ad-c876bf588826", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-18", "createdAt": "2025-12-03T07:44:48.884Z", "updatedAt": "2025-12-03T07:44:48.884Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.884
e18a0634-575c-41bb-9434-366a3912c5db	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	9957b91b-6552-4c55-acca-38b7d0e7eb4e	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "9957b91b-6552-4c55-acca-38b7d0e7eb4e", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-18", "createdAt": "2025-12-03T07:44:48.885Z", "updatedAt": "2025-12-03T07:44:48.885Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.886
b0d13eba-77e3-49ae-844b-0e3d4df8cd59	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	fd787a4b-eab7-4dce-ba24-ae9ffd00cbbd	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "fd787a4b-eab7-4dce-ba24-ae9ffd00cbbd", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-20", "createdAt": "2025-12-03T07:44:48.894Z", "updatedAt": "2025-12-03T07:44:48.894Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.896
bc80b86b-6bea-4575-9521-0373631ac235	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	e2704c13-0e40-46f7-9fa2-ef214f531c0f	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "e2704c13-0e40-46f7-9fa2-ef214f531c0f", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-20", "createdAt": "2025-12-03T07:44:48.898Z", "updatedAt": "2025-12-03T07:44:48.898Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.899
448e18b4-501a-410e-b922-69fa27146191	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	11aefedd-87c9-4069-a3dc-81c4594a8030	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "11aefedd-87c9-4069-a3dc-81c4594a8030", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-23", "createdAt": "2025-12-03T07:44:48.899Z", "updatedAt": "2025-12-03T07:44:48.899Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.9
bdc8e786-1714-4f5d-8092-949edb5a911b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	664cde3f-8eb3-44c2-b3e1-6ddd826a26cc	Tạo thưởng/phạt cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "664cde3f-8eb3-44c2-b3e1-6ddd826a26cc", "type": "PENALTY", "amount": 1109091, "reason": "Nghỉ không phép ngày 2025-11-25", "createdAt": "2025-12-03T07:44:48.909Z", "updatedAt": "2025-12-03T07:44:48.909Z", "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.91
345219b5-381e-4355-a36d-6c65ab6b691b	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	6e900244-6b10-4f26-b365-77c4e7d9bc58	Tạo thưởng/phạt cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "6e900244-6b10-4f26-b365-77c4e7d9bc58", "type": "PENALTY", "amount": 1409091, "reason": "Nghỉ không phép ngày 2025-11-26", "createdAt": "2025-12-03T07:44:48.910Z", "updatedAt": "2025-12-03T07:44:48.910Z", "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.911
0f4ac30a-c3f3-49f2-9571-fb52a5465cd1	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8c757a9b-4712-498a-b08b-702496bae74d	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "8c757a9b-4712-498a-b08b-702496bae74d", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-25", "createdAt": "2025-12-03T07:44:48.912Z", "updatedAt": "2025-12-03T07:44:48.912Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.913
df278e65-b7cf-4e29-a01b-d35d99a8ec76	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	8c58eb65-4dad-4b70-b966-07ac9b64d918	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "8c58eb65-4dad-4b70-b966-07ac9b64d918", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-26", "createdAt": "2025-12-03T07:44:48.916Z", "updatedAt": "2025-12-03T07:44:48.916Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.917
34e50f3c-abbb-4eaa-a65b-fd4cf61ebaed	\N	\N	\N	\N	REWARD_PENALTY	CREATE	RewardPenalty	c4fee7af-14a2-49bc-969b-3c3d13f1434a	Tạo thưởng/phạt cho nhân sự admin-employee-id-001	\N	{"id": "c4fee7af-14a2-49bc-969b-3c3d13f1434a", "type": "PENALTY", "amount": 0, "reason": "Nghỉ không phép ngày 2025-11-27", "createdAt": "2025-12-03T07:44:48.923Z", "updatedAt": "2025-12-03T07:44:48.923Z", "employeeId": "admin-employee-id-001"}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.925
ad70999e-8556-4c2a-8bbe-882a85d0d512	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	afde3310-5761-4d81-ba2b-506a971a6dd5	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 503d0ed0-78ce-49c4-becc-73cc90048568	\N	{"id": "afde3310-5761-4d81-ba2b-506a971a6dd5", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 30000000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-11-24T16:14:11.576Z", "updatedAt": "2025-12-03T07:44:48.925Z", "baseSalary": 10000000, "employeeId": "503d0ed0-78ce-49c4-becc-73cc90048568", "totalSalary": 670862, "taxDeduction": 842500, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0.5, "otherDeduction": 26336638, "totalWorkAmount": 31000000, "salaryCoefficient": 3, "standardWorkHours": 160, "insuranceDeduction": 3150000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.927
decc50ee-6850-438b-ab82-5983ea28ea27	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	e197c444-bd19-4bc6-b893-813d54ce154c	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự 51698869-f0f4-4f12-8035-4ec5e48e797e	\N	{"id": "e197c444-bd19-4bc6-b893-813d54ce154c", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 23400000, "salaryV2": 0, "allowance": 1000000, "createdAt": "2025-12-02T16:16:04.884Z", "updatedAt": "2025-12-03T07:44:48.929Z", "baseSalary": 10000000, "employeeId": "51698869-f0f4-4f12-8035-4ec5e48e797e", "totalSalary": -245879, "taxDeduction": 547150, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 21641729, "totalWorkAmount": 24400000, "salaryCoefficient": 2.34, "standardWorkHours": 160, "insuranceDeduction": 2457000}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.931
808576ff-a9c3-46c8-95d3-c75efcfd34aa	\N	\N	\N	\N	PAYROLL	GENERATE_PAYROLL	Payroll	83b267a0-60b2-426e-8b58-b3922a0a8ce6	Tạo/cập nhật bảng lương tháng 11/2025 cho nhân sự admin-employee-id-001	\N	{"id": "83b267a0-60b2-426e-8b58-b3922a0a8ce6", "year": 2025, "bonus": 0, "month": 11, "status": "pending", "salaryV1": 0, "salaryV2": 0, "allowance": 0, "createdAt": "2025-11-24T16:14:11.644Z", "updatedAt": "2025-12-03T07:44:48.931Z", "baseSalary": null, "employeeId": "admin-employee-id-001", "totalSalary": -581000, "taxDeduction": 0, "overtimeHours": 0, "totalOTAmount": 0, "actualWorkDays": 0, "otherDeduction": 581000, "totalWorkAmount": 0, "salaryCoefficient": 1, "standardWorkHours": 160, "insuranceDeduction": 0}	\N	\N	\N	SUCCESS	\N	2025-12-03 07:44:48.932
\.


--
-- TOC entry 5119 (class 0 OID 30264)
-- Dependencies: 234
-- Data for Name: ChatMessage; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ChatMessage" (id, "roomId", "senderId", content, "isRead", "readAt", "createdAt", "updatedAt") FROM stdin;
cb8dc876-626e-4949-804f-9db8ac72ecaa	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	Xin chào mọi người!	t	2025-11-30 03:47:50.022	2025-11-30 03:06:25.038	2025-11-30 03:47:50.024
8e38570c-6f43-4622-a663-1e0b083d1332	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	Hello	t	2025-11-30 03:47:50.022	2025-11-30 03:41:57.833	2025-11-30 03:47:50.024
06f82d47-044b-4084-b20b-08ee9287b16a	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	Hello	t	2025-11-30 03:47:50.022	2025-11-30 03:45:15.017	2025-11-30 03:47:50.024
cee2f3a0-87f1-450c-977b-575876e13fc1	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	chào	t	2025-11-30 03:48:19.165	2025-11-30 03:48:04.827	2025-11-30 03:48:19.166
5be6a233-b300-4291-8514-5387933ed2ec	7dbace39-89f1-465a-8c4e-42c0806b47bc	503d0ed0-78ce-49c4-becc-73cc90048568	Hello	t	2025-11-30 03:48:27.6	2025-11-30 03:48:10.6	2025-11-30 03:48:27.602
5fac9595-5e9e-4059-b65f-cfa014c96d45	7dbace39-89f1-465a-8c4e-42c0806b47bc	503d0ed0-78ce-49c4-becc-73cc90048568	Có anh ạ	t	2025-11-30 11:29:24.449	2025-11-30 11:29:04.66	2025-11-30 11:29:24.45
096d64a8-021b-4be8-9474-dc3cee7e4e19	7dbace39-89f1-465a-8c4e-42c0806b47bc	503d0ed0-78ce-49c4-becc-73cc90048568	Ngày mai mình có sự kiện gì vậy anh	t	2025-11-30 11:29:24.449	2025-11-30 11:29:19.151	2025-11-30 11:29:24.45
e56a986c-2283-4bed-8432-0b56ba0e5150	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	Ê	t	2025-11-30 11:37:53.04	2025-11-30 11:28:52.497	2025-11-30 11:37:53.048
45218d52-74cb-409d-b248-9fd6c398d1f8	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	Hôm nay có khoẻ không em	t	2025-11-30 11:37:53.04	2025-11-30 11:28:59.576	2025-11-30 11:37:53.048
d2d90512-54e8-47d2-a3f8-4337267e4c95	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	Em đừng có chối	t	2025-11-30 11:37:53.04	2025-11-30 11:30:10.087	2025-11-30 11:37:53.048
dcb5072b-0026-4836-bd82-a2b248c3341e	7dbace39-89f1-465a-8c4e-42c0806b47bc	503d0ed0-78ce-49c4-becc-73cc90048568	hi	t	2025-11-30 13:21:08.429	2025-11-30 13:20:36.196	2025-11-30 13:21:08.43
01d27bc2-38d2-418d-be46-9599f73b01e2	b3680944-df02-448d-80ae-fe00589a63a9	503d0ed0-78ce-49c4-becc-73cc90048568	Hi mn	t	2025-11-30 13:29:36.477	2025-11-30 13:29:31.105	2025-11-30 13:29:36.478
8fdf92a9-5f94-4926-8a68-693e80ffc0d1	b3680944-df02-448d-80ae-fe00589a63a9	admin-employee-id-001	Um e	t	2025-11-30 13:31:21.998	2025-11-30 13:29:43.185	2025-11-30 13:31:21.999
b7003ad4-27cb-4ac9-9b77-50b318122985	b3680944-df02-448d-80ae-fe00589a63a9	503d0ed0-78ce-49c4-becc-73cc90048568	da	t	2025-11-30 13:51:35.271	2025-11-30 13:50:33.846	2025-11-30 13:51:35.279
4a633e1f-6a7f-429a-b5b8-b3ed3625a170	b3680944-df02-448d-80ae-fe00589a63a9	admin-employee-id-001	ok e	t	2025-11-30 13:54:49.453	2025-11-30 13:50:38.101	2025-11-30 13:54:49.455
30967935-c2c9-4a38-b2ef-60df7f4e4945	b3680944-df02-448d-80ae-fe00589a63a9	admin-employee-id-001	d	t	2025-11-30 13:54:49.453	2025-11-30 13:50:43.18	2025-11-30 13:54:49.455
3b84860f-4323-41cc-8d7d-ec0585e54453	b3680944-df02-448d-80ae-fe00589a63a9	admin-employee-id-001	c	t	2025-11-30 13:54:49.453	2025-11-30 13:50:45.531	2025-11-30 13:54:49.455
cf51caa4-6c80-45b0-9f64-157d66143455	b3680944-df02-448d-80ae-fe00589a63a9	admin-employee-id-001	um	t	2025-11-30 14:08:49.201	2025-11-30 13:59:37.898	2025-11-30 14:08:49.202
4955ab91-3c43-419e-be3f-f0460880cf34	b3680944-df02-448d-80ae-fe00589a63a9	503d0ed0-78ce-49c4-becc-73cc90048568	e	t	2025-11-30 14:10:55.015	2025-11-30 13:59:41.026	2025-11-30 14:10:55.017
\.


--
-- TOC entry 5117 (class 0 OID 30247)
-- Dependencies: 232
-- Data for Name: ChatRoom; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ChatRoom" (id, "departmentId", name, type, "createdAt", "updatedAt") FROM stdin;
1411e6df-02f1-491f-8d64-135bf28595d1	ca99a3ea-7339-4f2b-8383-d9e049bccdfd	Phòng Phòng Công nghệ	DEPARTMENT_HRM	2025-11-30 03:30:41.239	2025-11-30 03:30:41.239
cb6b75d8-fdf9-43d6-ba7a-e438508074e4	\N	NVA & Administrator	DIRECT_MESSAGE	2025-11-30 03:38:18.812	2025-11-30 03:38:18.812
7dbace39-89f1-465a-8c4e-42c0806b47bc	\N	Thiều Tuấn Anh & Administrator	DIRECT_MESSAGE	2025-11-30 03:00:36.678	2025-11-30 13:20:36.223
b3680944-df02-448d-80ae-fe00589a63a9	\N	Chat chung Agribank	COMPANY_WIDE	2025-11-30 03:09:49.467	2025-11-30 13:59:41.032
d7b8f59d-7ca0-4441-a09b-5922dff4cacb	a4c0eac9-1d46-45dd-a7a1-6997986bb91f	Phòng Phòng Kế toán	DEPARTMENT_HRM	2025-12-03 04:01:44.157	2025-12-03 04:01:44.157
\.


--
-- TOC entry 5118 (class 0 OID 30256)
-- Dependencies: 233
-- Data for Name: ChatRoomParticipant; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."ChatRoomParticipant" (id, "roomId", "employeeId", "joinedAt", "lastReadAt") FROM stdin;
ae794044-7cd6-4f7e-b428-bbe4fb6aa209	7dbace39-89f1-465a-8c4e-42c0806b47bc	503d0ed0-78ce-49c4-becc-73cc90048568	2025-11-30 03:00:36.678	\N
2bca4624-0451-407a-9818-001726c10e65	7dbace39-89f1-465a-8c4e-42c0806b47bc	admin-employee-id-001	2025-11-30 03:00:36.678	\N
60c246be-9101-4417-b4e4-e4681af6f7cd	cb6b75d8-fdf9-43d6-ba7a-e438508074e4	51698869-f0f4-4f12-8035-4ec5e48e797e	2025-11-30 03:38:18.812	\N
b8530e18-4e03-425d-844e-7d7ba3b8fe14	cb6b75d8-fdf9-43d6-ba7a-e438508074e4	admin-employee-id-001	2025-11-30 03:38:18.812	\N
\.


--
-- TOC entry 5105 (class 0 OID 19623)
-- Dependencies: 220
-- Data for Name: Department; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Department" (id, name, description, "createdAt", "updatedAt") FROM stdin;
ca99a3ea-7339-4f2b-8383-d9e049bccdfd	Phòng Công nghệ	Quản lý hệ thống phần mềm và hạ tầng mạng	2025-11-21 07:59:40.696	2025-11-21 07:59:40.696
a4c0eac9-1d46-45dd-a7a1-6997986bb91f	Phòng Kế toán	Quản lý tài chính, thu chi và lương thưởng	2025-11-21 07:59:54.256	2025-11-21 07:59:54.256
fff17afd-8a0a-46c4-99a9-9f6c954ba45a	Phòng Tín dụng	Xử lý hồ sơ vay vốn và chăm sóc khách hàng	2025-11-21 08:00:10.317	2025-11-21 08:00:10.317
e4c620d9-fdf1-4832-86d4-12c9147cbb6f	Phòng Hành chính	Quản lý nhân sự và văn thư	2025-11-21 08:00:23.961	2025-11-21 08:00:23.961
\.


--
-- TOC entry 5104 (class 0 OID 19613)
-- Dependencies: 219
-- Data for Name: Employee; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Employee" (id, "fullName", gender, "dateOfBirth", phone, email, address, "positionId", "departmentId", "startDate", status, "createdAt", "updatedAt", "employeeCode", "hourlyRate", "salaryCoefficient", type) FROM stdin;
503d0ed0-78ce-49c4-becc-73cc90048568	Thiều Tuấn Anh	Nam	2004-09-14 00:00:00	0385151409	a@agribank.com	Văn Lý	a7fe3dee-b043-4198-9f2e-66c239c00ff4	ca99a3ea-7339-4f2b-8383-d9e049bccdfd	2025-11-22 00:00:00	working	2025-11-21 13:54:34.514	2025-11-21 13:54:34.514	EMP769044	\N	3	FULL_TIME
admin-employee-id-001	Administrator	Nam	\N	0123456789	admin@agribank.com	\N	\N	\N	2025-11-21 09:49:47.856	working	2025-11-21 09:49:47.856	2025-11-21 14:42:52.487	EMP-ADMIN	\N	1	FULL_TIME
51698869-f0f4-4f12-8035-4ec5e48e797e	NVA	Nam	2003-06-05 00:00:00	1234567	b@agribank.com	Hà Nội	a7fe3dee-b043-4198-9f2e-66c239c00ff4	a4c0eac9-1d46-45dd-a7a1-6997986bb91f	2025-11-24 00:00:00	working	2025-11-25 02:46:35.077	2025-11-27 15:53:43.591	EMP946579	\N	2.34	FULL_TIME
49f6605c-e52a-4e5f-9462-ad1d23b7a599	Tuan Anh Thieu	Nữ	2004-06-03 00:00:00	123456789	c@agribank.com	Hà Nội	89329dfc-095c-4328-8528-3008e35fa5d3	a4c0eac9-1d46-45dd-a7a1-6997986bb91f	2025-12-03 00:00:00	working	2025-12-03 03:59:14.578	2025-12-03 03:59:14.578	EMP484998	50000	1	PART_TIME
\.


--
-- TOC entry 5115 (class 0 OID 19712)
-- Dependencies: 230
-- Data for Name: Notification; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Notification" (id, "employeeId", type, title, content, "isRead", "createdAt", "updatedAt") FROM stdin;
4eecb3f1-562d-496f-ae16-7553c548753f	admin-employee-id-001	ATTENDANCE	Bạn đã kết ca muộn	Bạn đã kết ca muộn lúc 18:11:16 - 29/11/2025	t	2025-11-29 11:11:16.868	2025-11-29 11:23:13.616
3765e059-3a37-4f12-b91f-d149a48abd4e	admin-employee-id-001	ATTENDANCE	Bạn đã vào ca muộn	Bạn đã vào ca muộn lúc 18:11:10 - 29/11/2025. Muộn 581 phút lúc 18:11:10 - 29/11/2025	t	2025-11-29 11:11:10.526	2025-11-29 11:23:29.377
e3498d33-51b7-461d-8c4f-f91cd5dda475	503d0ed0-78ce-49c4-becc-73cc90048568	SHIFT	Lịch làm việc đã được duyệt	Lịch làm việc ngày 22/11/2025 - Cả ngày của bạn đã được duyệt	f	2025-12-02 14:39:56.462	2025-12-02 14:39:56.462
77506fb0-2a11-4203-9d83-52996a18a35e	51698869-f0f4-4f12-8035-4ec5e48e797e	SHIFT	Lịch làm việc bị từ chối	Lịch làm việc ngày 10/11/2025 - Cả ngày của bạn đã bị từ chối	f	2025-12-02 14:41:01.441	2025-12-02 14:41:01.441
110c832b-9b21-425d-a30f-433bf54713dd	503d0ed0-78ce-49c4-becc-73cc90048568	SHIFT	Lịch làm việc đã được duyệt	Lịch làm việc ngày 03/12/2025 - Ca chiều của bạn đã được duyệt	f	2025-12-02 14:42:13.842	2025-12-02 14:42:13.842
6e4e4b54-d0b5-4290-bdfc-07c105b58e96	503d0ed0-78ce-49c4-becc-73cc90048568	SHIFT	Lịch làm việc bị từ chối	Lịch làm việc ngày 17/12/2025 - Cả ngày của bạn đã bị từ chối	f	2025-12-02 14:54:17.172	2025-12-02 14:54:17.172
74bbdded-e25a-4bc7-82f9-7633229d6de6	503d0ed0-78ce-49c4-becc-73cc90048568	SHIFT	Lịch làm việc bị từ chối	Lịch làm việc ngày 05/12/2025 - Ca chiều của bạn đã bị từ chối	f	2025-12-02 14:54:19.412	2025-12-02 14:54:19.412
04158356-6dbe-419b-8b55-d5c5485b573f	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 21.395.850 VNĐ	f	2025-12-02 16:16:04.929	2025-12-02 16:16:04.929
a20b7c4c-ee64-47c5-8a25-85d412259f38	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 27.007.500 VNĐ	t	2025-12-02 16:16:04.929	2025-12-02 16:16:42.969
3071b410-d166-4171-bb2f-5aec28d3665d	admin-employee-id-001	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 0 VNĐ	t	2025-12-02 16:16:04.929	2025-12-02 16:22:10.116
9fa7415e-7fed-406b-8e3c-8eeeec25a420	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Đã thanh toán lương	Bảng lương tháng 11/2025 của bạn đã được thanh toán. Số tiền: 27.007.500 VNĐ lúc 08:22:16 - 03/12/2025	f	2025-12-03 01:22:16.37	2025-12-03 01:22:16.37
ddf3832c-6058-4553-b973-bc5dcd2808bb	503d0ed0-78ce-49c4-becc-73cc90048568	REQUEST	Đơn Nghỉ phép đã được chấp nhận	Bạn vừa được chấp nhận Đơn Nghỉ phép c5d38e8d-0ad3-4a55-b24a-9a2934ba2777 lúc 08:23:21 - 03/12/2025	f	2025-12-03 01:23:21.626	2025-12-03 01:23:21.626
ba6d772e-b0ba-4f80-84c5-5c77ecf4383e	503d0ed0-78ce-49c4-becc-73cc90048568	ATTENDANCE	Bạn đã vào ca sớm	Bạn đã vào ca sớm lúc 08:26:38 - 03/12/2025	f	2025-12-03 01:26:38.521	2025-12-03 01:26:38.521
76f5851e-2621-4294-b9fe-d34229b536ff	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-02	f	2025-12-03 01:42:08.587	2025-12-03 01:42:08.587
864368af-4d46-4ed9-9c5a-7ddbbc13f4ca	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-03	f	2025-12-03 01:42:08.601	2025-12-03 01:42:08.601
4f623224-375f-4557-9fa1-e31d436ef453	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-02	f	2025-12-03 01:42:08.602	2025-12-03 01:42:08.602
bf03edaf-b951-4b1f-91ba-497b358034e1	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-04	f	2025-12-03 01:42:08.615	2025-12-03 01:42:08.615
4e541524-c456-41ae-96a3-93622727c663	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-03	f	2025-12-03 01:42:08.618	2025-12-03 01:42:08.618
4bd6be1b-d68c-4ab3-9ffb-1134f7b14d5c	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-04	f	2025-12-03 01:42:08.634	2025-12-03 01:42:08.634
54190e43-d7b9-4534-a8e9-f17acd6a3ed5	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-05	f	2025-12-03 01:42:08.636	2025-12-03 01:42:08.636
5e402e31-3370-424a-b5ff-b0dd92e2733e	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-06	f	2025-12-03 01:42:08.652	2025-12-03 01:42:08.652
fe6bceb8-35c8-4089-80e8-8addc9e29a60	admin-employee-id-001	SHIFT	Có lịch làm việc cần duyệt	Nhân viên Thiều Tuấn Anh đã đăng ký lịch làm việc ngày 03/12/2025 - Ca chiều	t	2025-12-02 14:41:53.883	2025-12-03 03:57:49.771
543ccfd4-1441-4a45-aebb-674e0000b103	admin-employee-id-001	SHIFT	Có lịch làm việc cần duyệt	Nhân viên Thiều Tuấn Anh đã đăng ký lịch làm việc ngày 17/12/2025 - Ca chiều	t	2025-12-02 14:49:21.414	2025-12-03 03:57:49.771
226eb14d-4293-49ba-b8f0-87d70f815edf	admin-employee-id-001	SHIFT	Có lịch làm việc cần duyệt	Nhân viên Thiều Tuấn Anh đã đăng ký lịch làm việc ngày 05/12/2025 - Ca chiều	t	2025-12-02 14:53:28.314	2025-12-03 03:57:49.771
f3cbc23e-a59e-4fc6-a541-e044ba00aec2	admin-employee-id-001	REQUEST	Có đơn Nghỉ phép cần duyệt	Nhân viên Thiều Tuấn Anh đã tạo đơn Nghỉ phép c5d38e8d-0ad3-4a55-b24a-9a2934ba2777 lúc 08:23:07 - 03/12/2025	t	2025-12-03 01:23:07.335	2025-12-03 03:57:49.771
b7795466-b22f-4126-8ade-dc1788ddff7c	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-05	f	2025-12-03 01:42:08.653	2025-12-03 01:42:08.653
e10251dc-49b9-40df-a008-4f6c68aee22a	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-06	f	2025-12-03 01:42:08.671	2025-12-03 01:42:08.671
4decec22-6884-4c58-9a5c-9bb8145fc0e8	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-10	f	2025-12-03 01:42:08.708	2025-12-03 01:42:08.708
f2084043-8e0a-4acc-a228-51fbebb485d6	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-11	f	2025-12-03 01:42:08.713	2025-12-03 01:42:08.713
fbe83390-a177-444a-8e13-4479ca6a654d	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-13	f	2025-12-03 01:42:08.802	2025-12-03 01:42:08.802
67e1d0ca-a423-4312-a698-e1c322cc8396	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-17	f	2025-12-03 01:42:08.829	2025-12-03 01:42:08.829
f6433541-f61c-4294-99b5-e73569d1f32d	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-18	f	2025-12-03 01:42:08.855	2025-12-03 01:42:08.855
db6b68b9-c96c-4b64-b8d8-b6b7ec943234	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-19	f	2025-12-03 01:42:08.869	2025-12-03 01:42:08.869
3563c065-68ee-4e4f-b3e6-5913f1f759dc	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-19	f	2025-12-03 01:42:08.882	2025-12-03 01:42:08.882
008e36a0-d2ad-44a8-8e52-c67dfb99dc63	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-27	f	2025-12-03 01:42:08.939	2025-12-03 01:42:08.939
46b9286a-dcfb-4c58-bee7-b6ad972a8ed7	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-10	t	2025-12-03 01:42:08.689	2025-12-03 03:57:49.771
7921d8dd-6a04-4320-8249-666dc9826b3d	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-12	t	2025-12-03 01:42:08.735	2025-12-03 03:57:49.771
eb650b23-3d05-4b35-8903-4ecd43725bb6	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-18	t	2025-12-03 01:42:08.836	2025-12-03 03:57:49.771
5a3d8b7f-77f0-4b9a-8187-59651429a2e0	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-24	t	2025-12-03 01:42:08.907	2025-12-03 03:57:49.771
1fd27655-3bd2-405c-8427-31688c29cf23	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-09	f	2025-12-03 01:42:08.668	2025-12-03 01:42:08.668
c24eaf7b-fd2b-4b35-86e7-a96ee35244dc	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-18	f	2025-12-03 01:42:08.85	2025-12-03 01:42:08.85
8d79db08-0dee-435a-9dfc-d4d9c0d0d05b	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-20	f	2025-12-03 01:42:08.891	2025-12-03 01:42:08.891
f5a6d424-b879-450f-bb4f-73cba3d56a3f	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-23	f	2025-12-03 01:42:08.917	2025-12-03 01:42:08.917
191ad1ce-5197-4f05-8fc4-4d1820322221	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-26	f	2025-12-03 01:42:08.926	2025-12-03 01:42:08.926
4e459e75-b5a2-484b-9075-3eb4472c5812	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-25	f	2025-12-03 01:42:08.929	2025-12-03 01:42:08.929
5190c603-e6ba-43db-a599-ddbc48bc1e43	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-26	f	2025-12-03 01:42:08.94	2025-12-03 01:42:08.94
75e65765-a15c-47b1-8773-5889c8a7d5c1	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-27	f	2025-12-03 01:42:08.959	2025-12-03 01:42:08.959
413c7194-5b37-4345-9b3e-3983c8c34e74	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 21.395.850 VNĐ	f	2025-12-03 01:42:08.988	2025-12-03 01:42:08.988
a77cc0f7-5db4-4040-b23c-37ce98ad0aae	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-11	t	2025-12-03 01:42:08.707	2025-12-03 03:57:49.771
68e57793-2f8c-4d2f-9b85-596292bef30a	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-17	t	2025-12-03 01:42:08.819	2025-12-03 03:57:49.771
d06ea626-22c7-40dd-b261-3d7a6f5f51e9	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-19	t	2025-12-03 01:42:08.853	2025-12-03 03:57:49.771
0e83f6d5-1037-42f6-a846-2548b4704d09	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-26	t	2025-12-03 01:42:08.939	2025-12-03 03:57:49.771
62fd6c7c-172c-40a5-915b-b57f2c5894b6	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-27	t	2025-12-03 01:42:08.956	2025-12-03 03:57:49.771
25a3f76c-1ef3-4de8-a12d-7bf005887352	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-10	f	2025-12-03 01:42:08.689	2025-12-03 01:42:08.689
04d27cde-a76e-426f-b068-d094ab3fb856	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-09	f	2025-12-03 01:42:08.691	2025-12-03 01:42:08.691
320cd35e-26b1-4b17-bc9c-69585c78b0de	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-11	f	2025-12-03 01:42:08.735	2025-12-03 01:42:08.735
9976f063-2ff0-4f46-a5b3-b1fb4753f083	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-12	f	2025-12-03 01:42:08.744	2025-12-03 01:42:08.744
45765c01-8ad6-485f-a879-e0e7caaaeee0	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-12	f	2025-12-03 01:42:08.779	2025-12-03 01:42:08.779
482c2279-7767-42de-9c67-e70413fa03eb	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-13	f	2025-12-03 01:42:08.787	2025-12-03 01:42:08.787
c61729c4-d698-4dce-b068-b72943eae693	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-16	f	2025-12-03 01:42:08.81	2025-12-03 01:42:08.81
225814c7-f133-4c67-bb87-b212de598101	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-16	f	2025-12-03 01:42:08.819	2025-12-03 01:42:08.819
c50b3d73-cd03-4dd4-b306-8e5ee6cdd948	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-17	f	2025-12-03 01:42:08.836	2025-12-03 01:42:08.836
c84ee9a6-f1fc-433f-9c76-807ddc683f82	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-20	f	2025-12-03 01:42:08.899	2025-12-03 01:42:08.899
5ccb5cfc-3757-4dfe-abed-1abd5567bff3	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-23	f	2025-12-03 01:42:08.908	2025-12-03 01:42:08.908
5d04416d-8d9f-4714-9aaa-95e434baddb6	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 27.007.500 VNĐ	f	2025-12-03 01:42:08.982	2025-12-03 01:42:08.982
5cc50fcc-5038-402c-8c38-ea68b999e316	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 27.007.500 VNĐ	f	2025-12-03 01:55:11.068	2025-12-03 01:55:11.068
fb71c848-397d-4ea5-8ae4-47819d683ee7	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 21.395.850 VNĐ	f	2025-12-03 01:55:11.068	2025-12-03 01:55:11.068
c429be93-c59d-414d-adac-fe16ecd0d667	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 443.000 VNĐ. Lý do: Đi muộn 443 phút ngày 2025-11-24	f	2025-12-03 01:57:45.339	2025-12-03 01:57:45.339
d3084521-03c1-44fc-94db-ea00bda6454b	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 447.000 VNĐ. Lý do: Đi muộn 447 phút ngày 2025-11-24	f	2025-12-03 01:57:45.339	2025-12-03 01:57:45.339
47a41a1d-06b9-4393-bb2e-30a0649b7281	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 126.000 VNĐ. Lý do: Về sớm 126 phút ngày 2025-11-24	f	2025-12-03 01:57:45.351	2025-12-03 01:57:45.351
ee3800a6-8460-47ea-b26f-b3ac3c4d290b	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 122.000 VNĐ. Lý do: Về sớm 122 phút ngày 2025-11-24	f	2025-12-03 01:57:45.351	2025-12-03 01:57:45.351
4cb3ddd3-1e51-4fbd-af79-eddef0853121	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 404.000 VNĐ. Lý do: Đi muộn 404 phút ngày 2025-11-25	f	2025-12-03 01:57:45.361	2025-12-03 01:57:45.361
841976bc-dcd4-47e9-83e0-cb0a6a263c38	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 21.395.850 VNĐ	f	2025-12-03 01:57:45.383	2025-12-03 01:57:45.383
c7931230-a471-43b1-9980-272eca3f9fad	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 27.007.500 VNĐ	f	2025-12-03 01:57:45.387	2025-12-03 01:57:45.387
d1180e4c-635b-43a9-84c8-b611f4c4778a	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 670.862 VNĐ	f	2025-12-03 02:00:51.201	2025-12-03 02:00:51.201
95393daa-c172-4b9a-87f1-7efc3331b60e	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: -245.879 VNĐ	f	2025-12-03 02:00:51.222	2025-12-03 02:00:51.222
dd5ba94c-482e-406c-ae92-36f12de02232	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-02	t	2025-12-03 01:42:08.587	2025-12-03 03:57:49.771
bd423cea-29ce-4f05-9611-13f6c0c99031	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-03	t	2025-12-03 01:42:08.604	2025-12-03 03:57:49.771
99631ba2-6bec-4468-a4c2-45eaf6af8862	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-04	t	2025-12-03 01:42:08.62	2025-12-03 03:57:49.771
7bfb2f6b-cfda-45d6-996d-eaad7e4375c9	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-05	t	2025-12-03 01:42:08.636	2025-12-03 03:57:49.771
47aa3df1-fa34-4ead-ad58-ed6ea9527836	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-06	t	2025-12-03 01:42:08.653	2025-12-03 03:57:49.771
57c2ffe5-9d6d-47a8-b879-896cd891cedf	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-09	t	2025-12-03 01:42:08.669	2025-12-03 03:57:49.771
9d0cf12e-b834-4a46-8a4e-ab51209c8e98	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-13	t	2025-12-03 01:42:08.771	2025-12-03 03:57:49.771
aad26f8d-39bb-4a9d-aa4f-a9be325b47a2	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-16	t	2025-12-03 01:42:08.803	2025-12-03 03:57:49.771
bf765b1d-fd22-4d75-9873-975e4034c431	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-20	t	2025-12-03 01:42:08.871	2025-12-03 03:57:49.771
8888d3be-1f02-4f49-8c27-c359781930c0	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-23	t	2025-12-03 01:42:08.893	2025-12-03 03:57:49.771
04638dc5-a25f-49c5-9d9f-2f10968e1809	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-25	t	2025-12-03 01:42:08.925	2025-12-03 03:57:49.771
8ace5717-cc0d-4d7a-b1eb-e379f16b7d33	admin-employee-id-001	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 0 VNĐ	t	2025-12-03 01:42:08.988	2025-12-03 03:57:49.771
64bb0b13-6c20-49fc-ba75-8210bbd33ccd	admin-employee-id-001	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 0 VNĐ	t	2025-12-03 01:55:11.068	2025-12-03 03:57:49.771
1aff5627-0a56-4ced-a473-39993d2f2ff3	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 581.000 VNĐ. Lý do: Đi muộn 581 phút ngày 2025-11-28	t	2025-12-03 01:57:45.339	2025-12-03 03:57:49.771
8fc89535-aaff-4ba1-979a-89e58a9fb9e2	admin-employee-id-001	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 0 VNĐ	t	2025-12-03 01:57:45.38	2025-12-03 03:57:49.771
8592dab5-f333-4e3d-ad46-dedf841a2400	admin-employee-id-001	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: -581.000 VNĐ	t	2025-12-03 02:00:51.198	2025-12-03 03:57:49.771
f8552fbf-104b-42e4-9359-fc15852951db	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Tài khoản của bạn đã được tạo	Tài khoản của bạn đã được tạo. Vui lòng kích hoạt tài khoản để sử dụng.	f	2025-12-03 03:59:14.658	2025-12-03 03:59:14.658
f60ededf-81ee-4417-9a58-d3ac0e96d8ae	admin-employee-id-001	SHIFT	Có lịch làm việc cần duyệt	Nhân viên Tuan Anh Thieu đã đăng ký lịch làm việc ngày 03/12/2025 - Ca chiều	f	2025-12-03 04:00:10.89	2025-12-03 04:00:10.89
5bb513ac-4bb9-4dc1-aca3-d0a38e42c3be	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SHIFT	Lịch làm việc đã được duyệt	Lịch làm việc ngày 03/12/2025 - Ca chiều của bạn đã được duyệt	f	2025-12-03 04:00:39.522	2025-12-03 04:00:39.522
2ef2ade8-19df-4ddf-86cf-e9f62b1fab9b	49f6605c-e52a-4e5f-9462-ad1d23b7a599	ATTENDANCE	Bạn đã vào ca sớm	Bạn đã vào ca sớm lúc 11:00:52 - 03/12/2025	f	2025-12-03 04:00:52.212	2025-12-03 04:00:52.212
7155d60d-2ed3-423e-8982-c6ab7e06f50b	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-30	f	2025-12-03 07:01:12.489	2025-12-03 07:01:12.489
2b26459c-b9da-46d1-8637-6755c87ca83c	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-30	f	2025-12-03 07:01:12.49	2025-12-03 07:01:12.49
ab308d40-dd16-4242-9f8d-8de33479b116	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-30	f	2025-12-03 07:01:12.49	2025-12-03 07:01:12.49
7aaa2eba-77e9-44e6-baf1-852fa3069eba	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-30	f	2025-12-03 07:01:12.489	2025-12-03 07:01:12.489
48fab6d4-bda5-4f02-80c2-35a513340de2	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:01:12.5	2025-12-03 07:01:12.5
0aebb370-a790-4159-9968-bd5157f3c31d	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:01:12.501	2025-12-03 07:01:12.501
484f3ae3-3a8f-4e5c-89ed-fa38673134da	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:01:12.504	2025-12-03 07:01:12.504
19f61409-0bef-4e90-a4ce-cb2f36be934c	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:01:12.505	2025-12-03 07:01:12.505
fa6acc15-986b-4753-a666-4d8d86675f75	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:01:12.511	2025-12-03 07:01:12.511
f9f750bd-923a-4be7-a40f-7933750b149b	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-02	f	2025-12-03 07:01:12.513	2025-12-03 07:01:12.513
0acd664d-230d-4163-8a87-a8e87ab5a7fd	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:01:12.514	2025-12-03 07:01:12.514
472c3574-6ca2-4bc6-b90e-955b92ed63b2	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-02	f	2025-12-03 07:01:12.514	2025-12-03 07:01:12.514
5bcb0a60-9ce3-49ff-92a7-63e421001323	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:01:12.526	2025-12-03 07:01:12.526
ddf934df-2524-46fa-83d6-9886aa709163	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:01:12.527	2025-12-03 07:01:12.527
76d2fe70-8c11-42d5-bd3b-48e62e393934	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:01:12.528	2025-12-03 07:01:12.528
b2d52782-00cc-4a99-aa32-16c2d9c7f69f	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:01:12.528	2025-12-03 07:01:12.528
d6509164-3c9d-4924-84b8-cf5a40c112ea	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:01:12.538	2025-12-03 07:01:12.538
3638c0fa-8507-4365-9ae4-9688aa557f4c	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:01:12.539	2025-12-03 07:01:12.539
920002ab-3504-4993-9a77-4ec26da72543	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:01:12.571	2025-12-03 07:01:12.571
7dd87d19-685b-478e-bf60-8001d938ec9e	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:01:12.58	2025-12-03 07:01:12.58
63ec1897-ebae-4062-9d52-3f8a613f5540	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:01:12.593	2025-12-03 07:01:12.593
a0eaa337-4f1b-4f0c-a291-f514996cccf7	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:01:12.598	2025-12-03 07:01:12.598
00f0667b-9e70-4abb-9938-2cc826c47b26	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:01:12.606	2025-12-03 07:01:12.606
f211bea7-065f-4f31-a579-5e34dca5414f	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:01:12.681	2025-12-03 07:01:12.681
37ea7764-883e-47b7-a26d-097d4606353b	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:01:12.687	2025-12-03 07:01:12.687
7857ae3b-e2ec-4176-bc57-f065087d8f09	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:01:12.697	2025-12-03 07:01:12.697
ce849e31-bcde-4d5e-a854-eeb58d2b8913	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:01:12.713	2025-12-03 07:01:12.713
2b35a487-6443-447b-8506-4abe7db9a663	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:01:12.715	2025-12-03 07:01:12.715
4d029cdb-37cc-4671-bac4-e112bf1e7a68	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:01:12.721	2025-12-03 07:01:12.721
73fbcb7e-1d5a-4e53-9b48-3964fd4127b3	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:01:12.738	2025-12-03 07:01:12.738
0c41e4dd-b1d1-4d60-8679-e9ae93362b78	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:01:12.755	2025-12-03 07:01:12.755
f76c0ed0-7793-4bd9-b1df-73e5192658a0	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:01:12.791	2025-12-03 07:01:12.791
7c43bfde-1c59-4242-b0c7-13fa417b7385	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:01:12.797	2025-12-03 07:01:12.797
19f2053a-e0d8-4da1-a113-1126f5f83959	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -30.329.140 VNĐ	f	2025-12-03 07:01:12.834	2025-12-03 07:01:12.834
e6bd07db-4428-462a-abff-6367b1eb6213	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:01:12.54	2025-12-03 07:01:12.54
accff0bc-a217-4580-a94c-5d27f5c1f813	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:01:12.558	2025-12-03 07:01:12.558
2d462220-86ea-4ec8-9ae8-5bfd9507b21a	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:01:12.57	2025-12-03 07:01:12.57
27d57f8e-5a0e-47b1-a39e-e42e9388dd7b	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:01:12.58	2025-12-03 07:01:12.58
8d5f4357-e7da-4073-a61f-b5f32a4efc0a	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:01:12.593	2025-12-03 07:01:12.593
d383bc75-4706-4b26-8b54-fd031e9c5d1e	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:01:12.606	2025-12-03 07:01:12.606
9bcec945-accf-4469-a81e-51cd034b253b	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:01:12.626	2025-12-03 07:01:12.626
a3a47cf5-383f-4cca-833d-9d915d1270fb	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:01:12.67	2025-12-03 07:01:12.67
a5116e5e-9131-4a01-bd50-b77d6df4d240	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:01:12.697	2025-12-03 07:01:12.697
62b756d5-af44-463a-b703-b6c4cf1c9b35	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:01:12.722	2025-12-03 07:01:12.722
081b9b09-5ca0-4346-9c1e-6474c09d8516	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:01:12.724	2025-12-03 07:01:12.724
f15b90d8-29dc-45fb-a5d2-9209ec491067	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:01:12.728	2025-12-03 07:01:12.728
ac255234-407e-48a2-957d-bd04906786fb	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:01:12.73	2025-12-03 07:01:12.73
28879410-d4fa-4303-a4ca-2dee4900ff39	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:01:12.765	2025-12-03 07:01:12.765
8e2a889f-adc5-4458-963a-7b27df52b59b	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:01:12.776	2025-12-03 07:01:12.776
bf9e61ec-c700-4864-adf6-66ed05a2d559	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:01:12.797	2025-12-03 07:01:12.797
1aeb9b15-2b78-4d8e-94b1-6d7f50d85c43	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:01:12.808	2025-12-03 07:01:12.808
e3fc7ffc-0e0c-4605-94bc-b3209f5a72d2	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:01:12.818	2025-12-03 07:01:12.818
703e4e86-955e-4691-a355-758070ec09d7	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -25.754.972 VNĐ	f	2025-12-03 07:01:12.833	2025-12-03 07:01:12.833
f40bf652-3216-4e50-8788-cd126941e288	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:01:12.571	2025-12-03 07:01:12.571
3e59db40-a2f1-4e35-b213-c079025812b2	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:01:12.571	2025-12-03 07:01:12.571
d93c1cd3-5e2c-4cc3-9858-0b13e84d2953	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:01:12.58	2025-12-03 07:01:12.58
b3e67cd3-ef59-4219-bf94-0d97bb95ee99	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:01:12.581	2025-12-03 07:01:12.581
9d6b51e7-2dac-4bd8-bd80-cc93c42007ee	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:01:12.592	2025-12-03 07:01:12.592
ac1b0bd0-6a6f-4f06-8eaf-811afdadafa6	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:01:12.606	2025-12-03 07:01:12.606
cf359018-aa33-4006-9751-8b08c60a35af	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:01:12.608	2025-12-03 07:01:12.608
2a10348b-77b9-4d77-8a48-516008689171	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:01:12.627	2025-12-03 07:01:12.627
3f438f89-2d36-4f26-9550-64b2e4aa826d	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:01:12.627	2025-12-03 07:01:12.627
b26ade50-fe33-4278-bd5f-efd874d49974	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:01:12.632	2025-12-03 07:01:12.632
8f0f1a3e-1c49-4c7b-b52c-655c108404ad	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:01:12.669	2025-12-03 07:01:12.669
591c779f-bbd7-4658-adc2-1bc8f7568131	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:01:12.671	2025-12-03 07:01:12.671
4d0fbf0a-d5ef-4882-a30d-c857511f50c1	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:01:12.674	2025-12-03 07:01:12.674
ae2212a0-c46f-41ce-8bf7-cc0af69ecef0	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:01:12.681	2025-12-03 07:01:12.681
449a8ddd-e8c7-4fd9-8a4f-f484c17f53d7	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:01:12.682	2025-12-03 07:01:12.682
a6d8f66f-24f4-4b42-ba51-2df30f7f3bf9	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:01:12.697	2025-12-03 07:01:12.697
e4703e9c-ddf3-4dbd-840c-89e80ea16d06	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:01:12.708	2025-12-03 07:01:12.708
4b263a4b-bcb6-4059-92b7-b499a2b1d5aa	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:01:12.713	2025-12-03 07:01:12.713
8627f476-03d6-4785-bae0-3bd19b800aa6	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:01:12.713	2025-12-03 07:01:12.713
8d6568dc-1b5b-488f-a668-32f22555b9cc	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:01:12.721	2025-12-03 07:01:12.721
2936ee6c-afd6-4195-9c49-88e7e12acf02	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:01:12.729	2025-12-03 07:01:12.729
3670fef0-5ef0-4fe7-8b7c-68d637847357	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:01:12.729	2025-12-03 07:01:12.729
9a2ec709-dfa3-4cc6-9658-b26b76f8cc9a	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:01:12.751	2025-12-03 07:01:12.751
f9520519-d755-40b6-aa77-4b9aed3ac8a0	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:01:12.752	2025-12-03 07:01:12.752
781ec4d4-cc8b-4372-9fad-c7759c509ea0	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:01:12.752	2025-12-03 07:01:12.752
48dcde81-9fdf-45f5-a37b-fd6d45474a4e	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:01:12.761	2025-12-03 07:01:12.761
ba5c58b4-3d98-4dac-8881-ae881179ada5	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:01:12.762	2025-12-03 07:01:12.762
3641f2eb-a211-4947-a9dc-0787ce89ab24	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:01:12.763	2025-12-03 07:01:12.763
350c21a1-bb00-4de2-bff4-4f997c9085a8	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:01:12.773	2025-12-03 07:01:12.773
c3c9f4b2-3011-4289-a86a-ef38ffdfa257	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:01:12.777	2025-12-03 07:01:12.777
75c8d62c-deea-420c-9996-ec5de1368f38	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:01:12.78	2025-12-03 07:01:12.78
c7aaa179-9000-4cf0-9664-26ff6185443f	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:01:12.787	2025-12-03 07:01:12.787
4eda3e9f-3ac1-46e6-bb9c-e2b7a486d9a8	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:01:12.789	2025-12-03 07:01:12.789
299b67a3-b6d4-4a8c-99b6-eeb2f54cbd51	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:01:12.79	2025-12-03 07:01:12.79
f6146f6c-9248-4591-b049-e5ff2e8d2afa	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:01:12.795	2025-12-03 07:01:12.795
913b8cef-365a-4321-8436-211e42945f32	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:01:12.796	2025-12-03 07:01:12.796
90c21b0f-b26f-44f3-97d3-650a16cbffd8	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:01:12.808	2025-12-03 07:01:12.808
eeb3937a-94ce-4f04-8646-2d700de03762	admin-employee-id-001	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -581.000 VNĐ	f	2025-12-03 07:01:12.834	2025-12-03 07:01:12.834
034608f8-04c9-4e01-a7ce-de8f298d511b	49f6605c-e52a-4e5f-9462-ad1d23b7a599	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 204.545 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:01:12.805	2025-12-03 07:01:12.805
91b38a51-72b5-4fd5-be01-309124bde4f3	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:01:12.808	2025-12-03 07:01:12.808
658a2b9d-53f5-4d28-ae13-e5c450acb836	49f6605c-e52a-4e5f-9462-ad1d23b7a599	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -4.499.990 VNĐ	f	2025-12-03 07:01:12.835	2025-12-03 07:01:12.835
4023dc54-d1aa-4ed3-8d91-1695f4a4fb4e	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -30.329.140 VNĐ	f	2025-12-03 07:10:58.317	2025-12-03 07:10:58.317
185310b5-5559-414a-a2a0-c532cd9f0078	49f6605c-e52a-4e5f-9462-ad1d23b7a599	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -4.499.990 VNĐ	f	2025-12-03 07:10:58.317	2025-12-03 07:10:58.317
84f0652e-d2eb-4459-b591-e7f591c74f32	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -25.754.972 VNĐ	f	2025-12-03 07:10:58.321	2025-12-03 07:10:58.321
aa142a43-01dc-4bc5-8081-0ecf3a0949fa	admin-employee-id-001	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -581.000 VNĐ	f	2025-12-03 07:10:58.321	2025-12-03 07:10:58.321
dd55bf53-ac1c-4e8f-a2d2-28709d10cd44	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -30.329.140 VNĐ	f	2025-12-03 07:23:50.325	2025-12-03 07:23:50.325
704729d4-2c8f-46b7-8e90-8f0b150654e8	admin-employee-id-001	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -581.000 VNĐ	f	2025-12-03 07:23:50.327	2025-12-03 07:23:50.327
e0d7b9ba-0262-4a39-9a71-37d520f7db4c	49f6605c-e52a-4e5f-9462-ad1d23b7a599	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -4.499.990 VNĐ	f	2025-12-03 07:23:50.327	2025-12-03 07:23:50.327
583586a3-c8a5-455d-9a9b-86280fd713fd	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -25.754.972 VNĐ	f	2025-12-03 07:23:50.359	2025-12-03 07:23:50.359
04d77841-4187-45ed-8276-d1597948e1bf	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:34:49.99	2025-12-03 07:34:49.99
802a2990-afbe-4b6d-89b5-a2c9b8f99d30	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:34:49.992	2025-12-03 07:34:49.992
eb3eff36-397f-4a9c-ae08-9a8abf3a6af4	49f6605c-e52a-4e5f-9462-ad1d23b7a599	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: 295.455 VNĐ	f	2025-12-03 07:34:49.995	2025-12-03 07:34:49.995
e11f9c4c-acef-460d-a9d0-492721be2387	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-02	f	2025-12-03 07:34:50.007	2025-12-03 07:34:50.007
7d007a6a-a784-406e-a6a7-4dc76f07caff	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:34:50.009	2025-12-03 07:34:50.009
44bcf1f0-e276-4812-9789-9dad0c84b750	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:34:50.011	2025-12-03 07:34:50.011
b7bf4f1c-d061-4ee6-ae8c-4215f3ebca80	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:34:50.018	2025-12-03 07:34:50.018
c5d58024-5764-427d-96d5-64e83e3cbc20	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:34:50.018	2025-12-03 07:34:50.018
cab3263f-48ec-4d85-9ea4-731ab45f9bb5	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-02	f	2025-12-03 07:34:50.02	2025-12-03 07:34:50.02
5ed1f7c0-75b7-45fc-86ad-1614f3b935b4	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:34:50.023	2025-12-03 07:34:50.023
64ce9448-3160-4581-aeca-3be95cb9642d	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:34:50.023	2025-12-03 07:34:50.023
96e4900c-8d55-4701-bc96-e740ea8c10d8	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:34:50.031	2025-12-03 07:34:50.031
4a8b0a54-0265-4b47-b736-5638a0645c70	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:34:50.033	2025-12-03 07:34:50.033
ca1a8d66-6e77-46c9-9da0-ac3a346c4dfd	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:34:50.033	2025-12-03 07:34:50.033
7c313be9-6527-489e-b0d0-c96247f88b91	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:34:50.038	2025-12-03 07:34:50.038
67ea4b74-00b3-41ca-951a-a3d985cba30c	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:34:50.04	2025-12-03 07:34:50.04
94de4129-e7fd-477a-823a-4295a5f484f4	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:34:50.04	2025-12-03 07:34:50.04
cdcb2414-9511-4156-89b9-79516c402f4a	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:34:50.049	2025-12-03 07:34:50.049
2f8c3811-a695-47c6-97f1-9fe7f9332285	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:34:50.05	2025-12-03 07:34:50.05
04d65618-ffc1-4ebe-aea9-325a5cd4b9b5	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:34:50.051	2025-12-03 07:34:50.051
d763aae9-fd3e-4bb8-a00e-5e17ce744281	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:34:50.055	2025-12-03 07:34:50.055
fd6023d0-d6ec-4e7d-ab30-5c9c8d3d2fd0	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:34:50.056	2025-12-03 07:34:50.056
9980c864-7e4b-4e18-9004-6c9e248560f0	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:34:50.057	2025-12-03 07:34:50.057
813fa316-aa68-4a13-9ad2-29d141a9ed00	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:34:50.067	2025-12-03 07:34:50.067
d06a3080-527f-4172-8714-c3cb641b827b	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:34:50.064	2025-12-03 07:34:50.064
25040bc3-0ede-4bbf-a707-66e1a05c4cf6	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:34:50.067	2025-12-03 07:34:50.067
933f9c78-1230-4491-9e28-d36cb99d11b9	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:34:50.083	2025-12-03 07:34:50.083
2d550a19-87e5-4272-8e15-a49322c23357	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:34:50.109	2025-12-03 07:34:50.109
2b7e7b93-049d-445f-84c6-f372b46aba78	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:34:50.118	2025-12-03 07:34:50.118
53e2d92e-abb8-458d-b70c-486de2d6ac10	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:34:50.132	2025-12-03 07:34:50.132
b40110bc-6272-4f54-9c72-3ca063e9ab1e	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:34:50.138	2025-12-03 07:34:50.138
8ac3af38-5a5e-4981-b699-ee2659e9d2f8	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:34:50.141	2025-12-03 07:34:50.141
4b77c5c7-6c2c-41fb-ab6e-ed7bc31ac57f	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:34:50.167	2025-12-03 07:34:50.167
259d44d6-d2ea-4222-b01b-6154e560cbf7	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:34:50.179	2025-12-03 07:34:50.179
93941ee9-0571-497f-8dc3-87736bde22c4	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:34:50.182	2025-12-03 07:34:50.182
12cc4836-d1cc-422f-89e2-bcd930d4c2e6	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:34:50.194	2025-12-03 07:34:50.194
38f9ffde-df47-4bf1-af97-fd6b55a6060d	admin-employee-id-001	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -581.000 VNĐ	f	2025-12-03 07:34:50.205	2025-12-03 07:34:50.205
27e00332-bb2b-4c02-afba-d318a3e0137d	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:34:50.073	2025-12-03 07:34:50.073
c1337097-5480-431e-ab8f-3a60eeb71684	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:34:50.113	2025-12-03 07:34:50.113
0a245a0f-7cc5-40cf-8aea-236096dbb5d6	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:34:50.116	2025-12-03 07:34:50.116
068fd7e2-5445-4cfd-beb3-0997cd6be5c9	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:34:50.122	2025-12-03 07:34:50.122
06613511-d49f-4d0e-bb3b-4c9d5910f2b2	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:34:50.127	2025-12-03 07:34:50.127
034b70cd-d580-40d6-a5d7-735ab57c90a1	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:34:50.131	2025-12-03 07:34:50.131
037319fe-efd6-4667-9b37-7ec5285a1f55	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:34:50.135	2025-12-03 07:34:50.135
a898214a-0a60-4d3c-b7ad-3390cf8d2deb	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:34:50.145	2025-12-03 07:34:50.145
f3413f4b-100d-467f-9a08-8c529c44d38a	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:34:50.157	2025-12-03 07:34:50.157
17cc6ee8-d5ff-4ed9-8eea-2f422f280b9f	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:34:50.159	2025-12-03 07:34:50.159
0975597d-d928-433b-ae13-c17a80fcbb8d	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:34:50.164	2025-12-03 07:34:50.164
82a4d36b-58e9-4f37-8b2d-5510fb8d5e52	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:34:50.174	2025-12-03 07:34:50.174
be77eb49-317e-47e6-a58a-34f50e7f3016	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:34:50.183	2025-12-03 07:34:50.183
0293f032-0466-47e4-86dc-93443e4825d4	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:34:50.186	2025-12-03 07:34:50.186
4fa1d668-2e34-4358-85e5-fb6345cbfc52	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:34:50.189	2025-12-03 07:34:50.189
dc25ef2a-41d9-4c55-ac6e-6dd2f7d272a1	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:34:50.074	2025-12-03 07:34:50.074
2bf1abd0-df96-4ff6-937e-0b5b73f47aa6	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:34:50.076	2025-12-03 07:34:50.076
c73dfa40-e5e0-497b-a5f0-80dd7e751a33	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:34:50.083	2025-12-03 07:34:50.083
0f66c28d-6f0c-4ade-bfdf-95e21c663f45	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:34:50.084	2025-12-03 07:34:50.084
65d67a97-e759-4601-8955-dfae2b75f4eb	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:34:50.088	2025-12-03 07:34:50.088
0a67c7c3-e027-4a7a-a7a4-cbbe30c42dd6	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:34:50.147	2025-12-03 07:34:50.147
63828199-5d6a-410b-9ab7-31a8dcd7bdfd	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:34:50.149	2025-12-03 07:34:50.149
8a577ac3-8e69-499e-ba33-9a21b70aed25	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:34:50.151	2025-12-03 07:34:50.151
ea30537a-d197-42db-82f6-76d0a6774762	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:34:50.154	2025-12-03 07:34:50.154
cf789c98-b0ca-4e58-9f1d-1ac848a9eef9	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:34:50.167	2025-12-03 07:34:50.167
57de82ab-195b-4e0e-abba-373353e9daaa	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:34:50.17	2025-12-03 07:34:50.17
c6564941-2ebd-468b-a562-40b92880f355	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:34:50.174	2025-12-03 07:34:50.174
f0a366b6-c5ba-4a0d-a41c-438ce6744f68	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:34:50.19	2025-12-03 07:34:50.19
9d39bd14-7560-43da-8a79-56714f169c04	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:34:50.203	2025-12-03 07:34:50.203
4c86db6a-5fe1-4db8-a7d3-eb81592804ef	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -30.329.140 VNĐ	f	2025-12-03 07:34:50.206	2025-12-03 07:34:50.206
cac8ea53-2332-431d-bab4-5bf6fc6d855b	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:34:50.211	2025-12-03 07:34:50.211
8d3ff329-b6d7-4054-853c-7b18cef88262	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -25.754.972 VNĐ	f	2025-12-03 07:34:50.221	2025-12-03 07:34:50.221
92f6e118-fa37-4de8-93a7-2fdf269be089	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:44:32.967	2025-12-03 07:44:32.967
d4b51a80-f391-4f82-abc5-7705dfdc0ecd	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:44:32.968	2025-12-03 07:44:32.968
77e632f1-a289-4f0e-a80a-c89de9cba3f3	49f6605c-e52a-4e5f-9462-ad1d23b7a599	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: 500.000 VNĐ	f	2025-12-03 07:44:32.969	2025-12-03 07:44:32.969
218f13c0-37a4-479f-bff2-6196a5811cca	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-01	f	2025-12-03 07:44:32.972	2025-12-03 07:44:32.972
9558e553-ed9d-42d0-b873-31375c97568f	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:44:32.982	2025-12-03 07:44:32.982
e33c1820-b5f3-4af1-9ada-85cec3a04dc4	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-02	f	2025-12-03 07:44:32.982	2025-12-03 07:44:32.982
1bff1d2a-799b-4c5f-ad9b-afff22262451	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-02	f	2025-12-03 07:44:32.984	2025-12-03 07:44:32.984
7eaa6098-3416-4d86-acd1-c727cb210aba	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:44:32.995	2025-12-03 07:44:32.995
8a6125bf-f15a-490c-9bf5-35125279d9a1	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:44:32.996	2025-12-03 07:44:32.996
fe4deb19-d3e0-4e29-9c52-4edb49ca8a70	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-03	f	2025-12-03 07:44:32.996	2025-12-03 07:44:32.996
78fe7e08-b458-44c1-a4ff-d4b41f15b367	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:44:33.007	2025-12-03 07:44:33.007
8a521bd6-6b80-4f35-a221-88a9404c6f82	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-04	f	2025-12-03 07:44:33.007	2025-12-03 07:44:33.007
fbf86909-d287-45b5-99ea-01d5bd3739a2	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:44:33.008	2025-12-03 07:44:33.008
bd90c0d8-1f74-4058-a2c1-6dfc0fb4ed29	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:44:33.018	2025-12-03 07:44:33.018
a505fa63-90b6-450f-b60b-eb0f9e4af097	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:44:33.019	2025-12-03 07:44:33.019
33c4479d-1913-4bb0-b44a-ea3057233939	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-07	f	2025-12-03 07:44:33.02	2025-12-03 07:44:33.02
dc9e9ccf-9e5f-41be-983b-4933d83b582c	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:44:33.027	2025-12-03 07:44:33.027
6be86519-c6c1-4771-929e-f26d49a0d7c4	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:44:33.028	2025-12-03 07:44:33.028
816da385-b3c0-461f-9a35-51584ca8716a	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-08	f	2025-12-03 07:44:33.029	2025-12-03 07:44:33.029
65e8325c-03d2-43c2-9752-a26f3f2a34e7	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:44:33.034	2025-12-03 07:44:33.034
7606e8db-5ff6-4734-8807-f6bb955dc564	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:44:33.043	2025-12-03 07:44:33.043
57764641-6d23-4d1b-bc8e-85f842637653	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:44:33.055	2025-12-03 07:44:33.055
f282723f-3563-4dcb-a494-b52a228f4be4	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:44:33.058	2025-12-03 07:44:33.058
a512b963-5ee2-4ccd-9da9-7a32b0ea998a	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:44:33.065	2025-12-03 07:44:33.065
4aa30975-3e55-43a6-8599-8745f95ede5f	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:44:33.067	2025-12-03 07:44:33.067
273e54da-9773-47c1-94a0-9e688dba3662	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:44:33.072	2025-12-03 07:44:33.072
db7bb8bc-88c2-4000-9a79-f6eeb53cc29f	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:44:33.083	2025-12-03 07:44:33.083
2a88cad0-6728-48f3-8fd8-bc4f3bd073f2	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:44:33.097	2025-12-03 07:44:33.097
6386e843-ab40-469f-a28e-a88227f9fdcf	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:44:33.118	2025-12-03 07:44:33.118
467de153-e766-4379-a891-462f181348ef	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:44:33.121	2025-12-03 07:44:33.121
8c258235-7696-4783-80bd-16a28994a03d	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:44:33.123	2025-12-03 07:44:33.123
24234777-8494-4b1d-b4cb-1479d04752b6	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:44:33.129	2025-12-03 07:44:33.129
886dbee5-8ece-4b23-bfb8-adfa6d395524	admin-employee-id-001	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: 0 VNĐ	f	2025-12-03 07:44:33.153	2025-12-03 07:44:33.153
7e0e4e71-b95e-41bd-bf32-a6909765e0b3	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -3.004.152 VNĐ	f	2025-12-03 07:44:33.154	2025-12-03 07:44:33.154
bf638733-202d-46e3-a982-9e6b8019d8d2	49f6605c-e52a-4e5f-9462-ad1d23b7a599	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 500.000 VNĐ	f	2025-12-03 07:44:48.814	2025-12-03 07:44:48.814
fae1ac97-0978-4fbf-b02c-fab7c0366c57	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:44:33.034	2025-12-03 07:44:33.034
cf3c689e-c89c-4b80-9e53-40f8083c3ad4	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:44:33.043	2025-12-03 07:44:33.043
efd54cf9-85e7-4319-9d68-955b2a0d8565	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:44:33.05	2025-12-03 07:44:33.05
9a73c93f-a479-407b-b5b3-7e771d3286a5	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:44:33.082	2025-12-03 07:44:33.082
e73ad413-b531-4183-a4dd-c671e0f218d5	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:44:33.09	2025-12-03 07:44:33.09
482c362f-3df5-46d7-ae75-401a625c7078	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:44:33.092	2025-12-03 07:44:33.092
13f6fd5c-37a7-4cb4-a95c-8fd20a90dc10	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-21	f	2025-12-03 07:44:33.096	2025-12-03 07:44:33.096
2520a9c9-ed2a-40e5-a588-301d53185926	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:44:33.103	2025-12-03 07:44:33.103
3dba468c-bc31-421e-bdc0-99e4e97222bf	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:44:33.103	2025-12-03 07:44:33.103
a32c7629-08f9-4f48-958b-bf98d6809b84	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:44:33.112	2025-12-03 07:44:33.112
2d035f7c-de70-487f-a1c0-607b1a44a071	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:44:33.134	2025-12-03 07:44:33.134
37775905-1433-4589-82d6-19f843b618ee	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:44:33.143	2025-12-03 07:44:33.143
98d9eafa-7b6e-4d93-820d-1af6268237d0	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-03	f	2025-12-03 07:44:48.812	2025-12-03 07:44:48.812
6b31d47b-6fab-45ca-a2e2-ca2cd19c2757	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-05	f	2025-12-03 07:44:48.825	2025-12-03 07:44:48.825
2cc4bade-e3c7-41f5-8921-63b96baac736	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-05	f	2025-12-03 07:44:48.827	2025-12-03 07:44:48.827
c715d353-12d0-41c6-a487-afe9d093452e	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-06	f	2025-12-03 07:44:48.831	2025-12-03 07:44:48.831
3d634370-0f3d-4132-8402-ef0587cf962d	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-10	f	2025-12-03 07:44:48.849	2025-12-03 07:44:48.849
8687f299-4b7f-47d2-83cd-96b6f0b8056e	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-11	f	2025-12-03 07:44:48.853	2025-12-03 07:44:48.853
fe306703-9f65-49aa-8298-88b4495e7907	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-11	f	2025-12-03 07:44:48.86	2025-12-03 07:44:48.86
3d61e718-680b-4ecc-a049-3c9170c7e232	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-13	f	2025-12-03 07:44:48.868	2025-12-03 07:44:48.868
d9e948b2-b6b8-4cc9-9d66-a438e7180681	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-13	f	2025-12-03 07:44:48.87	2025-12-03 07:44:48.87
9d6a3d3e-5166-4fb6-95c6-9ef9bb1a8102	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-17	f	2025-12-03 07:44:48.882	2025-12-03 07:44:48.882
5d8b850a-a359-4bf5-a211-2c51a76cbb60	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-17	f	2025-12-03 07:44:48.883	2025-12-03 07:44:48.883
2afa31c7-926b-417f-bc7b-eeb7e240a8b7	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-18	f	2025-12-03 07:44:48.885	2025-12-03 07:44:48.885
7cd2483d-93a6-495c-9eb1-2f08fdb8d73a	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-23	f	2025-12-03 07:44:48.902	2025-12-03 07:44:48.902
04df89c9-62f8-4e29-afff-1b1fbdac43d9	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-25	f	2025-12-03 07:44:48.915	2025-12-03 07:44:48.915
d7e5db95-b832-4bc8-8bb6-6ef69535a43a	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-27	f	2025-12-03 07:44:48.919	2025-12-03 07:44:48.919
e1bb15a3-50e2-4572-90e8-25a1d772b6a2	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: 670.862 VNĐ	f	2025-12-03 07:44:48.93	2025-12-03 07:44:48.93
47f79935-0d63-4d5c-ad32-95ecc80152db	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-09	f	2025-12-03 07:44:33.035	2025-12-03 07:44:33.035
57eeb826-2891-40d9-8fce-d216ddc16193	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-10	f	2025-12-03 07:44:33.043	2025-12-03 07:44:33.043
d25b28a8-ac5d-4f07-bbfd-a04444555e3f	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-11	f	2025-12-03 07:44:33.049	2025-12-03 07:44:33.049
2a4f064d-b47f-484c-a6c2-648c5d56aa36	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:44:33.051	2025-12-03 07:44:33.051
540a04d8-1c09-43b9-a0f4-d5bc481066c1	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-14	f	2025-12-03 07:44:33.056	2025-12-03 07:44:33.056
87e71c88-7faa-47e4-87ca-a789beecb219	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-15	f	2025-12-03 07:44:33.065	2025-12-03 07:44:33.065
d4e9cadb-04dd-4803-88dc-77ed053908af	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-16	f	2025-12-03 07:44:33.072	2025-12-03 07:44:33.072
123ada9e-9b2e-4d03-babf-74d64b29be1d	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:44:33.078	2025-12-03 07:44:33.078
e7504185-773a-4a8d-91e3-6458e9f6c5db	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-17	f	2025-12-03 07:44:33.081	2025-12-03 07:44:33.081
639d026a-13e8-4335-8559-e2f87008e3ac	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-18	f	2025-12-03 07:44:33.09	2025-12-03 07:44:33.09
504a2019-2f5b-4efb-84a4-640755c33d9c	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:44:33.098	2025-12-03 07:44:33.098
800218ff-9524-4f67-b41c-1b7cf170c24d	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-22	f	2025-12-03 07:44:33.102	2025-12-03 07:44:33.102
6245f1f2-c3fa-43dd-9569-a9216d8470a3	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:44:33.11	2025-12-03 07:44:33.11
08a881da-b59d-4cd3-b132-461b113e5f41	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-23	f	2025-12-03 07:44:33.112	2025-12-03 07:44:33.112
0b5653e2-3ed1-4af7-9ad8-a737a3a9e76e	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:44:33.116	2025-12-03 07:44:33.116
6b16001b-d6fa-4bd0-8979-b581f5478300	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-24	f	2025-12-03 07:44:33.118	2025-12-03 07:44:33.118
de983a94-dcbd-4407-a5c9-629d13183ec5	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-25	f	2025-12-03 07:44:33.124	2025-12-03 07:44:33.124
250fa49e-bfbf-4e00-89fc-a4a4039d1313	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-28	f	2025-12-03 07:44:33.127	2025-12-03 07:44:33.127
264f7c3e-83d9-4e3e-96cf-fc99e3f4cdc9	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:44:33.13	2025-12-03 07:44:33.13
292e20b0-f79a-46c5-958f-a89898ba08f8	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:44:33.133	2025-12-03 07:44:33.133
13e0cfbe-82d3-41c9-a97f-53dd26527153	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-29	f	2025-12-03 07:44:33.134	2025-12-03 07:44:33.134
dbb49b2a-004c-44eb-bdf1-81cc56afd4fb	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-12-30	f	2025-12-03 07:44:33.143	2025-12-03 07:44:33.143
223edaf7-012b-42ed-be06-76daaa692454	503d0ed0-78ce-49c4-becc-73cc90048568	PAYROLL	Bảng lương tháng 12/2025	Bảng lương tháng 12/2025 của bạn đã được tạo. Tổng lương: -2.583.411 VNĐ	f	2025-12-03 07:44:33.15	2025-12-03 07:44:33.15
a28c0fbb-6275-41ee-a6f7-4f06672b4b2b	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-02	f	2025-12-03 07:44:48.8	2025-12-03 07:44:48.8
fb444e3e-5cb4-4ba1-a0c8-9926f0255a76	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-02	f	2025-12-03 07:44:48.801	2025-12-03 07:44:48.801
b069008f-2279-48f8-bb66-767401628b35	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-02	f	2025-12-03 07:44:48.807	2025-12-03 07:44:48.807
5c22dafd-c9ab-4ae9-a7b7-f38879fd4143	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-03	f	2025-12-03 07:44:48.812	2025-12-03 07:44:48.812
32dea257-fdd7-457c-9480-5cd11ec5f882	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-03	f	2025-12-03 07:44:48.815	2025-12-03 07:44:48.815
cd225a1b-d972-49c5-aaea-ce0068710171	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-04	f	2025-12-03 07:44:48.817	2025-12-03 07:44:48.817
07935a30-a18e-46e9-95a8-060e13510277	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-04	f	2025-12-03 07:44:48.818	2025-12-03 07:44:48.818
8b9db927-24f4-4be8-8484-71e46bcad56d	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-04	f	2025-12-03 07:44:48.823	2025-12-03 07:44:48.823
eb316d64-37ea-4eb6-9b3b-27b97e19712f	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-05	f	2025-12-03 07:44:48.829	2025-12-03 07:44:48.829
aba3b072-4da7-4d00-9ad2-eff245af908e	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-06	f	2025-12-03 07:44:48.833	2025-12-03 07:44:48.833
ba8e308e-2338-4235-815b-1421b256a04b	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-06	f	2025-12-03 07:44:48.835	2025-12-03 07:44:48.835
be327c36-0b36-434d-8bda-2ee50e528fe0	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-09	f	2025-12-03 07:44:48.836	2025-12-03 07:44:48.836
bfee86bf-49cf-4832-96d5-76440e8624a7	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-09	f	2025-12-03 07:44:48.84	2025-12-03 07:44:48.84
2109d56e-f8ab-44a7-8a4d-3ed5365271f3	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-09	f	2025-12-03 07:44:48.843	2025-12-03 07:44:48.843
0565f88c-0313-4d8c-a26a-98e9ffcacc31	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-12	f	2025-12-03 07:44:48.862	2025-12-03 07:44:48.862
4f304328-db1b-4f05-a09a-e69be9e24947	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-12	f	2025-12-03 07:44:48.864	2025-12-03 07:44:48.864
2a22f23a-431d-48d8-8f31-069cc0b6c96b	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-16	f	2025-12-03 07:44:48.875	2025-12-03 07:44:48.875
d8160c8a-ca45-4627-93ce-77155a2f8147	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-17	f	2025-12-03 07:44:48.88	2025-12-03 07:44:48.88
1a152066-c033-4d66-b609-45bba4d51233	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-18	f	2025-12-03 07:44:48.89	2025-12-03 07:44:48.89
2df648cc-b343-4393-8d27-be5cc1498c7b	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-20	f	2025-12-03 07:44:48.898	2025-12-03 07:44:48.898
edd4a9cc-b890-4918-83fc-dcf9011fe989	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-23	f	2025-12-03 07:44:48.908	2025-12-03 07:44:48.908
b5d6c85b-a43c-4140-92dd-1ce676beef12	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-25	f	2025-12-03 07:44:48.912	2025-12-03 07:44:48.912
2dcb6843-e810-42a6-9274-9f1157302a92	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-26	f	2025-12-03 07:44:48.917	2025-12-03 07:44:48.917
22dce334-35e6-4f27-88dd-b87418e1e9d2	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-26	f	2025-12-03 07:44:48.92	2025-12-03 07:44:48.92
cbf48eca-75fb-465e-9dce-c77b08ca2a11	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-10	f	2025-12-03 07:44:48.848	2025-12-03 07:44:48.848
6a5593ef-f8f9-4d14-a81f-d4f385f9a826	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-10	f	2025-12-03 07:44:48.851	2025-12-03 07:44:48.851
a916cdea-f8c4-4687-b891-fff585f26b2c	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-11	f	2025-12-03 07:44:48.857	2025-12-03 07:44:48.857
f1310341-df0e-4165-9a44-52c591ac8508	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-12	f	2025-12-03 07:44:48.866	2025-12-03 07:44:48.866
c5bee18f-c6cd-4a25-84d1-2f92f9225cb6	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-13	f	2025-12-03 07:44:48.867	2025-12-03 07:44:48.867
9cbad74e-11b4-48b8-9b42-7c2868dcc226	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-16	f	2025-12-03 07:44:48.877	2025-12-03 07:44:48.877
5316f501-d47c-4df7-a0e8-6ecd7513028b	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-16	f	2025-12-03 07:44:48.878	2025-12-03 07:44:48.878
7542e218-815f-47ac-b067-4b1b48a41068	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-18	f	2025-12-03 07:44:48.886	2025-12-03 07:44:48.886
de245f65-4cb5-4388-aba2-1fc0bee7fbca	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-19	f	2025-12-03 07:44:48.892	2025-12-03 07:44:48.892
5592bea9-d7b9-401c-88f9-76d6e2edf660	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-19	f	2025-12-03 07:44:48.894	2025-12-03 07:44:48.894
08b7b813-4904-437b-8aa4-63cb2b7cec2d	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-19	f	2025-12-03 07:44:48.896	2025-12-03 07:44:48.896
0e761add-f8e0-47b4-968a-9eb8057f344a	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-20	f	2025-12-03 07:44:48.899	2025-12-03 07:44:48.899
c3a20fe7-c2df-412b-8906-7d1c48a20244	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-20	f	2025-12-03 07:44:48.901	2025-12-03 07:44:48.901
734c4095-a058-42f4-a42c-b028ada7f69a	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-23	f	2025-12-03 07:44:48.906	2025-12-03 07:44:48.906
6d33ba4f-699b-40de-86c1-5766020bb7aa	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-24	f	2025-12-03 07:44:48.91	2025-12-03 07:44:48.91
b0db1a38-c0d7-4f66-a81c-47dade41be0a	503d0ed0-78ce-49c4-becc-73cc90048568	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.409.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-26	f	2025-12-03 07:44:48.913	2025-12-03 07:44:48.913
a1efca3b-c15f-45d5-ad5a-24e28bdf3d73	51698869-f0f4-4f12-8035-4ec5e48e797e	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 1.109.091 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-27	f	2025-12-03 07:44:48.925	2025-12-03 07:44:48.925
c297d0cf-1dfd-40d8-9ba2-5f7b06c1cb58	admin-employee-id-001	SYSTEM	Bạn đã bị phạt	Bạn đã bị phạt 0 VNĐ. Lý do: Nghỉ không phép ngày 2025-11-27	f	2025-12-03 07:44:48.928	2025-12-03 07:44:48.928
0bc27a93-858a-44c4-bd75-43f0023236b3	51698869-f0f4-4f12-8035-4ec5e48e797e	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: -245.879 VNĐ	f	2025-12-03 07:44:48.932	2025-12-03 07:44:48.932
4dd5749f-ad00-438d-b772-f364d69f1b40	admin-employee-id-001	PAYROLL	Bảng lương tháng 11/2025	Bảng lương tháng 11/2025 của bạn đã được tạo. Tổng lương: -581.000 VNĐ	f	2025-12-03 07:44:48.934	2025-12-03 07:44:48.934
\.


--
-- TOC entry 5111 (class 0 OID 19678)
-- Dependencies: 226
-- Data for Name: Payment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Payment" (id, "payrollId", "paidDate", amount, note, "createdAt") FROM stdin;
22a133e9-9654-4081-baaf-692417fec719	afde3310-5761-4d81-ba2b-506a971a6dd5	2025-12-03 01:22:16.323	27007500	Payment for payroll 11/2025	2025-12-03 01:22:16.323
\.


--
-- TOC entry 5110 (class 0 OID 19667)
-- Dependencies: 225
-- Data for Name: Payroll; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Payroll" (id, "employeeId", month, year, bonus, "totalSalary", status, "createdAt", "updatedAt", allowance, "baseSalary", "overtimeHours", "salaryCoefficient", "standardWorkHours", "totalOTAmount", "totalWorkAmount", "actualWorkDays", "insuranceDeduction", "otherDeduction", "salaryV1", "salaryV2", "taxDeduction") FROM stdin;
3c808570-fc2d-4c88-aa10-80439487da0d	49f6605c-e52a-4e5f-9462-ad1d23b7a599	12	2025	0	500000	pending	2025-12-03 07:01:12.82	2025-12-03 07:44:32.928	500000	4000000	0	1	0	0	0	0	0	0	0	0	0
5f6fcd5b-3c60-49c4-9e95-c840a0fbb8a3	503d0ed0-78ce-49c4-becc-73cc90048568	12	2025	0	-2583411	pending	2025-12-03 07:01:12.821	2025-12-03 07:44:33.144	1000000	10000000	0	3	184	0	31000000	0	3150000	29590911	30000000	0	842500
2bb2dd6d-ca74-466d-8073-8e8650c905a2	admin-employee-id-001	12	2025	0	0	pending	2025-12-03 07:01:12.824	2025-12-03 07:44:33.148	0	\N	0	1	184	0	0	0	0	0	0	0	0
6093da84-992e-439a-b6c5-019feb84d2b3	51698869-f0f4-4f12-8035-4ec5e48e797e	12	2025	0	-3004152	pending	2025-12-03 07:01:12.82	2025-12-03 07:44:33.149	1000000	10000000	0	2.34	184	0	24400000	0	2457000	24400002	23400000	0	547150
cb3e9b2c-5593-4720-bf8b-d3c8a604082d	49f6605c-e52a-4e5f-9462-ad1d23b7a599	11	2025	0	500000	pending	2025-12-03 07:44:48.794	2025-12-03 07:44:48.794	500000	4000000	0	1	0	0	0	0	0	0	0	0	0
afde3310-5761-4d81-ba2b-506a971a6dd5	503d0ed0-78ce-49c4-becc-73cc90048568	11	2025	0	670862	pending	2025-11-24 16:14:11.576	2025-12-03 07:44:48.925	1000000	10000000	0	3	160	0	31000000	0.5	3150000	26336638	30000000	0	842500
e197c444-bd19-4bc6-b893-813d54ce154c	51698869-f0f4-4f12-8035-4ec5e48e797e	11	2025	0	-245879	pending	2025-12-02 16:16:04.884	2025-12-03 07:44:48.929	1000000	10000000	0	2.34	160	0	24400000	0	2457000	21641729	23400000	0	547150
83b267a0-60b2-426e-8b58-b3922a0a8ce6	admin-employee-id-001	11	2025	0	-581000	pending	2025-11-24 16:14:11.644	2025-12-03 07:44:48.931	0	\N	0	1	160	0	0	0	0	581000	0	0	0
\.


--
-- TOC entry 5106 (class 0 OID 19631)
-- Dependencies: 221
-- Data for Name: Position; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Position" (id, title, "baseSalary", allowance, "gradeLevel", "createdAt", "updatedAt", description, "businessSalary") FROM stdin;
25327bc9-6b80-466c-8c60-2d3f10ea67aa	Giám đốc Chi nhánh	30000000	30000000	1	2025-11-21 08:18:33.084	2025-11-21 08:18:33.084	Quản lý, điều hành toàn bộ hoạt động chi nhánh. Phê duyệt các quyết định nhân sự, tài chính, tín dụng và báo cáo trực tiếp cho hội sở Agribank.	0
56ea6775-34e1-45de-a522-b6ddde9f5d3a	Phó Giám đốc Chi nhánh	25000000	4000000	1	2025-11-21 08:19:05.097	2025-11-21 08:19:05.097	Hỗ trợ giám đốc quản lý hoạt động chi nhánh; phụ trách các mảng cụ thể như tín dụng, kế toán hoặc hành chính.	0
f4c342ad-d4f4-4036-8f82-be54ec190fc4	Trưởng phòng	18000000	3000000	2	2025-11-21 08:20:36.991	2025-11-21 08:20:36.991	Quản lý, giám sát hoạt động của phòng ban; phân công công việc và đánh giá hiệu suất nhân viên.	0
d782ff83-1046-4ea3-9a1a-b39c275600a7	Phó phòng	15000000	2000000	2	2025-11-21 08:21:06.842	2025-11-21 08:21:06.842	Hỗ trợ trưởng phòng trong công tác quản lý, xử lý nghiệp vụ, thay mặt trưởng phòng khi cần thiết.	0
170b1087-910a-4aa8-afda-7be8030f3730	Chuyên viên chính	12000000	1500000	3	2025-11-21 08:21:42.762	2025-11-21 08:21:42.762	Thực hiện nghiệp vụ chuyên sâu; hỗ trợ đào tạo nhân viên mới; đảm nhiệm các công việc phức tạp trong phòng.	0
a7fe3dee-b043-4198-9f2e-66c239c00ff4	Nhân viên	10000000	1000000	3	2025-11-21 08:22:08.257	2025-11-21 08:22:08.257	Thực hiện công việc hằng ngày theo sự phân công của cấp trên, tuân thủ quy trình nghiệp vụ của Agribank.	0
89329dfc-095c-4328-8528-3008e35fa5d3	Thực tập sinh	4000000	500000	4	2025-11-21 08:22:35.177	2025-11-21 08:22:35.177	Học hỏi, hỗ trợ nhân viên chính trong các công việc hành chính hoặc nghiệp vụ cơ bản. Không tham gia phê duyệt nghiệp vụ.	0
\.


--
-- TOC entry 5113 (class 0 OID 19695)
-- Dependencies: 228
-- Data for Name: Request; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Request" (id, "employeeId", "requestTypeId", reason, "startDate", "endDate", status, "approvedById", "approvedDate", "createdAt", "updatedAt") FROM stdin;
c5d38e8d-0ad3-4a55-b24a-9a2934ba2777	503d0ed0-78ce-49c4-becc-73cc90048568	0497621a-ef7e-44d0-88dd-0e94b31e3991	Em xin nghỉ phép	2025-12-03 00:00:00	2025-12-03 00:00:00	APPROVED	admin-employee-id-001	2025-12-03 01:23:21.6	2025-12-03 01:23:07.306	2025-12-03 01:23:21.602
\.


--
-- TOC entry 5114 (class 0 OID 19704)
-- Dependencies: 229
-- Data for Name: RequestType; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RequestType" (id, name, description, "createdAt", "updatedAt") FROM stdin;
0497621a-ef7e-44d0-88dd-0e94b31e3991	Nghỉ phép	Annual Leave	2025-11-27 04:29:12.853	2025-11-27 04:29:12.853
2dd37f79-70fb-4865-8fd1-2f681a21fa94	Nghỉ phép có lương	Đơn xin nghỉ phép có hưởng lương theo quy định	2025-11-29 14:15:47.424	2025-11-29 14:15:47.424
\.


--
-- TOC entry 5112 (class 0 OID 19687)
-- Dependencies: 227
-- Data for Name: RewardPenalty; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."RewardPenalty" (id, "employeeId", type, reason, amount, "createdAt", "updatedAt") FROM stdin;
bf553a4d-b335-4f06-9aad-e39ba8df5d4e	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-01	1409091	2025-12-03 07:44:32.928	2025-12-03 07:44:32.928
44ea59a2-feed-48a5-980f-b3804a295822	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-03	0	2025-12-03 07:44:32.986	2025-12-03 07:44:32.986
61d575af-8b39-4efa-866e-2f26b2ca7073	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-04	1109091	2025-12-03 07:44:33	2025-12-03 07:44:33
1cde93e7-6f24-4b88-9310-96f36892f6cf	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-08	1409091	2025-12-03 07:44:33.012	2025-12-03 07:44:33.012
25166773-b461-4da7-9f73-3b919b5a2ba7	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-09	1409091	2025-12-03 07:44:33.02	2025-12-03 07:44:33.02
33963d36-b0c9-47d8-be92-11f5e9445f18	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-08	0	2025-12-03 07:44:33.023	2025-12-03 07:44:33.023
b69fbe96-3d25-4da3-931b-1eceea2bb276	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-10	1409091	2025-12-03 07:44:33.03	2025-12-03 07:44:33.03
e4206cd6-9a8c-4833-9832-a11dc12b5053	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-09	1109091	2025-12-03 07:44:33.031	2025-12-03 07:44:33.031
75f32310-e08d-4744-8641-e0203508bbb2	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-10	0	2025-12-03 07:44:33.037	2025-12-03 07:44:33.037
fba870fe-0e59-43d8-857c-fd8590216653	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-11	0	2025-12-03 07:44:33.045	2025-12-03 07:44:33.045
6442c831-1e01-45ab-9016-f8846141253a	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-15	0	2025-12-03 07:44:33.059	2025-12-03 07:44:33.059
f9dce08e-74bc-4796-aa97-606c6c0e0b9b	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-16	0	2025-12-03 07:44:33.068	2025-12-03 07:44:33.068
cd302e1f-c681-4fc8-8528-7f56c5693f3c	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-17	1409091	2025-12-03 07:44:33.07	2025-12-03 07:44:33.07
aa1a7186-715c-4abc-b299-651c906f4a45	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-18	1109091	2025-12-03 07:44:33.083	2025-12-03 07:44:33.083
9e48c106-5c8f-4d79-b14c-0d3e9dd9be13	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-21	1409091	2025-12-03 07:44:33.085	2025-12-03 07:44:33.085
71cc12d4-467a-4de0-8891-8e674d2a7c75	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-21	0	2025-12-03 07:44:33.093	2025-12-03 07:44:33.093
7ed10a78-95b3-44a5-ad3b-6e158de46907	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-23	1409091	2025-12-03 07:44:33.1	2025-12-03 07:44:33.1
9561b045-a103-4d71-9abc-77f59374d484	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-24	1409091	2025-12-03 07:44:33.107	2025-12-03 07:44:33.107
f8f5abab-0f01-4c55-a32b-50d7adc4e02a	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-25	1409091	2025-12-03 07:44:33.115	2025-12-03 07:44:33.115
712d4eff-b7cc-4e72-ab68-6eb5a27df5c3	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-25	1109091	2025-12-03 07:44:33.12	2025-12-03 07:44:33.12
783a1da2-f781-4c73-8796-a2cf572bf7d3	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-28	1109091	2025-12-03 07:44:33.126	2025-12-03 07:44:33.126
16a49284-f15c-48f7-b73a-88d9a1b02286	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-02	1409091	2025-12-03 07:44:48.797	2025-12-03 07:44:48.797
d28c2dc7-2bd1-445f-b92f-bf2a6054e05f	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-03	0	2025-12-03 07:44:48.803	2025-12-03 07:44:48.803
3d3bbc17-f49a-42cc-9841-10c2c82de0be	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-03	1109091	2025-12-03 07:44:48.805	2025-12-03 07:44:48.805
78793379-11f3-49b6-af5c-13901ebc97bc	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-03	1409091	2025-12-03 07:44:48.811	2025-12-03 07:44:48.811
247332b5-593f-4955-b35b-f50d0e92cccc	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-04	0	2025-12-03 07:44:48.814	2025-12-03 07:44:48.814
73275c55-be42-4a8c-a43f-0f044c96d534	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-04	1409091	2025-12-03 07:44:48.817	2025-12-03 07:44:48.817
7aa5be40-cac9-4078-9907-488f6995bf5f	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-05	1409091	2025-12-03 07:44:48.825	2025-12-03 07:44:48.825
b5d2d73a-361b-4da1-8236-661cae31a54a	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-06	0	2025-12-03 07:44:48.827	2025-12-03 07:44:48.827
1cbc4b4f-0656-4baa-9cc6-39e42cf710d7	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-06	1109091	2025-12-03 07:44:48.829	2025-12-03 07:44:48.829
569315f7-a1c1-454d-9afe-0bf14c0642d6	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-10	0	2025-12-03 07:44:48.841	2025-12-03 07:44:48.841
7cbb8a7f-f813-49bb-b565-ef3b2ba822b9	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-11	0	2025-12-03 07:44:48.85	2025-12-03 07:44:48.85
d0469237-ec9f-430a-a1b6-b967bbf4da85	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-11	1409091	2025-12-03 07:44:48.853	2025-12-03 07:44:48.853
3ebd0e58-a567-459c-ba43-04f051dd75bd	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-12	0	2025-12-03 07:44:48.858	2025-12-03 07:44:48.858
b62e7773-38d0-45ed-ac7a-86ce2df7ebac	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-12	1409091	2025-12-03 07:44:48.862	2025-12-03 07:44:48.862
19840474-2892-4679-b3d5-0ff00965747c	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-13	0	2025-12-03 07:44:48.864	2025-12-03 07:44:48.864
f37e15c1-977b-421f-a6df-a9f37e952e53	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-16	0	2025-12-03 07:44:48.869	2025-12-03 07:44:48.869
ddb00c0a-5882-4e01-ac43-e5dc8f64d89f	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-16	1109091	2025-12-03 07:44:48.873	2025-12-03 07:44:48.873
d9917af9-7c16-47fa-a29c-4d3245128caf	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-17	1109091	2025-12-03 07:44:48.879	2025-12-03 07:44:48.879
7004f5b4-43c9-44b1-bc07-13bcaa7afab3	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-17	1409091	2025-12-03 07:44:48.88	2025-12-03 07:44:48.88
fcfd8684-92e1-4cab-9722-a96023c5f738	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-18	0	2025-12-03 07:44:48.882	2025-12-03 07:44:48.882
c24b8b52-baa0-461c-a1ad-c876bf588826	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-18	1109091	2025-12-03 07:44:48.884	2025-12-03 07:44:48.884
9957b91b-6552-4c55-acca-38b7d0e7eb4e	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-18	1409091	2025-12-03 07:44:48.885	2025-12-03 07:44:48.885
af86c41e-c98e-4cbd-9624-f9864565b5b6	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-19	1109091	2025-12-03 07:44:48.891	2025-12-03 07:44:48.891
3a9d4223-3c63-4e27-a2ae-dd213d7105be	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-19	1409091	2025-12-03 07:44:48.892	2025-12-03 07:44:48.892
e2704c13-0e40-46f7-9fa2-ef214f531c0f	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-20	1409091	2025-12-03 07:44:48.898	2025-12-03 07:44:48.898
bdfa6f99-667d-424f-a3a2-10dc7ad90404	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-23	1409091	2025-12-03 07:44:48.902	2025-12-03 07:44:48.902
f1b1948e-f353-4ff5-9e7b-1f916fc0edea	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-26	1109091	2025-12-03 07:44:48.914	2025-12-03 07:44:48.914
9a298819-a258-40d8-b3ec-95eed3cfd191	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-01	1109091	2025-12-03 07:44:32.928	2025-12-03 07:44:32.928
844627b5-9453-4fcf-9de1-c7e219bbfcea	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-02	0	2025-12-03 07:44:32.974	2025-12-03 07:44:32.974
ea249b48-99e4-4242-9ec9-c8281b503f09	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-04	1409091	2025-12-03 07:44:32.986	2025-12-03 07:44:32.986
e31f441a-5d34-4516-8fe1-9aa91099dd38	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-04	0	2025-12-03 07:44:32.999	2025-12-03 07:44:32.999
01f446c3-b64b-41b3-80fb-bec71c02cd26	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-07	1109091	2025-12-03 07:44:33.012	2025-12-03 07:44:33.012
03a43d18-74c4-4fa7-bb31-4241ac958302	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-08	1109091	2025-12-03 07:44:33.023	2025-12-03 07:44:33.023
fa841ea8-6180-4985-b610-18f158d87a8a	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-10	1109091	2025-12-03 07:44:33.037	2025-12-03 07:44:33.037
e20ec6a2-9295-47d0-8d4c-3dead665e197	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-11	1109091	2025-12-03 07:44:33.045	2025-12-03 07:44:33.045
1eb1a166-37a5-43cf-8d80-179a94474373	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-14	1109091	2025-12-03 07:44:33.052	2025-12-03 07:44:33.052
a2f02293-a5f6-408c-9687-f61192e10531	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-17	1109091	2025-12-03 07:44:33.078	2025-12-03 07:44:33.078
b5d74c46-0b96-493c-aea7-275569a8f2db	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-18	1409091	2025-12-03 07:44:33.08	2025-12-03 07:44:33.08
e9317731-62bd-47cc-973d-afaa14f76277	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-21	1109091	2025-12-03 07:44:33.093	2025-12-03 07:44:33.093
f82e509a-7e65-44d1-9c1a-a89792d3e118	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-22	1409091	2025-12-03 07:44:33.095	2025-12-03 07:44:33.095
29489cb4-2d11-4f6d-b3f1-d0bb17d7873c	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-22	1109091	2025-12-03 07:44:33.098	2025-12-03 07:44:33.098
95f124cb-cc1b-4dd8-a115-981af3f9c133	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-23	0	2025-12-03 07:44:33.103	2025-12-03 07:44:33.103
858e5a44-faf8-438f-91b4-06060768b371	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-24	0	2025-12-03 07:44:33.112	2025-12-03 07:44:33.112
10d6728c-f2be-4b03-a101-f3b96967ab56	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-24	1109091	2025-12-03 07:44:33.115	2025-12-03 07:44:33.115
77369a91-4cfb-4685-8d17-41cea948f494	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-28	1409091	2025-12-03 07:44:33.119	2025-12-03 07:44:33.119
7c1f8763-f2a4-45b2-804d-ffc891011e5d	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-29	1109091	2025-12-03 07:44:33.131	2025-12-03 07:44:33.131
d19c9010-e189-48d8-b945-4f0d2cd9286d	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-30	0	2025-12-03 07:44:33.134	2025-12-03 07:44:33.134
377dc0b8-305a-4e85-8a84-1f6baa0073f7	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-02	1109091	2025-12-03 07:44:48.796	2025-12-03 07:44:48.796
37e8010c-768c-4c96-b234-b0f493ff47d3	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-27	1409091	2025-12-03 07:44:48.916	2025-12-03 07:44:48.916
8c58eb65-4dad-4b70-b966-07ac9b64d918	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-26	0	2025-12-03 07:44:48.916	2025-12-03 07:44:48.916
64bf10bc-307b-4895-b357-d176c96fa81d	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-27	1109091	2025-12-03 07:44:48.92	2025-12-03 07:44:48.92
c4fee7af-14a2-49bc-969b-3c3d13f1434a	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-27	0	2025-12-03 07:44:48.923	2025-12-03 07:44:48.923
10dd887c-c576-40d4-8c93-c38383b689a5	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-01	0	2025-12-03 07:44:32.928	2025-12-03 07:44:32.928
200ce2ad-b782-4240-af46-2a9ce7915890	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-03	1409091	2025-12-03 07:44:32.974	2025-12-03 07:44:32.974
e23296c4-7808-448b-9312-e23ad5beda92	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-02	1109091	2025-12-03 07:44:32.976	2025-12-03 07:44:32.976
3d1a9fa5-5bd0-45dc-993a-da8932e66074	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-03	1109091	2025-12-03 07:44:32.986	2025-12-03 07:44:32.986
c8d4b24b-769d-4942-97ca-b08927b756e8	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-07	1409091	2025-12-03 07:44:33	2025-12-03 07:44:33
916f3644-71be-4280-a4ff-dafb9c4a7caa	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-07	0	2025-12-03 07:44:33.012	2025-12-03 07:44:33.012
38e66ffc-07b4-431c-9a25-85519ee27077	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-09	0	2025-12-03 07:44:33.031	2025-12-03 07:44:33.031
ff9ae4f5-06ae-4bce-9c4b-0585037cb606	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-11	1409091	2025-12-03 07:44:33.037	2025-12-03 07:44:33.037
3cfccaf2-381a-4e85-b799-1cf2225245a8	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-14	1409091	2025-12-03 07:44:33.045	2025-12-03 07:44:33.045
7e0227e3-321c-432a-b70c-711f3e57d370	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-14	0	2025-12-03 07:44:33.052	2025-12-03 07:44:33.052
3afeba7b-0f13-4a7d-bc06-e8358b36510f	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-15	1409091	2025-12-03 07:44:33.053	2025-12-03 07:44:33.053
c19207c8-3f4c-4e86-97bf-7bd5c3a336f2	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-15	1109091	2025-12-03 07:44:33.06	2025-12-03 07:44:33.06
c4e70b6c-bea8-49fa-a957-1011ebbcb7b2	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-16	1409091	2025-12-03 07:44:33.062	2025-12-03 07:44:33.062
809e09a7-1062-4c7d-a7db-6a045226e1a9	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-16	1109091	2025-12-03 07:44:33.068	2025-12-03 07:44:33.068
f8667c86-72c9-45c4-8f28-822f86a3c9fe	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-17	0	2025-12-03 07:44:33.077	2025-12-03 07:44:33.077
5d94a515-af5d-4121-bbde-f3ef218dfa37	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-18	0	2025-12-03 07:44:33.083	2025-12-03 07:44:33.083
54aca797-e23c-40db-b1d7-835e85542b35	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-22	0	2025-12-03 07:44:33.098	2025-12-03 07:44:33.098
12cfd742-4bc0-4266-b0d5-82e9ceafa436	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-23	1109091	2025-12-03 07:44:33.107	2025-12-03 07:44:33.107
e727d755-91fe-44f1-8dd9-9b5475f041d0	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-25	0	2025-12-03 07:44:33.118	2025-12-03 07:44:33.118
e15c87c2-e4d8-40fa-a5f2-272807b92a42	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-28	0	2025-12-03 07:44:33.124	2025-12-03 07:44:33.124
8c7f0af1-257e-4996-8d68-713b5d1619c4	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-29	1409091	2025-12-03 07:44:33.126	2025-12-03 07:44:33.126
caca239f-5b94-48c1-bd2c-812745edc64c	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-12-29	0	2025-12-03 07:44:33.13	2025-12-03 07:44:33.13
31c4d252-cb36-4282-89e1-b87b857964b4	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-12-30	1409091	2025-12-03 07:44:33.131	2025-12-03 07:44:33.131
9a5805ca-af2c-4c4f-b730-136087a86ff4	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-12-30	1109091	2025-12-03 07:44:33.136	2025-12-03 07:44:33.136
b8a2b003-c738-49b4-86d8-e3c606b30c29	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-02	0	2025-12-03 07:44:48.792	2025-12-03 07:44:48.792
0e557255-1d1e-468d-a11e-acaa062df3c4	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-04	1109091	2025-12-03 07:44:48.814	2025-12-03 07:44:48.814
18b854fd-98d3-4fe4-a84b-924b9bf5f3b5	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-05	0	2025-12-03 07:44:48.819	2025-12-03 07:44:48.819
347c0827-29e6-4f8f-9445-f41acf225fb3	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-05	1109091	2025-12-03 07:44:48.823	2025-12-03 07:44:48.823
2f68616a-72b8-40a3-8a34-4216c568481b	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-06	1409091	2025-12-03 07:44:48.831	2025-12-03 07:44:48.831
41a673eb-093e-4596-92ff-9a228ea2093c	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-09	0	2025-12-03 07:44:48.833	2025-12-03 07:44:48.833
232b31a3-69d0-490b-acf2-5d4ae0fc309a	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-09	1109091	2025-12-03 07:44:48.835	2025-12-03 07:44:48.835
68b3b72a-e599-40af-8859-7e07937cb6b6	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-09	1409091	2025-12-03 07:44:48.836	2025-12-03 07:44:48.836
4a9ffbef-5d7a-4b8b-8430-c107917a7b2b	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-10	1109091	2025-12-03 07:44:48.843	2025-12-03 07:44:48.843
7e2f4f6f-aaeb-44f0-a8cd-ec2acbcce686	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-10	1409091	2025-12-03 07:44:48.848	2025-12-03 07:44:48.848
6aec761d-7ed3-4542-8743-562015cd7eeb	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-11	1109091	2025-12-03 07:44:48.851	2025-12-03 07:44:48.851
75db7393-1944-41ad-b5eb-4805579af3c0	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-12	1109091	2025-12-03 07:44:48.861	2025-12-03 07:44:48.861
688f01e9-1c80-454e-97c2-9ee05d065132	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-13	1109091	2025-12-03 07:44:48.866	2025-12-03 07:44:48.866
afba634d-fdbc-4f52-a353-a6407aa5792d	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-13	1409091	2025-12-03 07:44:48.867	2025-12-03 07:44:48.867
e1b8a8ef-3109-4e00-a273-59496b325d1d	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-16	1409091	2025-12-03 07:44:48.875	2025-12-03 07:44:48.875
beb67e1c-cc02-42c4-aec0-61fd348daf46	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-17	0	2025-12-03 07:44:48.877	2025-12-03 07:44:48.877
48009ad2-e360-4dbd-9cd5-a66c56a3a43c	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-19	0	2025-12-03 07:44:48.886	2025-12-03 07:44:48.886
fd787a4b-eab7-4dce-ba24-ae9ffd00cbbd	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-20	0	2025-12-03 07:44:48.894	2025-12-03 07:44:48.894
2edaef98-cd38-49b9-a02c-dbcfdbd45464	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-20	1109091	2025-12-03 07:44:48.896	2025-12-03 07:44:48.896
11aefedd-87c9-4069-a3dc-81c4594a8030	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-23	0	2025-12-03 07:44:48.899	2025-12-03 07:44:48.899
aa8563ce-e11f-46a0-8a55-5bcc3d0def30	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-23	1109091	2025-12-03 07:44:48.901	2025-12-03 07:44:48.901
126e9502-e1d8-48f7-b48d-b995fb25396a	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-24	0	2025-12-03 07:44:48.906	2025-12-03 07:44:48.906
664cde3f-8eb3-44c2-b3e1-6ddd826a26cc	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Nghỉ không phép ngày 2025-11-25	1109091	2025-12-03 07:44:48.909	2025-12-03 07:44:48.909
6e900244-6b10-4f26-b365-77c4e7d9bc58	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Nghỉ không phép ngày 2025-11-26	1409091	2025-12-03 07:44:48.91	2025-12-03 07:44:48.91
8c757a9b-4712-498a-b08b-702496bae74d	admin-employee-id-001	PENALTY	Nghỉ không phép ngày 2025-11-25	0	2025-12-03 07:44:48.912	2025-12-03 07:44:48.912
a0e0dee8-79ca-499b-8767-f7af7abb9152	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Đi muộn 443 phút ngày 2025-11-24	443000	2025-12-03 01:57:45.321	2025-12-03 01:57:45.321
38c785f1-98f3-4cdf-8b84-833700f6d7ab	admin-employee-id-001	PENALTY	Đi muộn 581 phút ngày 2025-11-28	581000	2025-12-03 01:57:45.321	2025-12-03 01:57:45.321
b1a8a59b-03c4-49dd-895c-9d1089d853e5	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Đi muộn 447 phút ngày 2025-11-24	447000	2025-12-03 01:57:45.321	2025-12-03 01:57:45.321
93c537cb-651e-4c1c-82a5-c3d8dda9ca0b	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Về sớm 126 phút ngày 2025-11-24	126000	2025-12-03 01:57:45.346	2025-12-03 01:57:45.346
b30c7f68-5202-4524-b7b1-8eb73114465d	51698869-f0f4-4f12-8035-4ec5e48e797e	PENALTY	Về sớm 122 phút ngày 2025-11-24	122000	2025-12-03 01:57:45.346	2025-12-03 01:57:45.346
5ca7aa5d-0923-4cf8-9698-40dfc941d294	503d0ed0-78ce-49c4-becc-73cc90048568	PENALTY	Đi muộn 404 phút ngày 2025-11-25	404000	2025-12-03 01:57:45.354	2025-12-03 01:57:45.354
\.


--
-- TOC entry 5107 (class 0 OID 19640)
-- Dependencies: 222
-- Data for Name: Shift; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."Shift" (id, name, "startTime", "endTime", "createdAt", "updatedAt", type) FROM stdin;
e150d7ff-904f-4f03-9b0a-7799ccb7b68c	Ca sáng	23:30:00	03:30:00	2025-11-21 08:24:05.872	2025-11-21 08:33:04.79	MORNING
273cb566-9ddc-4892-9de4-aa73ac985997	Ca chiều	05:00:00	09:00:00	2025-11-21 08:27:49.978	2025-11-21 08:34:17.192	AFTERNOON
6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf	Cả ngày	00:30:00	10:00:00	2025-11-24 14:59:38.533	2025-11-24 14:59:38.533	FULL_DAY
\.


--
-- TOC entry 5108 (class 0 OID 19648)
-- Dependencies: 223
-- Data for Name: WorkSchedule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."WorkSchedule" (id, "employeeId", "shiftId", date, status, "approvedById", "approvedDate", note, "createdAt", "updatedAt") FROM stdin;
001479da-7e81-4ecf-beda-88a0211ed1f4	503d0ed0-78ce-49c4-becc-73cc90048568	6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf	2025-11-22 00:00:00	APPROVED	admin-employee-id-001	2025-12-02 14:39:56.421	Um	2025-11-21 13:55:57.868	2025-12-02 14:39:56.424
b1eafeab-d408-49ec-949d-5ef7aa0fd231	503d0ed0-78ce-49c4-becc-73cc90048568	e150d7ff-904f-4f03-9b0a-7799ccb7b68c	2025-11-24 00:00:00	APPROVED	admin-employee-id-001	2025-11-21 13:56:27.731	OK	2025-11-21 13:55:57.869	2025-11-21 13:56:27.732
d7e4789b-760e-4287-b420-e1083d73e13f	51698869-f0f4-4f12-8035-4ec5e48e797e	273cb566-9ddc-4892-9de4-aa73ac985997	2025-11-27 00:00:00	PENDING	\N	\N	Em xin thay đổi ngày làm vc vì ...	2025-11-26 09:16:58.366	2025-11-26 09:16:58.366
69d25104-91b7-411c-a94d-613f8df992ac	51698869-f0f4-4f12-8035-4ec5e48e797e	6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf	2025-11-10 00:00:00	REJECTED	admin-employee-id-001	2025-12-02 14:41:01.426	Đăng ký qua lịch	2025-11-26 09:08:30.925	2025-12-02 14:41:01.43
f743d8f8-d094-4d84-ba2f-7c9d792d11c6	503d0ed0-78ce-49c4-becc-73cc90048568	273cb566-9ddc-4892-9de4-aa73ac985997	2025-12-03 00:00:00	APPROVED	admin-employee-id-001	2025-12-02 14:42:13.821	\N	2025-12-02 14:41:53.857	2025-12-02 14:42:13.823
5c2463f2-a231-43ec-90e6-19bfe555c600	503d0ed0-78ce-49c4-becc-73cc90048568	6ecd821b-b3c4-4f6e-aa3a-0e123f8874cf	2025-12-17 00:00:00	REJECTED	admin-employee-id-001	2025-12-02 14:54:17.156	Đăng ký qua lịch	2025-12-02 14:49:21.369	2025-12-02 14:54:17.159
be2b1b5c-521a-413c-8858-beb11ba3a6bd	503d0ed0-78ce-49c4-becc-73cc90048568	273cb566-9ddc-4892-9de4-aa73ac985997	2025-12-05 00:00:00	REJECTED	admin-employee-id-001	2025-12-02 14:54:19.388	Đăng ký qua lịch	2025-12-02 14:53:28.301	2025-12-02 14:54:19.391
22f5dfbf-12c0-4dbc-a92f-6b9dee4d700a	49f6605c-e52a-4e5f-9462-ad1d23b7a599	273cb566-9ddc-4892-9de4-aa73ac985997	2025-12-03 00:00:00	APPROVED	admin-employee-id-001	2025-12-03 04:00:39.491	Đăng ký qua lịch	2025-12-03 04:00:10.85	2025-12-03 04:00:39.493
\.


--
-- TOC entry 5102 (class 0 OID 19552)
-- Dependencies: 217
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
1bc2556c-3bc7-4162-82ed-31d79b25258d	75484e2ad600d91bab742db19e1dd0732b418c58589fa930c8d9e4e1cd0dabd1	2025-11-20 10:32:01.176007+07	20251029020957_init_hrm_agribank	\N	\N	2025-11-20 10:32:01.108841+07	1
9d2d9255-2485-4516-bcfa-1877b0876a02	8d7ebfe463a5748af34d01aac3c1ba55ed5eee369b44423be082dc3cb085be0d	2025-11-20 10:32:01.212871+07	20251120023037_update_schema_payroll_v2	\N	\N	2025-11-20 10:32:01.176503+07	1
\.


--
-- TOC entry 4897 (class 2606 OID 19612)
-- Name: Account Account_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Account"
    ADD CONSTRAINT "Account_pkey" PRIMARY KEY (id);


--
-- TOC entry 4911 (class 2606 OID 19666)
-- Name: Attendance Attendance_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Attendance"
    ADD CONSTRAINT "Attendance_pkey" PRIMARY KEY (id);


--
-- TOC entry 4925 (class 2606 OID 28625)
-- Name: AuditLog AuditLog_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."AuditLog"
    ADD CONSTRAINT "AuditLog_pkey" PRIMARY KEY (id);


--
-- TOC entry 4935 (class 2606 OID 30272)
-- Name: ChatMessage ChatMessage_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatMessage"
    ADD CONSTRAINT "ChatMessage_pkey" PRIMARY KEY (id);


--
-- TOC entry 4931 (class 2606 OID 30263)
-- Name: ChatRoomParticipant ChatRoomParticipant_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatRoomParticipant"
    ADD CONSTRAINT "ChatRoomParticipant_pkey" PRIMARY KEY (id);


--
-- TOC entry 4928 (class 2606 OID 30255)
-- Name: ChatRoom ChatRoom_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatRoom"
    ADD CONSTRAINT "ChatRoom_pkey" PRIMARY KEY (id);


--
-- TOC entry 4903 (class 2606 OID 19630)
-- Name: Department Department_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Department"
    ADD CONSTRAINT "Department_pkey" PRIMARY KEY (id);


--
-- TOC entry 4901 (class 2606 OID 19622)
-- Name: Employee Employee_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Employee"
    ADD CONSTRAINT "Employee_pkey" PRIMARY KEY (id);


--
-- TOC entry 4923 (class 2606 OID 19720)
-- Name: Notification Notification_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_pkey" PRIMARY KEY (id);


--
-- TOC entry 4915 (class 2606 OID 19686)
-- Name: Payment Payment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Payment"
    ADD CONSTRAINT "Payment_pkey" PRIMARY KEY (id);


--
-- TOC entry 4913 (class 2606 OID 19677)
-- Name: Payroll Payroll_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Payroll"
    ADD CONSTRAINT "Payroll_pkey" PRIMARY KEY (id);


--
-- TOC entry 4905 (class 2606 OID 19639)
-- Name: Position Position_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Position"
    ADD CONSTRAINT "Position_pkey" PRIMARY KEY (id);


--
-- TOC entry 4921 (class 2606 OID 19711)
-- Name: RequestType RequestType_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RequestType"
    ADD CONSTRAINT "RequestType_pkey" PRIMARY KEY (id);


--
-- TOC entry 4919 (class 2606 OID 19703)
-- Name: Request Request_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Request"
    ADD CONSTRAINT "Request_pkey" PRIMARY KEY (id);


--
-- TOC entry 4917 (class 2606 OID 19694)
-- Name: RewardPenalty RewardPenalty_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RewardPenalty"
    ADD CONSTRAINT "RewardPenalty_pkey" PRIMARY KEY (id);


--
-- TOC entry 4907 (class 2606 OID 19647)
-- Name: Shift Shift_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Shift"
    ADD CONSTRAINT "Shift_pkey" PRIMARY KEY (id);


--
-- TOC entry 4909 (class 2606 OID 19656)
-- Name: WorkSchedule WorkSchedule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."WorkSchedule"
    ADD CONSTRAINT "WorkSchedule_pkey" PRIMARY KEY (id);


--
-- TOC entry 4894 (class 2606 OID 19560)
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- TOC entry 4895 (class 1259 OID 19722)
-- Name: Account_employeeId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Account_employeeId_key" ON public."Account" USING btree ("employeeId");


--
-- TOC entry 4898 (class 1259 OID 19721)
-- Name: Account_username_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Account_username_key" ON public."Account" USING btree (username);


--
-- TOC entry 4936 (class 1259 OID 30277)
-- Name: ChatMessage_roomId_createdAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "ChatMessage_roomId_createdAt_idx" ON public."ChatMessage" USING btree ("roomId", "createdAt");


--
-- TOC entry 4937 (class 1259 OID 30278)
-- Name: ChatMessage_senderId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "ChatMessage_senderId_idx" ON public."ChatMessage" USING btree ("senderId");


--
-- TOC entry 4929 (class 1259 OID 30274)
-- Name: ChatRoomParticipant_employeeId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "ChatRoomParticipant_employeeId_idx" ON public."ChatRoomParticipant" USING btree ("employeeId");


--
-- TOC entry 4932 (class 1259 OID 30276)
-- Name: ChatRoomParticipant_roomId_employeeId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "ChatRoomParticipant_roomId_employeeId_key" ON public."ChatRoomParticipant" USING btree ("roomId", "employeeId");


--
-- TOC entry 4933 (class 1259 OID 30275)
-- Name: ChatRoomParticipant_roomId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "ChatRoomParticipant_roomId_idx" ON public."ChatRoomParticipant" USING btree ("roomId");


--
-- TOC entry 4926 (class 1259 OID 30273)
-- Name: ChatRoom_departmentId_type_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "ChatRoom_departmentId_type_key" ON public."ChatRoom" USING btree ("departmentId", type);


--
-- TOC entry 4899 (class 1259 OID 19828)
-- Name: Employee_employeeCode_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "Employee_employeeCode_key" ON public."Employee" USING btree ("employeeCode");


--
-- TOC entry 4938 (class 2606 OID 19723)
-- Name: Account Account_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Account"
    ADD CONSTRAINT "Account_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4944 (class 2606 OID 19753)
-- Name: Attendance Attendance_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Attendance"
    ADD CONSTRAINT "Attendance_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4955 (class 2606 OID 30294)
-- Name: ChatMessage ChatMessage_roomId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatMessage"
    ADD CONSTRAINT "ChatMessage_roomId_fkey" FOREIGN KEY ("roomId") REFERENCES public."ChatRoom"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4956 (class 2606 OID 30299)
-- Name: ChatMessage ChatMessage_senderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatMessage"
    ADD CONSTRAINT "ChatMessage_senderId_fkey" FOREIGN KEY ("senderId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4953 (class 2606 OID 30289)
-- Name: ChatRoomParticipant ChatRoomParticipant_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatRoomParticipant"
    ADD CONSTRAINT "ChatRoomParticipant_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4954 (class 2606 OID 30284)
-- Name: ChatRoomParticipant ChatRoomParticipant_roomId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatRoomParticipant"
    ADD CONSTRAINT "ChatRoomParticipant_roomId_fkey" FOREIGN KEY ("roomId") REFERENCES public."ChatRoom"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4952 (class 2606 OID 30279)
-- Name: ChatRoom ChatRoom_departmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."ChatRoom"
    ADD CONSTRAINT "ChatRoom_departmentId_fkey" FOREIGN KEY ("departmentId") REFERENCES public."Department"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4939 (class 2606 OID 19733)
-- Name: Employee Employee_departmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Employee"
    ADD CONSTRAINT "Employee_departmentId_fkey" FOREIGN KEY ("departmentId") REFERENCES public."Department"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4940 (class 2606 OID 19728)
-- Name: Employee Employee_positionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Employee"
    ADD CONSTRAINT "Employee_positionId_fkey" FOREIGN KEY ("positionId") REFERENCES public."Position"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4951 (class 2606 OID 19788)
-- Name: Notification Notification_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Notification"
    ADD CONSTRAINT "Notification_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4946 (class 2606 OID 19763)
-- Name: Payment Payment_payrollId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Payment"
    ADD CONSTRAINT "Payment_payrollId_fkey" FOREIGN KEY ("payrollId") REFERENCES public."Payroll"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4945 (class 2606 OID 19758)
-- Name: Payroll Payroll_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Payroll"
    ADD CONSTRAINT "Payroll_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4948 (class 2606 OID 19783)
-- Name: Request Request_approvedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Request"
    ADD CONSTRAINT "Request_approvedById_fkey" FOREIGN KEY ("approvedById") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4949 (class 2606 OID 19773)
-- Name: Request Request_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Request"
    ADD CONSTRAINT "Request_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4950 (class 2606 OID 19778)
-- Name: Request Request_requestTypeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."Request"
    ADD CONSTRAINT "Request_requestTypeId_fkey" FOREIGN KEY ("requestTypeId") REFERENCES public."RequestType"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4947 (class 2606 OID 19768)
-- Name: RewardPenalty RewardPenalty_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."RewardPenalty"
    ADD CONSTRAINT "RewardPenalty_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4941 (class 2606 OID 19748)
-- Name: WorkSchedule WorkSchedule_approvedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."WorkSchedule"
    ADD CONSTRAINT "WorkSchedule_approvedById_fkey" FOREIGN KEY ("approvedById") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4942 (class 2606 OID 19738)
-- Name: WorkSchedule WorkSchedule_employeeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."WorkSchedule"
    ADD CONSTRAINT "WorkSchedule_employeeId_fkey" FOREIGN KEY ("employeeId") REFERENCES public."Employee"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4943 (class 2606 OID 19830)
-- Name: WorkSchedule WorkSchedule_shiftId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."WorkSchedule"
    ADD CONSTRAINT "WorkSchedule_shiftId_fkey" FOREIGN KEY ("shiftId") REFERENCES public."Shift"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5126 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


-- Completed on 2025-12-03 15:11:27

--
-- PostgreSQL database dump complete
--

