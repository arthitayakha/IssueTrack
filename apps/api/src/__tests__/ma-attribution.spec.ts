import { NotFoundException } from "@nestjs/common";
import { MaUsageService } from "../modules/apps/ma-usage.service";
import { pickPeriodId, type PeriodRow } from "../modules/apps/ma-attribution";

/**
 * การผูกชั่วโมงเข้า **รอบ** สัญญา + invariant ที่ `/systems` กับรายงานพึ่ง —
 * in-memory stubs ล้วน ไม่มี DB ไม่มี Nest testing module รันคู่กับ `npm run dev` ได้
 *
 * คุมไว้ 4 เรื่อง:
 *
 * 1. **กติกาผูก** (`pickPeriodId`) — ชั่วโมงเป็นของแถวที่ `created_at <= เวลากรอก`
 *    แล้วเอา `created_at` มากสุด (เสมอ → `id` มากสุด)
 * 2. **ต่ออายุไม่ขโมยชั่วโมงเก่า** / **แถว `buy` ที่สร้างทีหลังไม่ขโมยของก่อนหน้า**
 * 3. **Invariant**: `Σ(periodUsedHours ทุกรอบ) + unattributedHours = pairUsedHours`
 *    (ตัวเดียวกับ "ใช้ไป" ที่หน้าจอโชว์ — ถ้าใครทำให้ผลรวมชนกัน เทสต์นี้งอก)
 * 4. **ไม่เดา** — `actual_fix_at` เป็น `NULL` / อยู่ก่อนรอบแรก → ไม่ระบุรอบเสมอ
 */

const HOUR = 3600;

/* ------------------------------- fixtures ------------------------------- */

interface PeriodFixture extends PeriodRow {
  appId: number;
  companyId: number;
  startedAt: Date | string | null;
  expiresAt: Date | string | null;
  maHours: number | null;
  kind: "renew" | "buy";
}

interface DeductionFixture {
  id: number;
  appId: number;
  companyId: number;
  seconds: number;
  /** `null` = ข้อมูลก่อนระบบ */
  at: string | null;
}

interface IssueFixture {
  id: number;
  issueNumber: string | null;
  title: string;
  taskType: string | null;
  actualFixDuration: number | null;
  actualFixAt: Date | null;
  status?: { name: string } | null;
  programmer?: { name: string } | null;
}

/** แถวงานที่จะโชว์ในป๊อปอัพ (ทุกประเภท) — คนละชุดกับ `DeductionFixture` */
interface ListedFixture {
  id: number;
  appId: number;
  companyId: number;
  at: string;
  taskType?: string | null;
  /** จำลอง SQL filter — ค่าที่ไม่ตรงเงื่อนไขถูกตัดเหมือน `status_id = 4` */
  statusId?: number;
  hours?: number;
}

/** แถว GROUP BY ของ `pairTypeCounts()` — `taskType: null` = ยังไม่ระบุ (`none`) */
interface TypeCountFixture {
  appId: number;
  companyId: number;
  taskType: string | null;
  n: number;
}

function period(overrides: Partial<PeriodFixture>): PeriodFixture {
  return {
    id: 100,
    appId: 7,
    companyId: 3,
    createdAt: "2026-01-01T00:00:00Z",
    startedAt: "2026-01-01",
    expiresAt: "2026-12-31",
    maHours: 40,
    kind: "renew",
    ...overrides,
  };
}

function makeService(
  periods: PeriodFixture[],
  deductions: DeductionFixture[],
  /** แถวของ `pairTypeCounts()` (นับงานแยก type ระดับคู่) — ไม่ส่ง = คู่ไม่มีงาน */
  typeCounts: TypeCountFixture[] = [],
  /** งานที่จะโชว์ในป๊อปอัพ (ทุกประเภท) — ไม่ส่ง = ไม่มีงาน */
  listed: ListedFixture[] = [],
) {
  /** แถวที่ `loadIssues` คืน — ดึงจาก fixture ให้ตรง id เสมอ */
  const issueRows: IssueFixture[] = [
    ...deductions.map((d) => ({
      id: d.id,
      issueNumber: `#${d.id}`,
      title: `งาน ${d.id}`,
      taskType: "ma",
      actualFixDuration: d.seconds,
      actualFixAt: d.at == null ? null : new Date(d.at),
      status: { name: "กำลังดำเนินการ" },
      programmer: { name: "โปรแกรมเมอร์" },
    })),
    ...listed.map((l) => ({
      id: l.id,
      issueNumber: `#${l.id}`,
      title: `บั๊ก ${l.id}`,
      // `null` ต้องคงเป็น null (ยังไม่ระบุประเภท) — ใช้ ?? จะกลายเป็น "bug"
      taskType: l.taskType === undefined ? "bug" : l.taskType,
      actualFixDuration: l.hours ?? 1,
      actualFixAt: new Date(l.at),
      status: { name: "เสร็จสิ้น" },
      programmer: { name: "โปรแกรมเมอร์" },
    })),
  ];

  const links = {
    findOne: jest.fn(async (opts: { where: { id: number } }) => {
      const found = periods.find((p) => p.id === opts.where.id);
      return found ? { ...found } : null;
    }),
    // เรียก 3 แบบ: array (OR ของหลายคู่ — usageCounts), `id: In(...)` (lookup แถว),
    // หรือ object คู่เดียว (periodUsage)
    find: jest.fn(async (opts: { where: unknown }) => {
      const where = opts.where;
      if (Array.isArray(where)) {
        return periods
          .filter((p) => where.some((w) => w.appId === p.appId && w.companyId === p.companyId))
          .map((p) => ({ ...p }));
      }
      const w = where as { appId?: number; companyId?: number; id?: unknown };
      let rows = periods;
      if (w.id !== undefined) {
        const raw = w.id as unknown;
        const ids: number[] = Array.isArray(raw)
          ? raw
          : ((raw as { value?: number[] }).value ?? []);
        rows = rows.filter((p) => ids.includes(p.id));
      } else {
        rows = rows.filter(
          (p) =>
            (w.appId === undefined || p.appId === w.appId) &&
            (w.companyId === undefined || p.companyId === w.companyId),
        );
      }
      return rows.map((p) => ({ ...p }));
    }),
    update: jest.fn(async () => undefined),
  };

  /**
   * fake QB — **สาม query ใช้ payload คนละชุด**: `deductionRows` (MA) เลือก
   * `issue.id`, `pairTypeCounts` เลือก `issue.app_id`, `listedRows` (โชว์ในป๊อปอัพ)
   * เลือก `issue.actual_fix_at` → ใช้ `select` ตัวแรกเป็นตัวบอก ไม่พึ่งลำดับเรียก
   */
  let queryKind: "deduction" | "type" | "listed" = "deduction";
  /** `where`/`andWhere` ของ query นับ type เท่านั้น — ใช้ assert ว่าไม่กรอง `task_type` */
  const typeFilters: string[] = [];

  const qb = {
    leftJoin: jest.fn((): unknown => qb),
    where: jest.fn((sql: string): unknown => {
      if (queryKind === "type") typeFilters.push(sql);
      return qb;
    }),
    andWhere: jest.fn((sql: string): unknown => {
      if (queryKind === "type") typeFilters.push(sql);
      return qb;
    }),
    select: jest.fn((...args: unknown[]): unknown => {
      // `deductionRows` = `issue.id` · `pairTypeCounts` = `issue.app_id`
      // · `listedRows` = `issue.actual_fix_at` (ทุกประเภทที่เสร็จ+กรอกเวลา)
      queryKind =
        args[0] === "issue.app_id"
          ? "type"
          : args[0] === "issue.actual_fix_at"
            ? "listed"
            : "deduction";
      return qb;
    }),
    addSelect: jest.fn((): unknown => qb),
    groupBy: jest.fn((): unknown => qb),
    addGroupBy: jest.fn((): unknown => qb),
    getRawMany: jest.fn(async () =>
      queryKind === "type"
        ? typeCounts.map((t) => ({
            app_id: String(t.appId),
            company_id: String(t.companyId),
            task_type: t.taskType,
            n: String(t.n),
          }))
        : queryKind === "listed"
          ? listed
              // จำลอง `status_id = 4` + `actual_fix_duration > 0`
              .filter((l) => (l.statusId ?? 4) === 4 && (l.hours ?? 1) > 0)
              .map((l) => ({
                id: String(l.id),
                app_id: String(l.appId),
                company_id: String(l.companyId),
                at: l.at,
              }))
          : deductions.map((d) => ({
            id: String(d.id),
            app_id: String(d.appId),
            company_id: String(d.companyId),
            seconds: String(d.seconds),
            at: d.at,
          })),
    ),
  };

  const issues = {
    createQueryBuilder: jest.fn(() => qb),
    /** `loadIssues` — `In(ids)` ของ TypeORM เป็น FindOperator มี `.value` */
    find: jest.fn(async (opts: { where: { id: unknown } }) => {
      const raw = opts.where.id as unknown;
      const ids: number[] = Array.isArray(raw)
        ? raw
        : ((raw as { value?: number[] }).value ?? []);
      return issueRows
        .filter((row) => ids.includes(row.id))
        .map((row) => ({ ...row }));
    }),
  };

  const service = new MaUsageService(
    links as unknown as never,
    { findOne: jest.fn() } as unknown as never,
    { findOne: jest.fn() } as unknown as never,
    issues as unknown as never,
    { findOne: jest.fn() } as unknown as never,
    { notifyMaDepleted: jest.fn() } as unknown as never,
    {
      evaluate: jest.fn().mockResolvedValue(undefined),
      ensureMaDepletedLabels: jest.fn().mockResolvedValue(undefined),
    } as unknown as never,
  );

  return { service, typeFilters };
}

/* --------------------------- กติกาผูก (pure) --------------------------- */

describe("pickPeriodId — รอบที่มีผล ณ ตอนกรอกชั่วโมง", () => {
  const round1: PeriodRow = { id: 10, createdAt: "2026-01-01T00:00:00Z" };
  const round2: PeriodRow = { id: 20, createdAt: "2026-06-01T00:00:00Z" };

  it("คืน null เมื่อไม่มีเวลา (ข้อมูลก่อนระบบ) หรือไม่มีแถวเลย", () => {
    expect(pickPeriodId([round1], null)).toBeNull();
    expect(pickPeriodId([round1], undefined)).toBeNull();
    expect(pickPeriodId([], "2026-07-01T00:00:00Z")).toBeNull();
  });

  it("คืน null เมื่อยังไม่มีแถวไหนถูกสร้างก่อนเวลานั้น", () => {
    expect(pickPeriodId([round1], "2025-12-31T23:59:59Z")).toBeNull();
  });

  it("เลือกแถวที่ถูกสร้างแล้ว ณ เวลานั้น — ไปไม่ถึงแถวที่ยังไม่มีตัวตน", () => {
    expect(pickPeriodId([round1, round2], "2026-03-01T00:00:00Z")).toBe(10);
    expect(pickPeriodId([round1, round2], "2026-07-01T00:00:00Z")).toBe(20);
  });

  it("เวลาเท่ากันพอดีที่แถวใหม่ถูกสร้าง → ถือว่าแถวนั้นมีผลแล้ว", () => {
    expect(pickPeriodId([round1, round2], "2026-06-01T00:00:00Z")).toBe(20);
  });

  it("สร้างเวลาเดียวกัน → ใช้ id มากสุดตัด (tie-break)", () => {
    const a: PeriodRow = { id: 1, createdAt: "2026-01-01T00:00:00Z" };
    const b: PeriodRow = { id: 2, createdAt: "2026-01-01T00:00:00Z" };
    expect(pickPeriodId([a, b], "2026-02-01T00:00:00Z")).toBe(2);
  });

  it("`createdAt` พัง → แถวนั้นถูกตัดทิ้ง ไม่ถูกเดาให้เป็นเจ้าของ", () => {
    const broken: PeriodRow = { id: 99, createdAt: "not-a-date" };
    expect(pickPeriodId([broken, round1], "2026-07-01T00:00:00Z")).toBe(10);
  });
});

/* ------------------------- periodUsage / invariant ------------------------- */

describe("MaUsageService.periodUsage — ผูกเข้ารอบ + invariant", () => {
  /** คู่เดียว 2 รอบ + ชั่วโมงที่กระจัดอยู่ 3 ที่ (รอบ1 / รอบ2 / ไม่ระบุ) */
  const periods = [
    period({ id: 100, createdAt: "2026-01-01T00:00:00Z", maHours: 40 }),
    period({ id: 200, createdAt: "2026-06-01T00:00:00Z", maHours: 50 }),
  ];
  const deductions: DeductionFixture[] = [
    { id: 1, appId: 7, companyId: 3, seconds: 30 * HOUR, at: "2026-03-01T00:00:00Z" },
    { id: 2, appId: 7, companyId: 3, seconds: 10 * HOUR, at: "2026-07-01T00:00:00Z" },
    { id: 3, appId: 7, companyId: 3, seconds: 5 * HOUR, at: null },
  ];

  it("รอบ 1 ได้เฉพาะชั่วโมงที่กรอกก่อนรอบ 2 ถูกสร้าง", async () => {
    const { service } = makeService(periods, deductions);
    const result = await service.periodUsage(7, 100);

    expect(result.round).toBe(1);
    expect(result.periodUsedHours).toBe(30);
    expect(result.count).toBe(1);
    expect(result.issues.map((i) => i.id)).toEqual([1]);
    expect(result.issues[0]).toMatchObject({
      issueNumber: "#1",
      taskType: "ma",
      hours: 30,
      statusName: "กำลังดำเนินการ",
      assigneeName: "โปรแกรมเมอร์",
    });
  });

  it("รอบ 2 ได้เฉพาะชั่วโมงที่กรอกหลังรอบ 2 ถูกสร้าง", async () => {
    const { service } = makeService(periods, deductions);
    const result = await service.periodUsage(7, 200);

    expect(result.round).toBe(2);
    expect(result.periodUsedHours).toBe(10);
    expect(result.count).toBe(1);
    expect(result.maHours).toBe(50);
  });

  it("INVARIANT — ทุกรอบ + ไม่ระบุรอบ = ใช้ไปทั้งคู่ (ตัวเดียวกับที่จอโชว์)", async () => {
    const { service } = makeService(periods, deductions);

    const r1 = await service.periodUsage(7, 100);
    const r2 = await service.periodUsage(7, 200);

    // ทุกแถวต้องรายงาน `pairUsedHours` ชุดเดียวกัน
    expect(r1.pairUsedHours).toBe(45);
    expect(r2.pairUsedHours).toBe(45);
    expect(r1.unattributedHours).toBe(5);
    expect(r2.unattributedHours).toBe(5);

    expect(r1.periodUsedHours + r2.periodUsedHours + r1.unattributedHours).toBe(
      r1.pairUsedHours,
    );
  });

  it("โยน 404 เมื่อ recordId ไม่ใช่ของแอปที่ขอ (กันอ่านข้ามคู่)", async () => {
    const { service } = makeService(periods, deductions);
    await expect(service.periodUsage(99, 100)).rejects.toBeInstanceOf(NotFoundException);
  });

  it("คืนรายการว่าง + count 0 เมื่อทุกชั่วโมงถูกกรอกก่อนรอบนี้ถูกสร้าง", async () => {
    const { service } = makeService(
      [period({ id: 300, createdAt: "2026-08-01T00:00:00Z" })],
      deductions,
    );
    const result = await service.periodUsage(7, 300);

    expect(result.count).toBe(0);
    expect(result.periodUsedHours).toBe(0);
    expect(result.issues).toEqual([]);
    // ชั่วโมงทั้ง 45 ชม. กรอกก่อนรอบนี้มีตัวตน → ตกเป็น "ไม่ระบุรอบ" ทั้งหมด
    // (ไม่ถูกเดาใส่รอบ 300) แต่ยอดรวมของคู่ยังครบตาม invariant
    expect(result.pairUsedHours).toBe(45);
    expect(result.unattributedHours).toBe(45);
    expect(result.periodUsedHours + result.unattributedHours).toBe(result.pairUsedHours);
  });
});

/* ------------------------- แถว buy ไม่ขโมยของก่อนหน้า ------------------------- */

describe("MaUsageService.periodUsage — แถวซื้อชั่วโมง (kind = buy)", () => {
  const periods = [
    period({ id: 100, createdAt: "2026-01-01T00:00:00Z", maHours: 40 }),
    // คัดลอกวันที่มาเป๊ะ แต่ถูกสร้างทีหลัง — แยกรอบจากวันที่ไม่ได้
    period({ id: 200, kind: "buy", createdAt: "2026-06-01T00:00:00Z", maHours: 60 }),
  ];
  const deductions: DeductionFixture[] = [
    { id: 1, appId: 7, companyId: 3, seconds: 10 * HOUR, at: "2026-03-01T00:00:00Z" },
    { id: 2, appId: 7, companyId: 3, seconds: 7 * HOUR, at: "2026-06-15T00:00:00Z" },
  ];

  it("ชั่วโมงก่อนซื้อยังอยู่รอบแรก ชั่วโมงหลังซื้อไปอยู่แถว buy", async () => {
    const { service } = makeService(periods, deductions);

    const before = await service.periodUsage(7, 100);
    const after = await service.periodUsage(7, 200);

    expect(before.periodUsedHours).toBe(10);
    expect(before.count).toBe(1);
    expect(after.periodUsedHours).toBe(7);
    expect(after.count).toBe(1);
    expect(after.kind).toBe("buy");
    expect(before.periodUsedHours + after.periodUsedHours).toBe(before.pairUsedHours);
  });
});

/* ----------------------------- usageCounts (batch) ----------------------------- */

describe("MaUsageService.usageCounts — นับหลายรอบครั้งเดียว", () => {
  const periods = [
    period({ id: 100, createdAt: "2026-01-01T00:00:00Z" }),
    period({ id: 200, createdAt: "2026-06-01T00:00:00Z" }),
  ];
  const deductions: DeductionFixture[] = [
    { id: 1, appId: 7, companyId: 3, seconds: 30 * HOUR, at: "2026-03-01T00:00:00Z" },
    { id: 2, appId: 7, companyId: 3, seconds: 10 * HOUR, at: "2026-07-01T00:00:00Z" },
    { id: 3, appId: 7, companyId: 3, seconds: 5 * HOUR, at: null },
  ];
  /** คู่ไม่มีงาน → 0 ทุกช่อง (รู้จริงว่าเป็น 0 ไม่ใช่ "ดึงไม่ได้") */
  const NO_TYPES = { bug: 0, ma: 0, requirement: 0, none: 0 };

  it("คืนเฉพาะแถวที่มีจริง — id ที่ไม่มีใน DB ไม่ถูกเดาเป็น 0 (เว็บอ่านเป็น `—`)", async () => {
    const { service } = makeService(periods, deductions);
    const counts = await service.usageCounts([100, 200, 999]);

    const byId = new Map(counts.map((c) => [c.recordId, c]));
    expect(byId.get(100)).toEqual({
      recordId: 100,
      count: 1,
      periodUsedHours: 30,
      byType: NO_TYPES,
      listedCount: 0,
      afterExpiryCount: 0,
    });
    expect(byId.get(200)).toEqual({
      recordId: 200,
      count: 1,
      periodUsedHours: 10,
      byType: NO_TYPES,
      listedCount: 0,
      afterExpiryCount: 0,
    });
    // ไม่มี entry = "ไม่รู้" → ฝั่งเว็บโชว์ `—` (ห้ามโชว์ "0 รายการ" เพราะนั่นคือการโกง)
    expect(byId.has(999)).toBe(false);
    expect(counts).toHaveLength(2);
  });

  it("รวม id ซ้ำและคัด id ที่ไม่ใช่จำนวนเต็มบวกทิ้ง", async () => {
    const { service } = makeService(periods, deductions);
    const counts = await service.usageCounts([100, 100, -1, Number.NaN]);

    expect(counts).toHaveLength(1);
    expect(counts[0].recordId).toBe(100);
  });

  it("ไม่ยิง query เลยเมื่อไม่มี recordId (หน้ารายงานยังไม่มีแถว)", async () => {
    const { service } = makeService(periods, deductions);
    await expect(service.usageCounts([])).resolves.toEqual([]);
  });

  /**
   * **`byType` — นับงานของคู่ทุก type** (บั๊ก / MA / Requirement / ไม่ระบุ)
   * ต่างจาก `count` ที่เป็นสูตร MA ล้วน: ตรงนี้**ไม่กรอง `task_type`** และ
   * **ไม่ต้องเคยกรอกเวลา** จึงตอบว่า "โครงการนี้มีงานประเภทอะไรบ้าง" ได้จริง
   */
  it("byType — นับครบ 4 ช่อง, ไม่กรอง task_type, และไม่กระทบสูตร MA เดิม", async () => {
    const { service, typeFilters } = makeService(periods, deductions, [
      { appId: 7, companyId: 3, taskType: "bug", n: 3 },
      { appId: 7, companyId: 3, taskType: "ma", n: 1 },
      { appId: 7, companyId: 3, taskType: "requirement", n: 2 },
      { appId: 7, companyId: 3, taskType: null, n: 4 },
      // คู่อื่น — ห้ามไหลเข้าแถวของคู่ 7×3
      { appId: 7, companyId: 9, taskType: "bug", n: 99 },
      // ค่า task_type ที่ไม่รู้จัก → นับเป็น `none` ไม่หาย
      { appId: 7, companyId: 3, taskType: "feature", n: 5 },
    ]);

    const counts = await service.usageCounts([100, 200]);
    const byId = new Map(counts.map((c) => [c.recordId, c]));

    expect(byId.get(100)?.byType).toEqual({ bug: 3, ma: 1, requirement: 2, none: 9 });
    // ระดับ**คู่** → ทุกรอบของคู่เดียวกันได้ค่าเดียวกัน
    // (ฝั่งรายงานเลือกโชว์เฉพาะแถวล่าสุดของคู่ เพื่อไม่ให้ตัวเลขซ้ำทุกรอบ)
    expect(byId.get(200)?.byType).toEqual(byId.get(100)?.byType);

    // regression: `count` / `periodUsedHours` ยังเป็นสูตร MA เดิมทุกประการ
    expect(byId.get(100)?.count).toBe(1);
    expect(byId.get(100)?.periodUsedHours).toBe(30);

    // query นับ type ต้องไม่มีเงื่อนไข `task_type` เลย — ถ้ามี = บั๊ก/Requirement
    // ถูกกรองทิ้งเงียบ ๆ แล้วคอลัมน์ใหม่จะโชว์ 0 ทั้งที่มีงานจริง
    expect(typeFilters.length).toBeGreaterThan(0);
    expect(typeFilters.some((sql) => sql.includes("task_type"))).toBe(false);
  });

  it("คู่ที่ไม่มีงานเลย → byType 0 ทุกช่อง (ไม่ใช่ค่าว่าง/หายไป)", async () => {
    const { service } = makeService(periods, deductions); // ไม่ส่ง typeCounts
    const counts = await service.usageCounts([100]);

    expect(counts[0].byType).toEqual(NO_TYPES);
  });
});

/* ---------- listedRows — รายการที่โชว์ในป๊อปอัพ (ทุกประเภท คนละชุดกับ MA) ---------- */

describe("MaUsageService — ป๊อปอัพโชว์งานทุกประเภท แต่ตัวเลข MA ไม่เปลี่ยน", () => {
  const periods = [period({ id: 100, createdAt: "2026-01-01T00:00:00Z" })];
  const maWork: DeductionFixture[] = [
    { id: 1, appId: 7, companyId: 3, seconds: 5 * HOUR, at: "2026-03-01T00:00:00Z" },
  ];
  const listed: ListedFixture[] = [
    { id: 11, appId: 7, companyId: 3, at: "2026-03-02T00:00:00Z" },
    { id: 12, appId: 7, companyId: 3, at: "2026-05-24T00:00:00Z", taskType: "requirement" },
    { id: 13, appId: 7, companyId: 3, at: "2026-05-01T00:00:00Z", taskType: null },
    // คู่อื่น / ยังไม่เสร็จ / ไม่ได้กรอกเวลา → ต้องถูกตัดทั้งหมด
    { id: 14, appId: 7, companyId: 9, at: "2026-03-01T00:00:00Z" },
    { id: 15, appId: 7, companyId: 3, at: "2026-04-01T00:00:00Z", statusId: 3 },
    { id: 16, appId: 7, companyId: 3, at: "2026-04-02T00:00:00Z", hours: 0 },
  ];

  it("โชว์บั๊ก/Requirement/ไม่ระบุ รวม MA แต่ count/use ของ MA เหมือนเดิม", async () => {
    const { service } = makeService(periods, maWork, [], listed);
    const result = await service.periodUsage(7, 100);

    expect(result.count).toBe(1);
    expect(result.issues.map((i) => i.id)).toEqual([1]);
    expect(result.periodUsedHours).toBe(5);
    expect(result.pairUsedHours).toBe(5);

    expect(result.listedCount).toBe(3);
    expect(result.listedIssues.map((i) => i.id).sort()).toEqual([11, 12, 13]);
    expect(result.listedIssues.find((i) => i.id === 12)?.taskType).toBe("requirement");
    expect(result.listedIssues.find((i) => i.id === 13)?.taskType).toBeNull();
  });

  it("usageCounts — listedCount เป็นของรายการ ไม่กระทบ count/periodUsedHours", async () => {
    const { service } = makeService(periods, maWork, [], listed);
    const [entry] = await service.usageCounts([100]);

    expect(entry.count).toBe(1);
    expect(entry.periodUsedHours).toBe(5);
    expect(entry.listedCount).toBe(3);
  });

  it("ผูกเข้ารอบด้วย actual_fix_at เหมือน MA (งานหลังต่ออายุไปรอบใหม่)", async () => {
    const twoPeriods = [
      period({ id: 100, createdAt: "2026-01-01T00:00:00Z" }),
      period({ id: 200, createdAt: "2026-06-01T00:00:00Z", maHours: 80 }),
    ];
    const more = [
      ...listed,
      { id: 17, appId: 7, companyId: 3, at: "2026-07-01T00:00:00Z" },
    ];
    const { service } = makeService(twoPeriods, maWork, [], more);

    const r1 = await service.periodUsage(7, 100);
    const r2 = await service.periodUsage(7, 200);
    expect(r1.listedIssues.map((i) => i.id).sort()).toEqual([11, 12, 13]);
    expect(r2.listedIssues.map((i) => i.id)).toEqual([17]);
    expect(r1.listedCount + r2.listedCount).toBe(4);
  });
});

/* ---------- งานหลังหมดอายุ — โชว์เป็น "รายการช่วงหมดอายุ" ไม่ตัด MA ---------- */

describe("MaUsageService — รายการช่วงหมดอายุ (ไม่กระทบ MA)", () => {
  const expired = period({
    id: 400,
    createdAt: "2026-01-01T00:00:00Z",
    expiresAt: "2026-11-11",
  });
  /** 21 = หลังหมดอายุ (บั๊ก) · 22 = ก่อนหมดอายุ (MA) */
  const listed: ListedFixture[] = [
    { id: 21, appId: 7, companyId: 3, at: "2026-11-24T10:00:00Z", taskType: "bug" },
    { id: 22, appId: 7, companyId: 3, at: "2026-11-05T10:00:00Z", taskType: "ma" },
  ];

  it("แยกงานหลังหมดอายุออกจาก listedIssues — count/ชั่วโมง MA เหมือนเดิม", async () => {
    const { service } = makeService([expired], [], [], listed);
    const result = await service.periodUsage(7, 400);

    expect(result.listedCount).toBe(1);
    expect(result.listedIssues.map((i) => i.id)).toEqual([22]);
    expect(result.afterExpiryCount).toBe(1);
    expect(result.afterExpiryIssues.map((i) => i.id)).toEqual([21]);
    expect(result.afterExpiryIssues[0].afterExpiry).toBe(true);
    expect(result.listedIssues[0].afterExpiry).toBe(false);

    // สูตร MA ไม่ถูกแตะ — งานบั๊กหลังหมดอายุไม่มีทางเข้า count/periodUsedHours
    expect(result.count).toBe(0);
    expect(result.periodUsedHours).toBe(0);
    expect(result.pairUsedHours).toBe(0);

    const [count] = await service.usageCounts([400]);
    expect(count.afterExpiryCount).toBe(1);
    expect(count.count).toBe(0);
  });

  it("มีรอบใหม่แล้ว → งานช่วงว่างยังอยู่รอบเดิม ไม่ทำเป็นรายการหมดอายุซ้ำ", async () => {
    const renewed = period({
      id: 500,
      createdAt: "2026-11-20T00:00:00Z",
      expiresAt: "2027-11-20",
    });
    const { service } = makeService([expired, renewed], [], [], listed);
    const [oldCount, newCount] = await service.usageCounts([400, 500]);

    expect(oldCount.afterExpiryCount).toBe(0); // ไม่ใช่รอบล่าสุดของคู่
    expect(newCount.afterExpiryCount).toBe(0); // ยังไม่หมดอายุ

    const oldUsage = await service.periodUsage(7, 400);
    const newUsage = await service.periodUsage(7, 500);
    expect(oldUsage.afterExpiryCount).toBe(0);
    expect(newUsage.afterExpiryCount).toBe(0);
    expect(newUsage.listedIssues.map((i) => i.id)).toContain(21);
  });
});

