import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseIntPipe,
  Post,
  Put,
  Patch,
  Query,
  UseGuards,
} from "@nestjs/common";
import { RulesService, RuleInput } from "./rules.service";
import { ToggleRuleDto } from "./dto/toggle-rule.dto";
import { JwtAuthGuard } from "../auth/jwt-auth.guard";
import { RolesGuard } from "../auth/roles.guard";
import { Permissions } from "../auth/permissions.decorator";
import { CurrentUser } from "../auth/current-user.decorator";
import { AuthUser, actorInfo } from "../auth/auth-user";

@Controller("rules")
@UseGuards(JwtAuthGuard, RolesGuard)
export class RulesController {
  constructor(private readonly rules: RulesService) {}

  @Get()
  @Permissions("automation.view")
  findAll(
    @Query()
    query: {
      page?: string;
      limit?: string;
      isActive?: string;
      search?: string;
      category?: string;
      actionKey?: string;
    },
  ) {
    if (query.page !== undefined || query.limit !== undefined || query.isActive !== undefined || query.search !== undefined || query.category !== undefined || query.actionKey !== undefined) {
      return this.rules.findPage(query);
    }
    return this.rules.findAll();
  }

  // audit trail (who created/edited/deleted rules) — optional filters for /automation runs and export
  @Get("activity")
  @Permissions("automation.view")
  findActivity(
    @Query()
    query: {
      ruleId?: string;
      page?: string;
      limit?: string;
      action?: string;
      actorId?: string;
      createdFrom?: string;
      createdTo?: string;
    },
  ) {
    return this.rules.findActivity(query);
  }

  // distinct performers for the run-history actor filter (same automation.view guard)
  @Get("activity/actors")
  @Permissions("automation.view")
  findActivityActors() {
    return this.rules.findActivityActors();
  }

  @Get(":id")
  @Permissions("automation.view")
  findOne(@Param("id", ParseIntPipe) id: number) {
    return this.rules.findOne(id);
  }

  @Post()
  @Permissions("automation.update")
  create(@Body() body: RuleInput, @CurrentUser() user: AuthUser) {
    return this.rules.create(body, actorInfo(user));
  }

  @Put(":id")
  @Permissions("automation.update")
  update(
    @Param("id", ParseIntPipe) id: number,
    @Body() body: RuleInput,
    @CurrentUser() user: AuthUser,
  ) {
    return this.rules.update(id, body, actorInfo(user));
  }

  @Patch(":id/toggle")
  @Permissions("automation.update")
  toggle(
    @Param("id", ParseIntPipe) id: number,
    @Body() body: ToggleRuleDto,
    @CurrentUser() user: AuthUser,
  ) {
    // DTO บังคับ boolean จริง — เดิม `Boolean("false")` = true (ค่าสลับผิด)
    return this.rules.toggle(id, body.isActive, actorInfo(user));
  }

  @Delete(":id")
  @Permissions("automation.update")
  remove(@Param("id", ParseIntPipe) id: number, @CurrentUser() user: AuthUser) {
    return this.rules.remove(id, actorInfo(user));
  }
}
