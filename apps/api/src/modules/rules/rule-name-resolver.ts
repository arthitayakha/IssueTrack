import type { Repository } from "typeorm";
import { buildRuleName } from "@kanban/shared";
import { IssueStatus } from "../issue-statuses/entities/issue-status.entity";
import { Position } from "../positions/position.entity";
import { IssuePriority } from "../issue-priorities/entities/issue-priority.entity";
import { Category } from "../categories/entities/category.entity";
import { Label } from "../labels/entities/label.entity";
import { User } from "../auth/entities/user.entity";

/**
 * The reference kinds that can appear inside a rule's *title*. Action-config
 * values (label, app …) are rendered as chips by the web list already, so they
 * never enter the generated name.
 */
export type RuleRefKind = "status" | "position" | "priority" | "category" | "label" | "user";

/** Condition fields → the reference they resolve to (mirrors the wizard). */
const FIELD_REF: Record<string, RuleRefKind> = {
  status: "status",
  to_status: "status",
  from_status: "status",
  to_assignee: "position",
  priority: "priority",
  old_priority: "priority",
  category: "category",
  old_category: "category",
  label: "label",
  reporter: "user",
  assignee: "user",
  from_assignee: "user",
  comment_author: "user",
  attachment_author: "user",
};

export function refKindForField(field: string): RuleRefKind | null {
  return FIELD_REF[field] ?? null;
}

interface NamedRow {
  id: number | string;
  name: string;
}

/** Only `find()` is needed — keeps this helper easy to stub in unit tests. */
type NameRepo<T extends NamedRow> = Pick<Repository<T>, "find">;

export interface RuleNameSources {
  statuses: NameRepo<IssueStatus>;
  positions: NameRepo<Position>;
  priorities: NameRepo<IssuePriority>;
  categories: NameRepo<Category>;
  labels: NameRepo<Label>;
  users: NameRepo<User>;
}

/**
 * Loads the current names once, then resolves condition values exactly like
 * the wizard does. Unknown ids fall back to their raw value (fail-open), so a
 * deleted reference only makes the title show its id — never a wrong name.
 */
export class RuleNameResolver {
  private constructor(private readonly maps: Record<RuleRefKind, Map<string, string>>) {}

  static async load(sources: RuleNameSources): Promise<RuleNameResolver> {
    const [statuses, positions, priorities, categories, labels, users] = await Promise.all([
      sources.statuses.find(),
      sources.positions.find(),
      sources.priorities.find(),
      sources.categories.find(),
      sources.labels.find(),
      sources.users.find(),
    ]);
    const map = (rows: NamedRow[]): Map<string, string> =>
      new Map(rows.map((row) => [String(row.id), row.name]));
    return new RuleNameResolver({
      status: map(statuses),
      position: map(positions),
      priority: map(priorities),
      category: map(categories),
      label: map(labels),
      user: map(users),
    });
  }

  /** Bound callback so it can be passed straight to `buildRuleName`. */
  resolve = (field: string, value: unknown): string => {
    if (value == null) return "";
    const raw = String(value);
    const kind = refKindForField(field);
    return (kind && this.maps[kind].get(raw)) || raw;
  };

  resolveActionValue = (key: string, value: unknown): string => {
    if (value == null) return "";
    const raw = String(value);
    const kind: RuleRefKind | null =
      key === "targetStatus" || key === "status"
        ? "status"
        : key === "position"
          ? "position"
          : key === "priority"
            ? "priority"
            : key === "category"
              ? "category"
              : key === "label"
                ? "label"
                : null;
    return (kind && this.maps[kind].get(raw)) || raw;
  };

  /** Regenerate a rule's title from its stored conditions + action. */
  nameFor(rule: {
    triggerKey: string;
    templateKey: string | null;
    conditions: Array<{ field: string; value: unknown }>;
    actionKey: string;
    actionConfig?: Record<string, unknown> | null;
  }): string {
    return buildRuleName({
      triggerKey: rule.triggerKey,
      templateKey: rule.templateKey,
      conditions: rule.conditions.map((c) => ({ field: c.field, value: c.value })),
      actionKey: rule.actionKey,
      actionConfig: rule.actionConfig,
      resolveValue: this.resolve,
    });
  }
}
