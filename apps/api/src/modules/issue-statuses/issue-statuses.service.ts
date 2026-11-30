import {
  ConflictException,
  Injectable,
  NotFoundException,
} from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { Repository } from "typeorm";
import { IssueStatus } from "./entities/issue-status.entity";
import { Issue } from "../issues/entities/issue.entity";
import { paginateTotal, PaginationParams } from "../../common/pagination";
import { RuleNameRefreshService } from "../rules/rule-name-refresh.service";

@Injectable()
export class IssueStatusesService {
  constructor(
    @InjectRepository(IssueStatus)
    private readonly issueStatuses: Repository<IssueStatus>,
    @InjectRepository(Issue)
    private readonly issues: Repository<Issue>,
    private readonly ruleNames: RuleNameRefreshService,
  ) {}

  async findAll(params: PaginationParams) {
    /** SQL page — เดิมโหลดทุกแถว + `issueCount` รายแถว แล้วค่อย slice (ดู companies) */
    const [rows, total] = await this.issueStatuses.findAndCount({
      order: { position: "ASC", id: "ASC" },
      skip: (params.page - 1) * params.limit,
      take: params.limit,
    });
    const result = await Promise.all(
      rows.map(async (s) => ({
        id: s.id,
        name: s.name,
        description: s.description,
        color: s.color,
        isActive: s.isActive,
        issueCount: await this.issues.count({ where: { statusId: s.id } }),
      })),
    );
    return paginateTotal(result, total, params);
  }

  async create(data: {
    name: string;
    description?: string;
    color?: string;
  }) {
    const existing = await this.issueStatuses.findOne({ where: { name: data.name } });
    if (existing) {
      throw new ConflictException(`Status "${data.name}" already exists`);
    }
    const maxPosition = await this.issueStatuses
      .createQueryBuilder("s")
      .select("MAX(s.position)", "max")
      .getRawOne();
    const nextPosition = (maxPosition?.max ?? 0) + 1;
    const status = await this.issueStatuses.save(
      this.issueStatuses.create({
        name: data.name,
        description: data.description ?? null,
        // No color chosen → let the column's DB default ("default") apply.
        color: data.color || null,
        isActive: true,
        position: nextPosition,
      }),
    );
    return {
      id: status.id,
      name: status.name,
      description: status.description,
      color: status.color,
      isActive: status.isActive,
    };
  }

  async update(
    id: number,
    data: {
      name?: string;
      description?: string;
      color?: string;
    },
  ) {
    const status = await this.issueStatuses.findOne({ where: { id } });
    if (!status) {
      throw new NotFoundException(`Status with id ${id} not found`);
    }
    const previousName = status.name;
    if (data.name !== undefined) {
      const existing = await this.issueStatuses.findOne({ where: { name: data.name } });
      if (existing && existing.id !== id) {
        throw new ConflictException(`Status "${data.name}" already exists`);
      }
      status.name = data.name;
    }
    if (data.description !== undefined) status.description = data.description;
    if (data.color !== undefined) status.color = data.color;
    await this.issueStatuses.save(status);
    // generated rule titles are snapshots — refresh every rule that names
    // this status (best-effort inside the refresh service)
    if (status.name !== previousName) await this.ruleNames.refresh("status", id);
    return {
      id: status.id,
      name: status.name,
      description: status.description,
      color: status.color,
      isActive: status.isActive,
    };
  }

  async updateActive(id: number, isActive: boolean) {
    const status = await this.issueStatuses.findOne({ where: { id } });
    if (!status) {
      throw new NotFoundException(`Status with id ${id} not found`);
    }
    status.isActive = isActive;
    await this.issueStatuses.save(status);
    return { id: status.id, name: status.name, isActive: status.isActive };
  }

  async check(id: number) {
    const status = await this.issueStatuses.findOne({ where: { id } });
    if (!status) {
      throw new NotFoundException(`Status with id ${id} not found`);
    }
    const issueCount = await this.issues.count({ where: { statusId: id } });
    return { canDelete: issueCount === 0, issueCount };
  }

  async reorder(items: Array<{ id: number; sortOrder: number }>) {
    await this.issueStatuses.manager.transaction(async (em) => {
      for (const item of items) {
        await em.update(IssueStatus, item.id, { position: item.sortOrder });
      }
    });
    return { reordered: items.length };
  }

  async remove(id: number) {
    const status = await this.issueStatuses.findOne({ where: { id } });
    if (!status) {
      throw new NotFoundException(`Status with id ${id} not found`);
    }
    const issueCount = await this.issues.count({ where: { statusId: id } });
    if (issueCount > 0) {
      throw new ConflictException(
        `Cannot delete status "${status.name}" because it has ${issueCount} issue(s) assigned`,
      );
    }
    await this.issueStatuses.delete(id);
    // no name to resolve any more — titles fall back to the raw id
    await this.ruleNames.refresh("status", id);
    return { deleted: true };
  }
}
