import { Module } from "@nestjs/common";
import { TypeOrmModule } from "@nestjs/typeorm";
import { RuleNameRefreshService } from "./rule-name-refresh.service";
import { Rule } from "./entities/rule.entity";
import { IssueStatus } from "../issue-statuses/entities/issue-status.entity";
import { Position } from "../positions/position.entity";
import { IssuePriority } from "../issue-priorities/entities/issue-priority.entity";
import { Category } from "../categories/entities/category.entity";
import { Label } from "../labels/entities/label.entity";
import { User } from "../auth/entities/user.entity";

/**
 * Deliberately tiny (no controller, no cron) so the master-data services can
 * refresh rule titles without importing the whole RulesModule.
 */
@Module({
  imports: [
    TypeOrmModule.forFeature([Rule, IssueStatus, Position, IssuePriority, Category, Label, User]),
  ],
  providers: [RuleNameRefreshService],
  exports: [RuleNameRefreshService],
})
export class RuleNamesModule {}
