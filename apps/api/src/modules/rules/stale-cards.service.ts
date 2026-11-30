import { Injectable, Logger } from "@nestjs/common";
import { Cron } from "@nestjs/schedule";
import { InjectRepository } from "@nestjs/typeorm";
import { LessThan, IsNull, Or, Repository } from "typeorm";
import { Issue } from "../issues/entities/issue.entity";
import { NotificationsService } from "../notifications/notifications.service";
import { RulesEngineService } from "./rules-engine.service";
import { todayIso } from "../../common/dates";
import { DONE_STATUS_ID } from "../../common/done-moves";

/**
 * Whole days a card has sat in its current status — the same floor-of-ms
 * arithmetic the board's `staleDaysFor()` uses, so the bell's "ค้าง N วัน"
 * number and the amber chip on the card can never disagree. Null when the
 * stamp is missing or unreadable (the caller then falls back to the rule's
 * configured days instead of ringing with a nonsense count).
 */
function sittingDays(
  statusChangedAt: Date | string | null | undefined,
  nowMs: number,
): number | null {
  if (!statusChangedAt) return null;
  const since = new Date(statusChangedAt).getTime();
  if (!Number.isFinite(since)) return null;
  const days = Math.floor((nowMs - since) / 86_400_000);
  return days > 0 ? days : null;
}

/**
 * The daily bell for stale cards — **the only caller** of
 * `NotificationsService.notifyStaleCard()`.
 *
 * Every day at 09:00 (Asia/Bangkok) it reads the active `issue.notify_stale`
 * rules (`staleRules()` — the sentence's status + days) and, for each rule,
 * finds the cards sitting in that status for longer than its day count that
 * have not rung **today** (`stale_notified_at IS NULL` or older than today),
 * notifies the assignee + every admin, and stamps them again. So a stuck card
 * rings **every day until it reaches เสร็จสิ้น**: moving it away clears the
 * stamp and restarts the day count (wherever `status_changed_at` is written),
 * and a rule pointed at the done column is skipped entirely. The day count in
 * the notification is the card's REAL age (from `status_changed_at`), not the
 * rule's threshold — that threshold only decides which cards qualify.
 *
 * Fail-open by design — no rules, a paused rule, an unreadable rules table or
 * a broken DB round are all no-ops; a sweep must never take the API down
 * (same contract as the app-expiry sweep).
 */
@Injectable()
export class StaleCardsService {
  private readonly logger = new Logger(StaleCardsService.name);

  constructor(
    @InjectRepository(Issue)
    private readonly issues: Repository<Issue>,
    private readonly rulesEngine: RulesEngineService,
    private readonly notifications: NotificationsService,
  ) {}

  /** Every day, once — the window only moves when the calendar does. */
  @Cron("0 9 * * *", { name: "stale-cards-sweep", timeZone: "Asia/Bangkok" })
  async sweep(): Promise<void> {
    try {
      const rules = await this.rulesEngine.staleRules();
      if (rules.length === 0) return;
      for (const rule of rules) await this.sweepRule(rule);
    } catch (error) {
      this.logger.warn(`stale sweep failed: ${(error as Error).message}`);
    }
  }

  /** One rule's status — cards past the days that have not rung today. */
  private async sweepRule(rule: { statusId: number; days: number }): Promise<void> {
    // การแจ้งเตือนหยุดตอนงานเสร็จ — กฎที่ชี้คอลัมน์เสร็จสิ้นจึงไม่มีอะไรให้แจ้ง
    if (rule.statusId === DONE_STATUS_ID) return;
    const cutoff = new Date(Date.now() - rule.days * 86_400_000);
    const todayStart = new Date(`${todayIso()}T00:00:00+07:00`);
    const cards = await this.issues.find({
      where: {
        statusId: rule.statusId,
        statusChangedAt: LessThan(cutoff),
        // วันนี้ยังไม่ยิง — ของเมื่อวาน (หรือการ์ดที่เพิ่งลาก = NULL) ยิงได้อีกครั้ง
        staleNotifiedAt: Or(IsNull(), LessThan(todayStart)),
        deletedAt: IsNull(),
      },
      relations: ["status"],
    });
    const nowMs = Date.now();
    for (const issue of cards) {
      await this.notifications.notifyStaleCard({
        issue,
        statusName: issue.status?.name ?? null,
        // Show how long THIS card has really sat (14/23/26 วัน…), not the
        // rule's 7-day threshold that got it selected in the first place.
        days: sittingDays(issue.statusChangedAt, nowMs) ?? rule.days,
      });
      // stamp after the bell: notify() is best-effort and never throws, so a
      // stamp failure only means a rare second ring next round — the reverse
      // order would lose the bell for good
      await this.issues.update(issue.id, { staleNotifiedAt: new Date() });
    }
    if (cards.length > 0) {
      this.logger.log(
        `rule ${rule.statusId}/${rule.days}d: flagged ${cards.length} stale card(s)`,
      );
    }
  }
}
