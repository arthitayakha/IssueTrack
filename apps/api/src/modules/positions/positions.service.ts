import {
  ConflictException,
  Injectable,
  NotFoundException,
} from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { DataSource, Repository } from "typeorm";
import { Position } from "./position.entity";
import { PositionPermission } from "./entities/position-permission.entity";
import { User } from "../auth/entities/user.entity";
import { Role } from "../roles/entities/role.entity";
import { PermissionsService } from "../permissions/permissions.service";
import { ALL_PERMISSIONS, permissionsForRole, type Permission } from "@kanban/shared";
import { paginateTotal, PaginationParams } from "../../common/pagination";
import { RuleNameRefreshService } from "../rules/rule-name-refresh.service";

@Injectable()
export class PositionsService {
  constructor(
    @InjectRepository(Position)
    private readonly positions: Repository<Position>,
    @InjectRepository(PositionPermission)
    private readonly positionPermissions: Repository<PositionPermission>,
    @InjectRepository(User)
    private readonly users: Repository<User>,
    @InjectRepository(Role)
    private readonly roles: Repository<Role>,
    private readonly dataSource: DataSource,
    private readonly permissionsService: PermissionsService,
    private readonly ruleNames: RuleNameRefreshService,
  ) {}

  async findAll(params: PaginationParams) {
    /** SQL page — เดิมโหลดทุกแถว + `userCount` รายแถว แล้วค่อย slice (ดู companies) */
    const [rows, total] = await this.positions.findAndCount({
      order: { id: "ASC" },
      skip: (params.page - 1) * params.limit,
      take: params.limit,
    });
    const result = await Promise.all(
      rows.map(async (p) => ({
        id: p.id,
        name: p.name,
        roleId: p.roleId,
        roleName: p.roleId
          ? (await this.roles.findOne({ where: { id: p.roleId } }))?.name ?? null
          : null,
        isActive: p.isActive,
        userCount: await this.users.count({ where: { positionId: p.id } }),
      })),
    );
    return paginateTotal(result, total, params);
  }

  async create(name: string, roleId?: number | null) {
    const existing = await this.positions.findOne({ where: { name } });
    if (existing) {
      throw new ConflictException(`Position "${name}" already exists`);
    }
    const position = await this.positions.save(
      this.positions.create({ name, roleId: roleId ?? null }),
    );
    let defaultPermissions: string[];
    if (roleId) {
      const role = await this.roles.findOne({ where: { id: roleId } });
      if (role?.name === "admin") {
        defaultPermissions = [...permissionsForRole("admin")];
      } else {
        defaultPermissions = [...permissionsForRole(role?.name ?? "customer")];
      }
    } else {
      defaultPermissions = [...permissionsForRole("customer")];
    }
    const rows = defaultPermissions.map((permission) =>
      this.positionPermissions.create({ positionId: position.id, permission }),
    );
    await this.positionPermissions.save(rows);
    await this.permissionsService.refreshCache();
    return { id: position.id, name: position.name, roleId: position.roleId, permissions: [...defaultPermissions] };
  }

  /**
   * The position matrix is a whitelist: rows here ARE the permissions its
   * members get. Only non-denied rows are returned so the dialog never shows
   * a revoked permission as ticked.
   */
  async getPermissions(id: number) {
    const position = await this.positions.findOne({ where: { id } });
    if (!position) {
      throw new NotFoundException(`Position ${id} not found`);
    }
    const rows = await this.positionPermissions.find({ where: { positionId: id } });
    return {
      id: position.id,
      name: position.name,
      permissions: rows.filter((r) => !r.denied).map((r) => r.permission),
    };
  }

  /**
   * Replaces the position's set with exactly what was ticked. Unticking a box
   * drops its row, which (with the position now authoritative) revokes it —
   * previously the role silently kept granting it.
   */
  async updatePermissions(id: number, permissions: string[]) {
    const position = await this.positions.findOne({ where: { id } });
    if (!position) {
      throw new NotFoundException(`Position ${id} not found`);
    }
    /** whitelist `ALL_PERMISSIONS` — ตรงกับ `permissions.updateMatrix` (เดิม insert อะไรก็ได้) */
    const granted = [
      ...new Set(
        permissions.filter((permission) =>
          ALL_PERMISSIONS.includes(permission as Permission),
        ),
      ),
    ];
    await this.dataSource.transaction(async (manager) => {
      await manager.delete(PositionPermission, { positionId: id });
      const rows = granted.map((permission) =>
        manager.create(PositionPermission, { positionId: id, permission }),
      );
      await manager.save(PositionPermission, rows);
    });
    await this.permissionsService.refreshCache();
    return { id: position.id, name: position.name, permissions: granted };
  }

  async update(id: number, name: string, roleId?: number | null) {
    const position = await this.positions.findOne({ where: { id } });
    if (!position) {
      throw new NotFoundException(`Position ${id} not found`);
    }
    const existing = await this.positions.findOne({ where: { name } });
    if (existing && existing.id !== id) {
      throw new ConflictException(`Position "${name}" already exists`);
    }
    const previousName = position.name;
    position.name = name;
    position.roleId = roleId ?? null;
    const saved = await this.positions.save(position);
    if (saved.name !== previousName) await this.ruleNames.refresh("position", id);
    return saved;
  }

  async findUsersByPosition(positionId: number) {
    const users = await this.users.find({
      where: { positionId },
      order: { id: "ASC" },
    });
    return users.map((u) => ({ id: String(u.id), name: u.name, email: u.email }));
  }

  async updateActive(id: number, isActive: boolean) {
    const position = await this.positions.findOne({ where: { id } });
    if (!position) {
      throw new NotFoundException(`Position ${id} not found`);
    }
    if (!isActive) {
      const userCount = await this.users.count({ where: { positionId: id } });
      if (userCount > 0) {
        throw new ConflictException(
          `Cannot deactivate position "${position.name}" because it has ${userCount} user(s) assigned`,
        );
      }
    }
    position.isActive = isActive;
    await this.positions.save(position);
    return { id: position.id, name: position.name, isActive: position.isActive };
  }

  async check(id: number) {
    const position = await this.positions.findOne({ where: { id } });
    if (!position) {
      throw new NotFoundException(`Position ${id} not found`);
    }
    const userCount = await this.users.count({ where: { positionId: id } });
    return { canDelete: userCount === 0, userCount };
  }

  async remove(id: number) {
    const position = await this.positions.findOne({ where: { id } });
    if (!position) {
      throw new NotFoundException(`Position ${id} not found`);
    }
    const userCount = await this.users.count({ where: { positionId: id } });
    if (userCount > 0) {
      throw new ConflictException(
        `Cannot delete position "${position.name}" because it has ${userCount} user(s) assigned`,
      );
    }
    await this.positions.delete(id);
    await this.ruleNames.refresh("position", id);
    return { deleted: true };
  }
}
