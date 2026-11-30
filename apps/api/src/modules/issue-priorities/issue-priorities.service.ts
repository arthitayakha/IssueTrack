import {
  ConflictException,
  Injectable,
  NotFoundException,
} from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { Repository } from "typeorm";
import { IssuePriority } from "./entities/issue-priority.entity";
import { Issue } from "../issues/entities/issue.entity";
import { paginateTotal, PaginationParams } from "../../common/pagination";
import { RuleNameRefreshService } from "../rules/rule-name-refresh.service";

@Injectable()
export class IssuePrioritiesService {
  constructor(
    @InjectRepository(IssuePriority)
    private readonly issuePriorities: Repository<IssuePriority>,
    @InjectRepository(Issue)
    private readonly issues: Repository<Issue>,
    private readonly ruleNames: RuleNameRefreshService,
  ) {}

  async findAll(params: PaginationParams) {
    /** SQL page — เดิมโหลดทุกแถว + `issueCount` รายแถว แล้วค่อย slice (ดู companies) */
    const [rows, total] = await this.issuePriorities.findAndCount({
      order: { sortOrder: "ASC", id: "ASC" },
      skip: (params.page - 1) * params.limit,
      take: params.limit,
    });
    const result = await Promise.all(
      rows.map(async (p) => ({
        id: p.id,
        name: p.name,
        description: p.description,
        sortOrder: p.sortOrder,
        isActive: p.isActive,
        issueCount: await this.issues.count({ where: { priorityId: p.id } }),
      })),
    );
    return paginateTotal(result, total, params);
  }

  async create(data: {
    name: string;
    description?: string;
    sortOrder?: number;
  }) {
    const existing = await this.issuePriorities.findOne({ where: { name: data.name } });
    if (existing) {
      throw new ConflictException(`Priority "${data.name}" already exists`);
    }
    const priority = await this.issuePriorities.save(
      this.issuePriorities.create({
        name: data.name,
        description: data.description ?? null,
        sortOrder: data.sortOrder ?? 0,
        isActive: true,
      }),
    );
    return {
      id: priority.id,
      name: priority.name,
      description: priority.description,
      sortOrder: priority.sortOrder,
      isActive: priority.isActive,
    };
  }

  async update(
    id: number,
    data: {
      name?: string;
      description?: string;
      sortOrder?: number;
    },
  ) {
    const priority = await this.issuePriorities.findOne({ where: { id } });
    if (!priority) {
      throw new NotFoundException(`Priority with id ${id} not found`);
    }
    const previousName = priority.name;
    if (data.name !== undefined) {
      const existing = await this.issuePriorities.findOne({ where: { name: data.name } });
      if (existing && existing.id !== id) {
        throw new ConflictException(`Priority "${data.name}" already exists`);
      }
      priority.name = data.name;
    }
    if (data.description !== undefined) priority.description = data.description;
    if (data.sortOrder !== undefined) priority.sortOrder = data.sortOrder;
    await this.issuePriorities.save(priority);
    if (priority.name !== previousName) await this.ruleNames.refresh("priority", id);
    return {
      id: priority.id,
      name: priority.name,
      description: priority.description,
      sortOrder: priority.sortOrder,
      isActive: priority.isActive,
    };
  }

  async updateActive(id: number, isActive: boolean) {
    const priority = await this.issuePriorities.findOne({ where: { id } });
    if (!priority) {
      throw new NotFoundException(`Priority with id ${id} not found`);
    }
    priority.isActive = isActive;
    await this.issuePriorities.save(priority);
    return { id: priority.id, name: priority.name, isActive: priority.isActive };
  }

  async check(id: number) {
    const priority = await this.issuePriorities.findOne({ where: { id } });
    if (!priority) {
      throw new NotFoundException(`Priority with id ${id} not found`);
    }
    const issueCount = await this.issues.count({ where: { priorityId: id } });
    return { canDelete: issueCount === 0, issueCount };
  }

  async remove(id: number) {
    const priority = await this.issuePriorities.findOne({ where: { id } });
    if (!priority) {
      throw new NotFoundException(`Priority with id ${id} not found`);
    }
    const issueCount = await this.issues.count({ where: { priorityId: id } });
    if (issueCount > 0) {
      throw new ConflictException(
        `Cannot delete priority "${priority.name}" because it has ${issueCount} issue(s) assigned`,
      );
    }
    await this.issuePriorities.delete(id);
    await this.ruleNames.refresh("priority", id);
    return { deleted: true };
  }
}
