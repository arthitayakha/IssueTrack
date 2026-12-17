import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseIntPipe,
  Patch,
  Post,
  Query,
  UseGuards,
} from "@nestjs/common";
import { normalizePagination } from "../../common/pagination";
import { IsActiveDto } from "../../common/dto/is-active.dto";
import { IssueStatusesService } from "./issue-statuses.service";
import { CreateIssueStatusDto, ReorderStatusesDto, UpdateIssueStatusDto } from "./dto/issue-status.dto";
import { JwtAuthGuard } from "../auth/jwt-auth.guard";
import { RolesGuard } from "../auth/roles.guard";
import { Permissions } from "../auth/permissions.decorator";

@Controller("issue-statuses")
@UseGuards(JwtAuthGuard, RolesGuard)
export class IssueStatusesController {
  constructor(private readonly issueStatuses: IssueStatusesService) {}

  @Get()
  findAll(@Query() query: { page?: string; limit?: string }) {
    return this.issueStatuses.findAll(normalizePagination(query));
  }

  // ANY-of: `status.*` เปิดหน้า /master-data แท็บสถานะ, `board.column.*` เปิด
  // การจัดการคอลัมน์บนบอร์ด — ติ๊กในตารางตำแหน่งต้องมีผลจริงทั้งสองหน้า
  // (RolesGuard ตรวจ OR อยู่แล้ว) — ดู permissions.ts / boards/page.tsx
  @Post()
  @Permissions("status.create", "board.column.create")
  create(@Body() body: CreateIssueStatusDto) {
    return this.issueStatuses.create(body);
  }

  @Patch("reorder")
  @Permissions("status.update", "board.column.update")
  reorder(@Body() body: ReorderStatusesDto) {
    return this.issueStatuses.reorder(body.items);
  }

  @Patch(":id")
  @Permissions("status.update", "board.column.update")
  update(
    @Param("id", ParseIntPipe) id: number,
    @Body() body: UpdateIssueStatusDto,
  ) {
    return this.issueStatuses.update(id, body);
  }

  @Patch(":id/active")
  @Permissions("status.update", "board.column.update")
  updateActive(
    @Param("id", ParseIntPipe) id: number,
    @Body() body: IsActiveDto,
  ) {
    return this.issueStatuses.updateActive(id, body.isActive);
  }

  @Get(":id/check")
  @Permissions("status.delete", "board.column.delete")
  check(@Param("id", ParseIntPipe) id: number) {
    return this.issueStatuses.check(id);
  }

  @Delete(":id")
  @Permissions("status.delete", "board.column.delete")
  remove(@Param("id", ParseIntPipe) id: number) {
    return this.issueStatuses.remove(id);
  }
}
