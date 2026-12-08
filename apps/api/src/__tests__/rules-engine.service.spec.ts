import { RulesEngineService, type EngineTrigger } from "../modules/rules/rules-engine.service";
import { todayIso } from "../common/dates";

/**
 * The engine is the one piece that silently changes data on behalf of a user,
 * so these tests pin down its contract: it applies the right action, it never
 * breaks the request that triggered it, it never re-enters itself and it
 * renders the Thai message tokens the wizard offers.
 *
 * Everything runs against stub repositories — no database, no Nest testing
 * module — so the suite stays safe to run while `npm run dev` is up.
 */

interface Stub {
  find: jest.Mock;
  findOne: jest.Mock;
  save: jest.Mock;
  create: jest.Mock;
  update: jest.Mock;
  delete: jest.Mock;
}

function repo(overrides: Partial<Stub> = {}): Stub {
  return {
    find: jest.fn().mockResolvedValue([]),
    findOne: jest.fn().mockResolvedValue(null),
    save: jest.fn(async (value: unknown) => value),
    create: jest.fn((value: unknown) => value),
    update: jest.fn().mockResolvedValue({ affected: 1 }),
    delete: jest.fn().mockResolvedValue({ affected: 0 }),
    ...overrides,
  };
}

type EngineArgs = ConstructorParameters<typeof RulesEngineService>;

/** Builds the engine with one stub per injected repository, in injection order. */
function makeEngine() {
  const rules = repo();
  const issues = repo();
  const comments = repo();
  const users = repo();
  const labels = repo();
  const positions = repo();
  const statuses = repo();
  const priorities = repo();
  const categories = repo();
  const activityLogs = repo();
  const workSessions = repo();
  const appCompanies = repo();
  const repos = [
    rules,
    issues,
    comments,
    users,
    labels,
    positions,
    statuses,
    priorities,
    categories,
    activityLogs,
    workSessions,
    appCompanies,
  ];
  // rule-driven moves/assigns notify through the shared recipient policy
  const notifications = {
    notifyIssueEvent: jest.fn().mockResolvedValue(undefined),
    notifyStatusChange: jest.fn().mockResolvedValue(undefined),
    notifyAssignmentChange: jest.fn().mockResolvedValue(undefined),
  };
  const engine = new RulesEngineService(
    ...( [...repos, notifications] as unknown as EngineArgs ),
  );
  return {
    engine,
    rules,
    issues,
    comments,
    users,
    labels,
    statuses,
    activityLogs,
    workSessions,
    appCompanies,
    notifications,
  };
}

function rule(overrides: Record<string, unknown> = {}) {
  return {
    id: 1,
    name: "Auto lock",
    triggerKey: "issue.moved",
    actionKey: "issue.lock",
    actionConfig: {},
    conditions: [],
    isActive: true,
    stopOnError: false,
    createdBy: 1,
    ...overrides,
  };
}

const MOVED: EngineTrigger = "issue.moved";

describe("RulesEngineService.evaluate", () => {
  it("runs the action when conditions pass", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.set_priority", actionConfig: { priority: 3 } }),
    ]);

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5 });

    expect(issues.update).toHaveBeenCalledWith(42, { priorityId: 3 });
  });

  it("runs nothing when a condition does not pass", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ conditions: [{ field: "to_status", operator: "=", value: "9", position: 0 }] }),
    ]);

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5 });

    expect(issues.update).not.toHaveBeenCalled();
  });

  it("ANDs several conditions and understands list operators", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.unassign",
        conditions: [
          { field: "to_status", operator: "in", value: "5, 6", position: 0 },
          { field: "actor_role", operator: "=", value: "admin", position: 1 },
        ],
      }),
    ]);

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5, actorRole: "admin" });
    expect(issues.update).toHaveBeenCalledWith(42, { programmerId: null });

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5, actorRole: "customer" });
    expect(issues.update).toHaveBeenCalledTimes(1); // the second round did nothing
  });

  it("skips an action the engine cannot run yet", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.set_time" })]);

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(issues.update).not.toHaveBeenCalled();
  });

  it("skips when the context carries no issue", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule()]);

    await engine.evaluate(MOVED, {});

    expect(issues.update).not.toHaveBeenCalled();
  });

  it("does not reject the caller when an action fails", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule()]);
    issues.update.mockRejectedValue(new Error("deadlock detected"));

    await expect(engine.evaluate(MOVED, { issueId: 42 })).resolves.toBeUndefined();
    expect(issues.update).toHaveBeenCalled();
  });

  it("stops after a failure when the rule asks for it", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ id: 1, stopOnError: true }),
      rule({ id: 2, actionKey: "issue.unlock" }),
    ]);
    issues.update.mockRejectedValue(new Error("boom"));

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(issues.update).toHaveBeenCalledTimes(1); // the second rule never ran
  });

  it("keeps evaluating the other rules after a failure without stopOnError", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ id: 1, actionKey: "issue.set_priority", actionConfig: { priority: 1 } }),
      rule({ id: 2, actionKey: "issue.unlock" }),
    ]);
    issues.update.mockRejectedValueOnce(new Error("boom"));

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(issues.update).toHaveBeenCalledTimes(2);
    // unlock clears the per-card flag and grants the one-shot release
    expect(issues.update).toHaveBeenLastCalledWith(42, { isLocked: false, lockExempted: true });
  });

  it("ignores a nested evaluation fired from inside an action", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.unlock" })]);
    issues.update.mockImplementation(async () => {
      // an action must not trigger another round of rules
      void engine.evaluate("issue.created", { issueId: 42 });
      return { affected: 1 };
    });

    await engine.evaluate(MOVED, { issueId: 42 });
    await new Promise((resolve) => setImmediate(resolve));

    expect(rules.find).toHaveBeenCalledTimes(1);
  });

  it("swallows a repository error instead of breaking the request", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockRejectedValue(new Error("connection refused"));

    await expect(engine.evaluate(MOVED, { issueId: 42 })).resolves.toBeUndefined();
  });

  it("queries only active rules for the trigger that fired", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([]);

    await engine.evaluate("issue.created", { issueId: 1 });

    expect(rules.find).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { triggerKey: "issue.created", isActive: true },
      }),
    );
  });

  describe("analysis / resolution actions", () => {
    it("opens the analysis field as soon as the rule fires", async () => {
      const { engine, rules, issues } = makeEngine();
      rules.find.mockResolvedValue([rule({ actionKey: "issue.open_analysis" })]);

      await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5 });

      expect(issues.update).toHaveBeenCalledWith(42, { isAnalysisOpen: true });
      expect(issues.update).not.toHaveBeenCalledWith(42, { isResolutionOpen: true });
    });

    it("opens the resolution field as soon as the rule fires", async () => {
      const { engine, rules, issues } = makeEngine();
      rules.find.mockResolvedValue([rule({ actionKey: "issue.open_resolution" })]);

      await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5 });

      expect(issues.update).toHaveBeenCalledWith(42, { isResolutionOpen: true });
      expect(issues.update).not.toHaveBeenCalledWith(42, { isAnalysisOpen: true });
    });

    it("lets the trigger conditions gate the status (not the action config)", async () => {
      const { engine, rules, issues } = makeEngine();
      // the rule only fires when the card moves to status 5 — the action has
      // no status of its own to check
      rules.find.mockResolvedValue([
        rule({
          actionKey: "issue.open_analysis",
          conditions: [{ field: "to_status", operator: "=", value: "5", position: 0 }],
        }),
      ]);

      await engine.evaluate(MOVED, { issueId: 42, toStatusId: 9 });

      expect(issues.update).not.toHaveBeenCalled();

      await engine.evaluate(MOVED, { issueId: 42, toStatusId: 5 });

      expect(issues.update).toHaveBeenCalledWith(42, { isAnalysisOpen: true });
    });
  });

  describe("auto-comment rendering", () => {
    function setupCommentRule(text: string) {
      const ctx = makeEngine();
      ctx.rules.find.mockResolvedValue([
        rule({ actionKey: "issue.comment", actionConfig: { text } }),
      ]);
      ctx.issues.findOne.mockResolvedValue({ id: 42, title: "เข้าสู่ระบบไม่ได้" });
      ctx.users.findOne.mockResolvedValue({ id: 7, name: "สมชาย", role: { name: "admin" } });
      ctx.statuses.findOne.mockResolvedValue({ id: 5, name: "กำลังตรวจสอบ" });
      return ctx;
    }

    it("substitutes the Thai tokens the wizard offers and keeps unknown ones", async () => {
      const { engine, comments, activityLogs } = setupCommentRule(
        "การ์ด {ชื่อการ์ด} โดย {ผู้กระทำ} → {สถานะใหม่} [{ไม่มีจริง}]",
      );

      await engine.evaluate(MOVED, { issueId: 42, actorId: 7, toStatusId: 5 });

      expect(comments.save).toHaveBeenCalledWith(
        expect.objectContaining({
          issueId: 42,
          userId: 7,
          comment: "การ์ด เข้าสู่ระบบไม่ได้ โดย สมชาย → กำลังตรวจสอบ [{ไม่มีจริง}]",
        }),
      );
      expect(activityLogs.save).toHaveBeenCalledWith(
        expect.objectContaining({ action: "comment.created", entityId: 42 }),
      );
    });

    it("renders a token blank when its value is unknown", async () => {
      const { engine, comments } = setupCommentRule("จาก {สถานะเดิม} ไป {สถานะใหม่}");

      await engine.evaluate(MOVED, { issueId: 42, actorId: 7 });

      expect(comments.save).toHaveBeenCalledWith(
        expect.objectContaining({ comment: "จาก  ไป " }),
      );
    });

    it("skips when the rule has no message to post", async () => {
      const { engine, comments } = setupCommentRule("   ");

      await engine.evaluate(MOVED, { issueId: 42 });

      expect(comments.save).not.toHaveBeenCalled();
    });
  });
});

describe("time actions (rule-driven timer)", () => {
  it("starts a timer owned by the assignee", async () => {
    const { engine, rules, workSessions, issues, users } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.start" })]);
    workSessions.findOne.mockResolvedValue(null);
    issues.findOne.mockResolvedValue({ id: 42, programmerId: 7 });
    users.findOne.mockResolvedValue({ id: 7, name: "Dev" });

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(workSessions.create).toHaveBeenCalledWith(
      expect.objectContaining({ issueId: 42, programmerId: 7 }),
    );
    expect(workSessions.save).toHaveBeenCalledTimes(1);
  });

  it("never stacks a second session on a card that is already running", async () => {
    const { engine, rules, workSessions } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.start" })]);
    workSessions.findOne.mockResolvedValue({ id: 1, issueId: 42, endedAt: null });

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(workSessions.save).not.toHaveBeenCalled();
  });

  it("skips starting when no user can own the timer", async () => {
    const { engine, rules, workSessions, issues, users } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.start" })]);
    workSessions.findOne.mockResolvedValue(null);
    issues.findOne.mockResolvedValue({ id: 42, programmerId: null });
    users.findOne.mockResolvedValue(null); // nobody: no assignee, no actor, no author

    await engine.evaluate(MOVED, { issueId: 42, actorId: null });

    expect(workSessions.save).not.toHaveBeenCalled();
  });

  it("stops the open session and banks it into tracked_duration", async () => {
    const { engine, rules, workSessions, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.stop" })]);
    workSessions.findOne.mockResolvedValue({
      id: 5,
      issueId: 42,
      startedAt: new Date(Date.now() - 60_000),
      endedAt: null,
      duration: 0,
    });
    workSessions.find.mockResolvedValue([{ duration: 45 }]);

    await engine.evaluate(MOVED, { issueId: 42 });

    const saved = workSessions.save.mock.calls[0][0] as { endedAt: Date; duration: number };
    expect(saved.endedAt).toBeInstanceOf(Date);
    expect(saved.duration).toBeGreaterThanOrEqual(59);
    expect(issues.update).toHaveBeenCalledWith(42, { trackedDuration: 45 });
  });

  it("skips a stop when nothing is running", async () => {
    const { engine, rules, workSessions } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.stop" })]);
    workSessions.findOne.mockResolvedValue(null);

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(workSessions.save).not.toHaveBeenCalled();
  });

  it("resets by wiping every session and zeroing the total", async () => {
    const { engine, rules, workSessions, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.reset" })]);

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(workSessions.delete).toHaveBeenCalledWith({ issueId: 42 });
    expect(issues.update).toHaveBeenCalledWith(42, { trackedDuration: 0 });
  });

  it("opens the actual time entry and remembers it was ever granted", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.allow_time_entry" })]);

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(issues.update).toHaveBeenCalledWith(42, {
      timeEntryUnlocked: true,
      timeEntryEverGranted: true,
    });
  });

  it("orders one event as reset → stop → everything else → start", async () => {
    const { engine, rules, issues, workSessions, users } = makeEngine();
    // deliberately in "wrong" creation order — the engine must fix the sequence
    rules.find.mockResolvedValue([
      rule({ id: 1, actionKey: "work_session.start" }),
      rule({ id: 2, actionKey: "work_session.reset" }),
      rule({ id: 3, actionKey: "work_session.stop" }),
      rule({ id: 4, actionKey: "issue.lock" }),
    ]);

    // Track the real side effects in order: reset wipes sessions, stop closes
    // the one open session, lock flips isLocked, start opens a fresh session.
    const order: string[] = [];
    let openLookups = 0;
    workSessions.delete.mockImplementation(async () => {
      order.push("reset");
      return { affected: 1 };
    });
    workSessions.findOne.mockImplementation(async () => {
      // stop finds the still-open session; start (later) finds none
      openLookups += 1;
      return openLookups === 1
        ? { id: 9, issueId: 42, startedAt: new Date(), endedAt: null, duration: 0 }
        : null;
    });
    workSessions.save.mockImplementation(async (value: { endedAt?: Date }) => {
      order.push(value.endedAt ? "stop" : "start");
      return value;
    });
    issues.update.mockImplementation(async (_id: number, patch: Record<string, unknown>) => {
      if (patch && "isLocked" in patch) order.push("lock");
      return { affected: 1 };
    });
    // the start action needs an assignee it can hand the timer to
    issues.findOne.mockResolvedValue({ id: 42, programmerId: 7 });
    users.findOne.mockResolvedValue({ id: 7, name: "Dev" });

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(order).toEqual(["reset", "stop", "lock", "start"]);
  });
});

describe("startTimerApplies — which statuses the timer rules cover", () => {
  it("marks only the statuses an active start-timer rule targets", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "work_session.start",
        conditions: [{ field: "to_status", operator: "=", value: "3", position: 0 }],
      }),
    ]);

    const applies = await engine.startTimerApplies([3, 5, 7]);

    expect([...applies]).toEqual([3]);
  });

  it("treats a rule without a status condition as timing every status", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "work_session.start" })]);

    const applies = await engine.startTimerApplies([3, 5, null]);

    expect([...applies].sort((a, b) => a - b)).toEqual([3, 5]); // null never matches
  });

  it("understands list conditions and skips cards with no status", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "work_session.start",
        conditions: [{ field: "to_status", operator: "in", value: "2, 4", position: 0 }],
      }),
    ]);

    const applies = await engine.startTimerApplies([2, 4, 6, null]);

    expect([...applies].sort((a, b) => a - b)).toEqual([2, 4]);
  });

  it("returns nothing when no start-timer rule is active", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([]);

    const applies = await engine.startTimerApplies([3]);

    expect(applies.size).toBe(0);
  });
});

describe("statusGates — fields a rule opens without a new event", () => {
  it("marks the statuses an active open-analysis rule targets", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.open_analysis",
        conditions: [{ field: "to_status", operator: "=", value: "3", position: 0 }],
      }),
    ]);

    const gates = await engine.statusGates([2, 3, 7]);

    expect([...gates.analysis]).toEqual([3]); // card already in status 3 counts
    expect(gates.timer.size).toBe(0);
    expect(gates.resolution.size).toBe(0);
  });

  it("keeps the analysis, resolution and timer buckets apart", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        id: 1,
        actionKey: "issue.open_analysis",
        conditions: [{ field: "to_status", operator: "=", value: "3", position: 0 }],
      }),
      rule({
        id: 2,
        actionKey: "issue.open_resolution",
        conditions: [{ field: "to_status", operator: "=", value: "7", position: 0 }],
      }),
      rule({
        id: 3,
        actionKey: "work_session.start",
        conditions: [{ field: "to_status", operator: "=", value: "3", position: 0 }],
      }),
    ]);

    const gates = await engine.statusGates([3, 7]);

    expect([...gates.analysis]).toEqual([3]);
    expect([...gates.resolution]).toEqual([7]);
    expect([...gates.timer]).toEqual([3]);
  });

  it("covers every non-null status when the rule has no status condition", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.open_analysis" })]);

    const gates = await engine.statusGates([2, 4, null]);

    expect([...gates.analysis].sort((a, b) => a - b)).toEqual([2, 4]); // null never matches
  });

  it("ignores inactive rules and actions that gate no field", async () => {
    const { engine, rules } = makeEngine();
    const rows = [
      rule({
        id: 1,
        actionKey: "issue.open_analysis",
        isActive: false,
        conditions: [{ field: "to_status", operator: "=", value: "3", position: 0 }],
      }),
      rule({
        id: 2,
        actionKey: "issue.set_priority",
        conditions: [{ field: "to_status", operator: "=", value: "3", position: 0 }],
      }),
    ];
    // the repo honours `where: { isActive: true }` — emulate that in the stub
    rules.find.mockImplementation((options: { where?: { isActive?: boolean } }) =>
      Promise.resolve(
        rows.filter((r) => options?.where?.isActive == null || r.isActive === options.where.isActive),
      ),
    );

    const gates = await engine.statusGates([3]);

    expect(gates.analysis.size).toBe(0);
    expect(gates.timer.size).toBe(0);
    expect(gates.resolution.size).toBe(0);
    expect(gates.locked.size).toBe(0);
  });
});

describe("RulesEngineService.isStepOnlyMoveActive — the drag guard switch", () => {
  it("is off with no rule, on while an active step-only rule exists", async () => {
    const { engine, rules } = makeEngine();

    expect(await engine.isStepOnlyMoveActive()).toBe(false);

    rules.findOne.mockResolvedValue({ id: 7, actionKey: "issue.move_step_only", isActive: true });
    expect(await engine.isStepOnlyMoveActive()).toBe(true);
    // a paused rule never reaches the lookup: the filter carries `isActive`
    expect(rules.findOne).toHaveBeenCalledWith({
      where: { actionKey: "issue.move_step_only", isActive: true },
    });
  });

  it("fails open when the lookup breaks, so a hiccup never wedges the board", async () => {
    const { engine, rules } = makeEngine();
    rules.findOne.mockRejectedValue(new Error("connection lost"));

    expect(await engine.isStepOnlyMoveActive()).toBe(false);
  });
});

describe("RulesEngineService.taskTypeGateStatuses — the type-before-move gate", () => {
  it("collects the status picked in step ①, ignoring an older action param", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.require_task_type",
        conditions: [{ field: "to_status", operator: "=", value: "1" }],
        actionConfig: { status: 99 }, // legacy value must not win over step ①
      }),
      rule({
        id: 2,
        actionKey: "issue.require_task_type",
        conditions: [{ field: "from_status", operator: "=", value: "3" }],
      }),
    ]);

    const gated = await engine.taskTypeGateStatuses();

    expect([...gated].sort()).toEqual([1, 3]);
    expect(rules.find).toHaveBeenCalledWith({
      where: { actionKey: "issue.require_task_type", isActive: true },
    });
  });

  it("still gates the seeded rule that only has actionConfig.status", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.require_task_type", actionConfig: { status: 1 } }),
    ]);

    expect([...(await engine.taskTypeGateStatuses())]).toEqual([1]);
  });

  it("treats a rule with no usable status as a GLOBAL gate (all columns), not as 'no rule'", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.require_task_type", actionConfig: {} }),
      rule({
        id: 2,
        actionKey: "issue.require_task_type",
        conditions: [{ field: "to_status", operator: "=", value: "abc" }],
      }),
      rule({ id: 3, actionKey: "issue.require_task_type", actionConfig: { status: 0 } }),
    ]);

    // no specific status id to name, but the rule IS active → gate everywhere
    expect((await engine.taskTypeGateStatuses()).size).toBe(0);
    expect(await engine.taskTypeRequiredAll()).toBe(true);
  });

  it("fails open when the lookup breaks, so a hiccup never freezes the cards", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockRejectedValue(new Error("connection lost"));

    expect((await engine.taskTypeGateStatuses()).size).toBe(0);
    expect(await engine.taskTypeRequiredAll()).toBe(false);
  });

  it("returns no global gate when the active rule names a specific status", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.require_task_type", actionConfig: { status: 1 } }),
    ]);

    expect(await engine.taskTypeRequiredAll()).toBe(false);
    expect([...(await engine.taskTypeGateStatuses())]).toEqual([1]);
  });
});

describe("RulesEngineService.customerDeleteStatuses — the permanent-delete switch", () => {
  /** The lookup now makes two queries — reply to each with its own action key. */
  function mockRulesFor(rules: Stub, list: Array<Record<string, unknown>>) {
    rules.find.mockImplementation(
      (opts: { where?: { actionKey?: string; triggerKey?: string } }) =>
        Promise.resolve(
          list.filter(
            (r) =>
              r.actionKey === opts?.where?.actionKey &&
              (opts?.where?.triggerKey == null || r.triggerKey === opts.where.triggerKey),
          ),
        ),
    );
  }

  it("reads the status from step ①'s condition, not from an old action param", async () => {
    const { engine, rules } = makeEngine();
    mockRulesFor(rules, [
      rule({
        actionKey: "issue.customer_delete_status",
        conditions: [{ field: "to_status", operator: "=", value: "1" }],
        // a rule saved before the dropdown was removed would still carry this
        actionConfig: { status: 99 },
      }),
      rule({
        id: 2,
        actionKey: "issue.customer_delete_status",
        conditions: [{ field: "from_status", operator: "=", value: "7" }],
      }),
      rule({
        id: 3,
        actionKey: "issue.customer_delete_status",
        conditions: [{ field: "actor_role", operator: "=", value: "admin" }],
      }),
    ]);

    expect((await engine.customerDeleteStatuses()).sort()).toEqual([1, 7]);
    expect(rules.find).toHaveBeenCalledWith({
      where: { actionKey: "issue.customer_delete_status", isActive: true },
    });
  });

  it("skips a garbage/missing status in the condition instead of allowing any card", async () => {
    const { engine, rules } = makeEngine();
    mockRulesFor(rules, [
      rule({
        actionKey: "issue.customer_delete_status",
        conditions: [{ field: "to_status", operator: "=", value: "abc" }],
      }),
      rule({ id: 2, actionKey: "issue.customer_delete_status" }),
    ]);

    expect(await engine.customerDeleteStatuses()).toEqual([]);
  });

  it("falls back to the new-card landing rule's targetStatus", async () => {
    const { engine, rules, statuses } = makeEngine();
    mockRulesFor(rules, [
      rule({
        id: 166,
        triggerKey: "issue.created",
        actionKey: "issue.move_status",
        templateKey: "created_any",
        actionConfig: { targetStatus: "1" },
      }),
    ]);
    statuses.findOne.mockImplementation(({ where }: { where: { id: number } }) =>
      Promise.resolve(where.id === 1 ? { id: 1, name: "รอรับเรื่อง" } : null),
    );

    expect(await engine.customerDeleteStatuses()).toEqual([1]);
    expect(rules.find).toHaveBeenCalledWith({
      where: { actionKey: "issue.move_status", triggerKey: "issue.created", isActive: true },
    });
  });

  it("drops a landing status that was deleted (and a garbage target)", async () => {
    const { engine, rules, statuses } = makeEngine();
    // every findOne returns null — the target no longer exists in issue_statuses
    mockRulesFor(rules, [
      rule({
        id: 166,
        triggerKey: "issue.created",
        actionKey: "issue.move_status",
        actionConfig: { targetStatus: "1" },
      }),
      rule({
        id: 167,
        triggerKey: "issue.created",
        actionKey: "issue.move_status",
        actionConfig: { targetStatus: "abc" },
      }),
    ]);

    expect(await engine.customerDeleteStatuses()).toEqual([]);
    expect(statuses.findOne).toHaveBeenCalledTimes(1);
    expect(statuses.findOne).toHaveBeenCalledWith({ where: { id: 1 } });
  });

  it("ignores a move-status rule that is not the new-card landing rule", async () => {
    const { engine, rules, statuses } = makeEngine();
    mockRulesFor(rules, [
      rule({
        triggerKey: "issue.moved",
        actionKey: "issue.move_status",
        actionConfig: { targetStatus: "4" },
      }),
    ]);

    expect(await engine.customerDeleteStatuses()).toEqual([]);
    expect(statuses.findOne).not.toHaveBeenCalled();
  });

  it("keeps the explicit delete rule as the override", async () => {
    const { engine, rules } = makeEngine();
    mockRulesFor(rules, [
      rule({
        actionKey: "issue.customer_delete_status",
        conditions: [{ field: "to_status", operator: "=", value: "2" }],
      }),
      rule({
        id: 166,
        triggerKey: "issue.created",
        actionKey: "issue.move_status",
        actionConfig: { targetStatus: "1" },
      }),
    ]);

    expect(await engine.customerDeleteStatuses()).toEqual([2]);
  });

  it("fails open (empty list → entry-column fallback) when the lookup breaks", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockRejectedValue(new Error("connection lost"));

    expect(await engine.customerDeleteStatuses()).toEqual([]);
  });

  it("fails open when only the landing-rule lookup breaks", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockImplementation((opts: { where: { actionKey: string } }) =>
      opts.where.actionKey === "issue.customer_delete_status"
        ? Promise.resolve([])
        : Promise.reject(new Error("connection lost")),
    );

    expect(await engine.customerDeleteStatuses()).toEqual([]);
  });
});

describe("RulesEngineService.customerEditStatuses — the separate customer-edit switch", () => {
  it("reads the edit status from its own active rule, independent of the delete switch", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockImplementation(
      (opts: { where?: { actionKey?: string; triggerKey?: string } }) =>
        Promise.resolve(
          (opts.where?.actionKey === "issue.customer_edit_status"
            ? [
                rule({
                  actionKey: "issue.customer_edit_status",
                  conditions: [{ field: "to_status", operator: "=", value: "7" }],
                }),
              ]
            : []
          ).filter(
            (r) =>
              opts.where?.triggerKey == null || r.triggerKey === opts.where.triggerKey,
          ),
        ),
    );

    expect(await engine.customerEditStatuses()).toEqual([7]);
    expect(rules.find).toHaveBeenCalledWith({
      where: { actionKey: "issue.customer_edit_status", isActive: true },
    });
  });

  it("falls back to the landing rule when the edit switch is paused", async () => {
    const { engine, rules, statuses } = makeEngine();
    rules.find.mockImplementation(
      (opts: { where?: { actionKey?: string; triggerKey?: string } }) => {
        if (opts.where?.actionKey === "issue.customer_edit_status") return Promise.resolve([]);
        if (opts.where?.actionKey === "issue.move_status") {
          return Promise.resolve([
            rule({
              actionKey: "issue.move_status",
              triggerKey: "issue.created",
              actionConfig: { targetStatus: 1 },
            }),
          ]);
        }
        return Promise.resolve([]);
      },
    );
    statuses.findOne.mockResolvedValue({ id: 1 });

    expect(await engine.customerEditStatuses()).toEqual([1]);
  });
});

describe("RulesEngineService.statusGates — the taskType set (field lock)", () => {
  it("collects the step ① status, unfiltered by the asked statuses", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.require_task_type",
        conditions: [{ field: "to_status", operator: "=", value: "4" }],
      }),
    ]);

    // asked only about status 2 — status 4 must still show, so an empty set
    // keeps meaning "no rule" and a rule elsewhere still locks the field
    const gates = await engine.statusGates([2]);

    expect([...gates.taskType]).toEqual([4]);
  });

  it("marks a status-less rule as GLOBAL (every column gated) instead of skipping it", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.require_task_type", actionConfig: {} }),
      rule({
        id: 2,
        actionKey: "issue.require_task_type",
        conditions: [{ field: "to_status", operator: "=", value: "abc" }],
      }),
    ]);

    const gates = await engine.statusGates([1]);

    expect(gates.taskType.size).toBe(0);
    expect(gates.taskTypeGlobal).toBe(true);
  });

  it("leaves the set empty while no rule is active (fail open for canEditTaskType)", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.lock" })]);

    const gates = await engine.statusGates([1]);

    expect(gates.taskType.size).toBe(0);
  });
});

describe("RulesEngineService.statusGates — the locked set (status locks)", () => {
  it("locks only the statuses a lock rule names", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.lock",
        conditions: [{ field: "to_status", operator: "=", value: "4", position: 0 }],
      }),
    ]);

    const gates = await engine.statusGates([2, 4, 6]);

    expect([...gates.locked]).toEqual([4]);
  });

  it("never freezes every column for a condition-less lock rule (per-card only)", async () => {
    // "created → lock this card" writes the per-card flag when it fires; it
    // must not read back as "all statuses are locked"
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.lock" })]);

    const gates = await engine.statusGates([2, 4]);

    expect(gates.locked.size).toBe(0);
  });

  it("frees every status the moment the lock rule is paused", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([]);

    const gates = await engine.statusGates([4]);

    expect(gates.locked.size).toBe(0);
  });
});

describe("RulesEngineService.runAction — lock and unlock", () => {
  it("writes no per-card flag for a status-named lock rule (the gate does it)", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.lock",
        conditions: [{ field: "to_status", operator: "=", value: "4", position: 0 }],
      }),
    ]);

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 4 });

    expect(issues.update).not.toHaveBeenCalled();
  });

  it("still writes the per-card flag for a condition-less lock rule", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.lock" })]);

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 4 });

    expect(issues.update).toHaveBeenCalledWith(42, { isLocked: true });
  });

  it("unlock clears the flag and grants the one-shot release", async () => {
    const { engine, rules, issues } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.unlock" })]);

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 4 });

    expect(issues.update).toHaveBeenCalledWith(42, { isLocked: false, lockExempted: true });
  });
});

/**
 * A rule that moves/assigns a card used to write silently — a card finished
 * by automation never reached the customer. These actions now go through the
 * SAME recipient policy as the manual endpoints (notifyStatusChange /
 * notifyAssignmentChange on NotificationsService).
 */
describe("RulesEngineService.runAction — rule-driven notifications", () => {
  it("move_status notifies through the shared policy with the target status", async () => {
    const { engine, rules, issues, statuses, notifications } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.move_status", actionConfig: { targetStatus: 4 } }),
    ]);
    statuses.findOne.mockResolvedValue({ id: 4, name: "เสร็จสิ้น" });
    issues.findOne.mockResolvedValue({
      id: 42,
      statusId: 3,
      title: "POS error",
      programmerId: 7,
      customerId: 9,
    });

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 3, actorId: 1 });

    expect(issues.update).toHaveBeenCalledWith(42, {
      statusId: 4,
      statusChangedAt: expect.any(Date),
      staleNotifiedAt: null,
      timeEntryUnlocked: false,
    });
    expect(notifications.notifyStatusChange).toHaveBeenCalledWith(
      expect.objectContaining({
        issue: expect.objectContaining({ id: 42 }),
        statusId: 4,
        actor: { actorId: 1 },
      }),
    );
  });

  it("move_status stays silent when the card already sits in the target column", async () => {
    const { engine, rules, issues, statuses, notifications } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.move_status", actionConfig: { targetStatus: 4 } }),
    ]);
    statuses.findOne.mockResolvedValue({ id: 4, name: "เสร็จสิ้น" });
    issues.findOne.mockResolvedValue({ id: 42, statusId: 4, title: "already done" });

    await engine.evaluate(MOVED, { issueId: 42, toStatusId: 3 });

    expect(issues.update).toHaveBeenCalledWith(42, { statusId: 4 });
    expect(notifications.notifyStatusChange).not.toHaveBeenCalled();
  });

  it("assign notifies the shared policy with the previous assignee", async () => {
    const { engine, rules, issues, users, notifications } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.assign", actionConfig: { position: 2 } }),
    ]);
    users.findOne.mockResolvedValue({ id: 7, name: "Ploy", positionId: 2 });
    issues.findOne.mockResolvedValue({
      id: 42,
      title: "POS error",
      programmerId: 3,
      customerId: 9,
    });

    await engine.evaluate(MOVED, { issueId: 42, actorId: 1 });

    expect(issues.update).toHaveBeenCalledWith(42, { programmerId: 7 });
    expect(notifications.notifyAssignmentChange).toHaveBeenCalledWith(
      expect.objectContaining({ assigneeId: 7, previousAssigneeId: 3, actor: { actorId: 1 } }),
    );
  });

  it("unassign tells the previous assignee's removal through the shared policy", async () => {
    const { engine, rules, issues, notifications } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.unassign" })]);
    issues.findOne.mockResolvedValue({ id: 42, title: "POS error", programmerId: 3 });

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(issues.update).toHaveBeenCalledWith(42, { programmerId: null });
    expect(notifications.notifyAssignmentChange).toHaveBeenCalledWith(
      expect.objectContaining({ assigneeId: null, previousAssigneeId: 3 }),
    );
  });

  it("keeps working (and writing) when the issue row is gone — no notification", async () => {
    const { engine, rules, issues, notifications } = makeEngine();
    rules.find.mockResolvedValue([rule({ actionKey: "issue.unassign" })]);
    issues.findOne.mockResolvedValue(null);

    await engine.evaluate(MOVED, { issueId: 42 });

    expect(issues.update).toHaveBeenCalledWith(42, { programmerId: null });
    expect(notifications.notifyAssignmentChange).not.toHaveBeenCalled();
  });
});

describe("RulesEngineService.isUnlockRuleActive — the unlock button switch", () => {
  it("is off with no rule, on while an active unlock rule exists", async () => {
    const { engine, rules } = makeEngine();

    expect(await engine.isUnlockRuleActive()).toBe(false);

    rules.findOne.mockResolvedValue({ id: 8, actionKey: "issue.unlock", isActive: true });
    expect(await engine.isUnlockRuleActive()).toBe(true);
    expect(rules.findOne).toHaveBeenCalledWith({
      where: { actionKey: "issue.unlock", isActive: true },
    });
  });

  it("fails closed when the lookup breaks — no unlock offered without a rule", async () => {
    const { engine, rules } = makeEngine();
    rules.findOne.mockRejectedValue(new Error("connection lost"));

    expect(await engine.isUnlockRuleActive()).toBe(false);
  });
});

describe("RulesEngineService.staleRules — the board's stale policy", () => {
  it("returns each active rule as a {statusId, days} pair (fractional days floor)", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.notify_stale",
        conditions: [
          { field: "status", operator: "=", value: "4", position: 0 },
          { field: "days", operator: "=", value: "7", position: 1 },
        ],
      }),
      rule({
        id: 2,
        name: "REVIEW ค้าง 3 วัน",
        actionKey: "issue.notify_stale",
        conditions: [
          { field: "status", operator: "=", value: "7", position: 0 },
          { field: "days", operator: "=", value: "3.9", position: 1 },
        ],
      }),
    ]);

    expect(await engine.staleRules()).toEqual([
      { statusId: 4, days: 7 },
      { statusId: 7, days: 3 },
    ]);
    expect(rules.find).toHaveBeenCalledWith({
      where: { actionKey: "issue.notify_stale", isActive: true },
    });
  });

  it("skips rules whose sentence is missing a status or a usable day count", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.notify_stale", conditions: [] }),
      rule({
        actionKey: "issue.notify_stale",
        conditions: [
          { field: "status", operator: "=", value: "4", position: 0 },
          { field: "days", operator: "=", value: "soon", position: 1 },
        ],
      }),
      rule({
        actionKey: "issue.notify_stale",
        conditions: [
          { field: "status", operator: "=", value: "0", position: 0 },
          { field: "days", operator: "=", value: "0", position: 1 },
        ],
      }),
    ]);

    expect(await engine.staleRules()).toEqual([]);
  });

  it("fails open when the rules cannot be read — nothing happens", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockRejectedValue(new Error("connection lost"));

    expect(await engine.staleRules()).toEqual([]);
  });
});

describe("RulesEngineService.hideStaleRules — the board's hide policy", () => {
  it("reads only the hide rules, as {statusId, days} pairs", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({
        actionKey: "issue.hide_from_board",
        conditions: [
          { field: "status", operator: "=", value: "4", position: 0 },
          { field: "days", operator: "=", value: "10", position: 1 },
        ],
      }),
    ]);

    expect(await engine.hideStaleRules()).toEqual([{ statusId: 4, days: 10 }]);
    // same shape as the border policy but a different action key — the
    // notify rules must never leak into the hide filter and vice versa
    expect(rules.find).toHaveBeenCalledWith({
      where: { actionKey: "issue.hide_from_board", isActive: true },
    });
  });

  it("skips rules without a status or a usable day count", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockResolvedValue([
      rule({ actionKey: "issue.hide_from_board", conditions: [] }),
      rule({
        actionKey: "issue.hide_from_board",
        conditions: [
          { field: "status", operator: "=", value: "4", position: 0 },
          { field: "days", operator: "=", value: "none", position: 1 },
        ],
      }),
    ]);

    expect(await engine.hideStaleRules()).toEqual([]);
  });

  it("fails open — an unreadable rules table hides nothing", async () => {
    const { engine, rules } = makeEngine();
    rules.find.mockRejectedValue(new Error("connection lost"));

    expect(await engine.hideStaleRules()).toEqual([]);
  });
});

describe("RulesEngineService.maDepletedLabel — the label comes from the rule, not code", () => {
  it("reads the label named by the ACTIVE ma.depleted → add_label rule", async () => {
    const { engine, rules, labels } = makeEngine();
    rules.findOne.mockResolvedValue(
      rule({
        triggerKey: "ma.depleted",
        actionKey: "issue.add_label",
        actionConfig: { label: 9 },
      }),
    );
    labels.findOne.mockResolvedValue({ id: 9, name: "MA หมดอายุ", color: "red" });

    expect(await engine.maDepletedLabel()).toEqual({ id: 9, name: "MA หมดอายุ", color: "red" });
    expect(rules.findOne).toHaveBeenCalledWith({
      where: { triggerKey: "ma.depleted", actionKey: "issue.add_label", isActive: true },
      order: { id: "ASC" },
    });
    expect(labels.findOne).toHaveBeenCalledWith({ where: { id: 9 } });
  });

  it.each([
    ["no active rule", null, null],
    ["garbage label id", { actionConfig: { label: "x" } }, null],
    ["deleted label", { actionConfig: { label: 9 } }, "missing"],
  ])("fails open when there is %s", async (_name, ruleOverride, labelResult) => {
    const { engine, rules, labels } = makeEngine();
    rules.findOne.mockResolvedValue(ruleOverride ? rule(ruleOverride) : null);
    labels.findOne.mockResolvedValue(labelResult === "missing" ? null : { id: 9, name: "x" });

    expect(await engine.maDepletedLabel()).toBeNull();
  });

  it("fails open when the rules or labels lookup breaks", async () => {
    const { engine, rules, labels } = makeEngine();
    rules.findOne.mockRejectedValue(new Error("db down"));
    expect(await engine.maDepletedLabel()).toBeNull();

    rules.findOne.mockResolvedValue(rule({ actionConfig: { label: 9 } }));
    labels.findOne.mockRejectedValue(new Error("db down"));
    expect(await engine.maDepletedLabel()).toBeNull();
  });
});

describe("RulesEngineService.ensureMaDepletedLabels — the label becomes real on every card", () => {
  const labelEntity = { id: 9, name: "MA หมดอายุ", color: "red" };
  const pairRow = {
    id: 1,
    appId: 7,
    companyId: 3,
    maNotifiedAt: new Date("2026-11-30T01:00:00Z"),
    cancelledAt: null,
  };

  function ready() {
    const stubs = makeEngine();
    stubs.rules.findOne.mockResolvedValue(
      rule({ triggerKey: "ma.depleted", actionKey: "issue.add_label", actionConfig: { label: 9 } }),
    );
    stubs.labels.findOne.mockResolvedValue(labelEntity);
    stubs.appCompanies.find.mockResolvedValue([pairRow]);
    return stubs;
  }

  it("attaches the label to every LIVE card of the pair — relation + legacy label_id", async () => {
    const { engine, issues } = ready();
    const own = { id: 42, appId: 7, labelId: null, labels: [], customer: { companyId: 3 } };
    const otherCompany = { id: 43, appId: 7, labelId: null, labels: [], customer: { companyId: 99 } };
    issues.find.mockResolvedValue([own, otherCompany]);

    await engine.ensureMaDepletedLabels();

    expect(issues.save).toHaveBeenCalledTimes(1);
    expect(own).toMatchObject({ labelId: 9, labels: [labelEntity] });
    expect(otherCompany).toMatchObject({ labelId: null, labels: [] });
    expect(issues.find).toHaveBeenCalledWith({
      where: { appId: 7, deletedAt: expect.anything() },
      relations: ["labels", "customer"],
    });
  });

  it("is idempotent — a card that already has the label is not written again", async () => {
    const { engine, issues } = ready();
    issues.find.mockResolvedValue([
      { id: 42, appId: 7, labelId: 9, labels: [labelEntity], customer: { companyId: 3 } },
    ]);

    await engine.ensureMaDepletedLabels();

    expect(issues.save).not.toHaveBeenCalled();
  });

  it("does nothing without a depleted, non-cancelled pair and fails open on errors", async () => {
    const { engine, appCompanies, issues } = ready();
    appCompanies.find.mockResolvedValue([{ ...pairRow, maNotifiedAt: null }]);
    await engine.ensureMaDepletedLabels();
    expect(issues.save).not.toHaveBeenCalled();

    appCompanies.find.mockResolvedValue([{ ...pairRow, cancelledAt: new Date() }]);
    await engine.ensureMaDepletedLabels();
    expect(issues.save).not.toHaveBeenCalled();

    appCompanies.find.mockRejectedValue(new Error("db down"));
    await expect(engine.ensureMaDepletedLabels()).resolves.toBeUndefined();
  });
});

describe("MA labels — hours depleted vs contract expired are SEPARATE", () => {
  const labelEntity = { id: 9, name: "MA หมดอายุ", color: "red" };
  const inDays = (n: number): string => {
    const base = Date.parse(`${todayIso()}T00:00:00Z`) + n * 86_400_000;
    return new Date(base).toISOString().slice(0, 10);
  };

  function ready(triggerKey: "ma.depleted" | "ma.expired") {
    const stubs = makeEngine();
    stubs.rules.findOne.mockResolvedValue(
      rule({ triggerKey, actionKey: "issue.add_label", actionConfig: { label: 9 } }),
    );
    stubs.labels.findOne.mockResolvedValue(labelEntity);
    return stubs;
  }

  it("maExpiredLabel reads the ACTIVE ma.expired rule (not ma.depleted)", async () => {
    const { engine, rules } = ready("ma.expired");
    expect(await engine.maExpiredLabel()).toEqual(labelEntity);
    expect(rules.findOne).toHaveBeenCalledWith({
      where: { triggerKey: "ma.expired", actionKey: "issue.add_label", isActive: true },
      order: { id: "ASC" },
    });
  });

  it("a bug card loses the depleted label; clearing the task type puts it back", async () => {
    const { engine, issues, appCompanies } = ready("ma.depleted");
    appCompanies.find.mockResolvedValue([
      {
        id: 1,
        appId: 7,
        companyId: 3,
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    const card: {
      id: number;
      appId: number;
      labelId: number | null;
      labels: Array<typeof labelEntity>;
      customer: { companyId: number };
      taskType: string | null;
    } = {
      id: 42,
      appId: 7,
      labelId: 9,
      labels: [labelEntity],
      customer: { companyId: 3 },
      taskType: "bug",
    };
    issues.find.mockResolvedValue([card]);
    await engine.ensureMaDepletedLabels();
    expect(card).toMatchObject({ labels: [], labelId: null });

    card.taskType = null;
    await engine.ensureMaDepletedLabels();
    expect(card).toMatchObject({ labels: [labelEntity], labelId: 9 });
  });

  it("syncMaDepletedLabel attaches on a cleared type, detaches on a bug", async () => {
    const { engine, issues, appCompanies } = ready("ma.depleted");
    appCompanies.find.mockResolvedValue([
      { id: 1, appId: 7, companyId: 3, maNotifiedAt: new Date(), cancelledAt: null },
    ]);
    const cleared = {
      id: 42,
      appId: 7,
      labelId: null,
      labels: [],
      customer: { companyId: 3 },
      taskType: null,
      deletedAt: null,
    };
    issues.findOne.mockResolvedValue(cleared);
    await engine.syncMaDepletedLabel(42);
    expect(cleared).toMatchObject({ labels: [labelEntity], labelId: 9 });

    const bug = { ...cleared, labels: [labelEntity], labelId: 9, taskType: "bug" };
    issues.findOne.mockResolvedValue(bug);
    await engine.syncMaDepletedLabel(42);
    expect(bug).toMatchObject({ labels: [], labelId: null });
  });

  it("the expiry label appears ON the due date and stays past it — buying hours cannot clear it", async () => {
    const { engine, issues, appCompanies } = ready("ma.expired");
    appCompanies.find.mockResolvedValue([
      { id: 1, appId: 7, companyId: 3, expiresAt: inDays(0), cancelledAt: null },
    ]);
    const card: {
      id: number;
      appId: number;
      labelId: number | null;
      labels: Array<typeof labelEntity>;
      customer: { companyId: number };
    } = {
      id: 42,
      appId: 7,
      labelId: null,
      labels: [],
      customer: { companyId: 3 },
    };
    issues.find.mockResolvedValue([card]);
    await engine.syncMaExpiredLabels({ appId: 7, companyId: 3 });
    expect(card).toMatchObject({ labels: [labelEntity], labelId: 9 });

    // a purchase copies the same dates → a new row, still expired → label stays
    appCompanies.find.mockResolvedValue([
      { id: 2, appId: 7, companyId: 3, expiresAt: inDays(0), cancelledAt: null, kind: "buy" },
    ]);
    card.labels = [labelEntity];
    await engine.syncMaExpiredLabels({ appId: 7, companyId: 3 });
    expect(card.labels).toEqual([labelEntity]);
  });

  it("a renewal (future date) removes the expiry label", async () => {
    const { engine, issues, appCompanies } = ready("ma.expired");
    appCompanies.find.mockResolvedValue([
      { id: 3, appId: 7, companyId: 3, expiresAt: inDays(30), cancelledAt: null },
    ]);
    const card = {
      id: 42,
      appId: 7,
      labelId: 9,
      labels: [labelEntity],
      customer: { companyId: 3 },
    };
    issues.find.mockResolvedValue([card]);
    await engine.syncMaExpiredLabels({ appId: 7, companyId: 3 });
    expect(card).toMatchObject({ labels: [], labelId: null });
  });

  /**
   * วันหมดอายุชนะ — an expired pair ends the "hours" story: buying hours is no
   * longer offered there, so a card may never carry both MA labels at once.
   */
  function readyBoth() {
    const stubs = makeEngine();
    const depleted = { id: 8, name: "ชั่วโมง MA หมด", color: "red" };
    const expired = { id: 9, name: "MA หมดอายุ", color: "darkred" };
    stubs.rules.findOne.mockImplementation(
      ({ where }: { where: { triggerKey: "ma.depleted" | "ma.expired" } }) =>
        Promise.resolve(
          rule({
            triggerKey: where.triggerKey,
            actionKey: "issue.add_label",
            actionConfig: { label: where.triggerKey === "ma.depleted" ? 8 : 9 },
          }),
        ),
    );
    stubs.labels.findOne.mockImplementation(({ where }: { where: { id: number } }) =>
      Promise.resolve(where.id === 8 ? depleted : expired),
    );
    return { ...stubs, depleted, expired };
  }

  it("the expiry label EVICTS an already-attached depleted label on an expired pair", async () => {
    const { engine, issues, appCompanies, depleted, expired } = readyBoth();
    // 3 days PAST due, still latched as depleted — exactly the CRM/คร้าบสวน case
    appCompanies.find.mockResolvedValue([
      {
        id: 1,
        appId: 7,
        companyId: 3,
        expiresAt: inDays(-3),
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    const card: {
      id: number;
      appId: number;
      labelId: number | null;
      labels: Array<typeof depleted | typeof expired>;
      customer: { companyId: number };
    } = {
      id: 42,
      appId: 7,
      labelId: 8,
      labels: [depleted, expired],
      customer: { companyId: 3 },
    };
    issues.find.mockResolvedValue([card]);

    await engine.syncMaExpiredLabels({ appId: 7, companyId: 3 });

    expect(card.labels).toEqual([expired]);
    expect(card.labels.some((l) => l.id === depleted.id)).toBe(false);
  });

  it("a latched but EXPIRED pair never gets the depleted label; renewal brings it back", async () => {
    const { engine, issues, appCompanies, depleted } = readyBoth();
    const card: {
      id: number;
      appId: number;
      labelId: number | null;
      labels: Array<typeof depleted>;
      customer: { companyId: number };
      taskType: string | null;
    } = {
      id: 42,
      appId: 7,
      labelId: null,
      labels: [],
      customer: { companyId: 3 },
      taskType: null,
    };
    issues.find.mockResolvedValue([card]);

    appCompanies.find.mockResolvedValue([
      {
        id: 1,
        appId: 7,
        companyId: 3,
        expiresAt: inDays(-1),
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    await engine.ensureMaDepletedLabels();
    expect(card.labels).toEqual([]);

    // renewal moves the date out; the latch stays until new hours are entered
    appCompanies.find.mockResolvedValue([
      {
        id: 2,
        appId: 7,
        companyId: 3,
        expiresAt: inDays(30),
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    await engine.ensureMaDepletedLabels();
    expect(card.labels).toEqual([depleted]);
  });

  it("syncMaDepletedLabel takes the hours label off an expired card too", async () => {
    const { engine, issues, appCompanies, depleted } = readyBoth();
    appCompanies.find.mockResolvedValue([
      {
        id: 1,
        appId: 7,
        companyId: 3,
        expiresAt: inDays(-2),
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    const card = {
      id: 42,
      appId: 7,
      labelId: 8,
      labels: [depleted],
      customer: { companyId: 3 },
      taskType: null,
      deletedAt: null,
    };
    issues.findOne.mockResolvedValue(card);

    await engine.syncMaDepletedLabel(42);

    expect(card.labels).toEqual([]);
    expect(card.labelId).toBeNull();
  });

  it("a finished card never gets an MA label back from the bulk syncs", async () => {
    const { engine, issues, appCompanies, depleted, expired } = readyBoth();
    appCompanies.find.mockResolvedValue([
      {
        id: 1,
        appId: 7,
        companyId: 3,
        expiresAt: inDays(-2),
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    const done: {
      id: number;
      appId: number;
      statusId: number;
      labelId: number | null;
      labels: Array<typeof depleted | typeof expired>;
      customer: { companyId: number };
      taskType: string;
    } = {
      id: 42,
      appId: 7,
      statusId: 4,
      labelId: 8,
      labels: [depleted, expired],
      customer: { companyId: 3 },
      taskType: "ma",
    };
    issues.find.mockResolvedValue([done]);

    await engine.ensureMaDepletedLabels();
    await engine.syncMaExpiredLabels({ appId: 7, companyId: 3 });

    // cron 09:00 / renew / buy must not resurrect a label on a closed card
    expect(done.labels).toEqual([]);
    expect(done.labelId).toBeNull();
  });

  it("syncMaLabelsOnStatus deletes EVERY MA label on entry to เสร็จสิ้น — even paused rules' labels", async () => {
    const { engine, issues, rules, labels, depleted, expired } = readyBoth();
    rules.find.mockResolvedValue([
      rule({
        triggerKey: "ma.depleted",
        actionKey: "issue.add_label",
        actionConfig: { label: 8 },
        isActive: false,
      }),
      rule({
        triggerKey: "ma.expired",
        actionKey: "issue.add_label",
        actionConfig: { label: 9 },
        isActive: false,
      }),
    ]);
    labels.find.mockResolvedValue([depleted, expired]);
    const card: {
      id: number;
      statusId: number;
      labelId: number | null;
      labels: Array<typeof depleted | typeof expired>;
      customer: { companyId: number };
    } = {
      id: 42,
      statusId: 4,
      labelId: 8,
      labels: [depleted, expired],
      customer: { companyId: 3 },
    };
    issues.findOne.mockResolvedValue(card);

    await engine.syncMaLabelsOnStatus(42, 4);

    expect(card.labels).toEqual([]);
    expect(card.labelId).toBeNull();
  });

  it("leaving เสร็จสิ้น restores only the labels that still apply", async () => {
    const { engine, issues, appCompanies, expired } = readyBoth();
    appCompanies.find.mockResolvedValue([
      {
        id: 1,
        appId: 7,
        companyId: 3,
        expiresAt: inDays(-2),
        maNotifiedAt: new Date(),
        cancelledAt: null,
      },
    ]);
    const card: {
      id: number;
      appId: number;
      statusId: number;
      labelId: number | null;
      labels: Array<typeof expired>;
      customer: { companyId: number };
      taskType: string;
      deletedAt: null;
    } = {
      id: 42,
      appId: 7,
      statusId: 3,
      labelId: null,
      labels: [],
      customer: { companyId: 3 },
      taskType: "ma",
      deletedAt: null,
    };
    issues.findOne.mockResolvedValue(card);

    await engine.syncMaLabelsOnStatus(42, 3);

    // still expired → expiry label returns; hours label loses (expiry wins)
    expect(card.labels).toEqual([expired]);
  });
});
