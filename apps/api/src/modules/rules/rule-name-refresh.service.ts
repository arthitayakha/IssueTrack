import { Injectable, Logger } from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { Repository } from "typeorm";
import {
  refKindForField,
  RuleNameResolver,
  type RuleRefKind,
} from "./rule-name-resolver";
import { Rule } from "./entities/rule.entity";
import { IssueStatus } from "../issue-statuses/entities/issue-status.entity";
import { Position } from "../positions/position.entity";
import { IssuePriority } from "../issue-priorities/entities/issue-priority.entity";
import { Category } from "../categories/entities/category.entity";
import { Label } from "../labels/entities/label.entity";
import { User } from "../auth/entities/user.entity";

/**
 * Keeps `rules.name` (the bold title in the automation tab) in sync with the
 * names of the things a rule points at. A rule name is a generated snapshot —
 * without this, renaming a status leaves every rule that mentions it showing
 * the old name while its subtitle (resolved live in the web list) shows the
 * new one.
 *
 * Only the name column is written. Conditions, action config, active state,
 * activity logs and notifications are untouched — this is a derived label,
 * not a rule edit. Fail-open: a broken lookup logs a warning and changes
 * nothing, so a rename can never fail because of the refresh.
 */
@Injectable()
export class RuleNameRefreshService {
  private readonly logger = new Logger(RuleNameRefreshService.name);

  constructor(
    @InjectRepository(Rule) private readonly rules: Repository<Rule>,
    @InjectRepository(IssueStatus) private readonly statuses: Repository<IssueStatus>,
    @InjectRepository(Position) private readonly positions: Repository<Position>,
    @InjectRepository(IssuePriority) private readonly priorities: Repository<IssuePriority>,
    @InjectRepository(Category) private readonly categories: Repository<Category>,
    @InjectRepository(Label) private readonly labels: Repository<Label>,
    @InjectRepository(User) private readonly users: Repository<User>,
  ) {}

  /**
   * @param kind which reference was renamed/deleted
   * @param id   its id (number in the DB, string in stored condition values)
   * @returns how many rule titles were actually rewritten
   */
  async refresh(kind: RuleRefKind, id: number | string): Promise<number> {
    try {
      const [allRules, resolver] = await Promise.all([
        this.rules.find(),
        RuleNameResolver.load({
          statuses: this.statuses,
          positions: this.positions,
          priorities: this.priorities,
          categories: this.categories,
          labels: this.labels,
          users: this.users,
        }),
      ]);
      const affected = allRules.filter((rule) =>
        (rule.conditions ?? []).some(
          (c) => refKindForField(c.field) === kind && String(c.value) === String(id),
        ),
      );
      if (affected.length === 0) return 0;

      const changed: Rule[] = [];
      for (const rule of affected) {
        const name = resolver.nameFor(rule);
        if (name !== rule.name) {
          rule.name = name;
          changed.push(rule);
        }
      }
      if (changed.length === 0) return 0;

      await this.rules.save(changed);
      return changed.length;
    } catch (error) {
      this.logger.warn(`rule-title refresh failed (${kind} #${id}): ${(error as Error).message}`);
      return 0;
    }
  }
}
