import { BadRequestException, Injectable } from "@nestjs/common";
import { InjectRepository } from "@nestjs/typeorm";
import { Repository } from "typeorm";
import * as bcrypt from "bcryptjs";
import { User } from "../auth/entities/user.entity";
import { Position } from "../positions/position.entity";
import { Role } from "../roles/entities/role.entity";
import { Company } from "../companies/entities/company.entity";
import { paginateTotal, PaginationParams } from "../../common/pagination";
import { RuleNameRefreshService } from "../rules/rule-name-refresh.service";

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private readonly users: Repository<User>,
    @InjectRepository(Position)
    private readonly positions: Repository<Position>,
    @InjectRepository(Role)
    private readonly roles: Repository<Role>,
    @InjectRepository(Company)
    private readonly companies: Repository<Company>,
    private readonly ruleNames: RuleNameRefreshService,
  ) {}

  /**
   * รายการผู้ใช้แบบแบ่งหน้า — `filters` มาจาก query string ของ `GET /users`
   * (ฟิวเตอร์: บริษัท / บทบาท / ตำแหน่ง บนหน้าจัดการผู้ใช้) แต่ละตัวเป็น **array**
   * ของ multi-select (tick ไว้กี่อันก็กรองแบบ OR) ไม่ส่ง/ array ว่าง = ไม่กรอง
   */
  async findAll(
    params: PaginationParams,
    filters: {
      companyIds?: number[];
      roleIds?: number[];
      positionIds?: number[];
    } = {},
    withCounts = false,
  ) {
    const qb = this.users
      .createQueryBuilder("user")
      .leftJoinAndSelect("user.position", "position")
      .leftJoinAndSelect("user.role", "role")
      // บริษัทของลูกค้า — join มาเพื่อให้ตารางผู้ใช้โชว์ชื่อบริษัทได้ทันที
      .leftJoinAndSelect("user.company", "company");

    /** One where-builder for the paged rows AND the grouped counts. */
    const applyFilters = (
      target: ReturnType<typeof this.users.createQueryBuilder>,
    ) => {
      const { companyIds, roleIds, positionIds } = filters;
      if (companyIds && companyIds.length > 0) {
        target.andWhere("user.companyId IN (:...companyIds)", { companyIds });
      }
      if (roleIds && roleIds.length > 0) {
        target.andWhere("user.roleId IN (:...roleIds)", { roleIds });
      }
      if (positionIds && positionIds.length > 0) {
        target.andWhere("user.positionId IN (:...positionIds)", { positionIds });
      }
    };
    applyFilters(qb);

    /**
     * **นับ + เลือกหน้าด้วย SQL** (`getCount` ก่อน แล้วค่อย `skip/take`) —
     * เดิมโหลดทั้งตาราง + join 3 ตัวแล้วค่อย slice ในหน่วยความจำ = ทุก
     * request ดึงทุกแถวเสมอ · ผลลัพธ์เหมือน `paginate()` เดิมเป๊ะ
     */
    const total = await qb.getCount();
    const users = await qb
      .orderBy("user.id", "ASC")
      .skip((params.page - 1) * params.limit)
      .take(params.limit)
      .getMany();

    /**
     * Optional per-group counts for the filter popover. Computed from the
     * SAME where-builder as the paged rows (before skip/take), so a chip can
     * never show a number that disagrees with the page it opens.
     */
    let counts: Record<string, Record<string, number>> | undefined;
    if (withCounts) {
      const groupCount = async (column: string) => {
        // A fresh qb (no `leftJoinAndSelect`) — cloning the page qb would keep
        // the joined entity columns in SELECT and break PostgreSQL's GROUP BY.
        const countQb = this.users.createQueryBuilder("user");
        applyFilters(countQb);
        const rows = await countQb
          .select(column, "key")
          .addSelect("COUNT(DISTINCT user.id)::int", "count")
          .groupBy(column)
          .getRawMany<{ key: number | null; count: number }>();
        const out: Record<string, number> = {};
        for (const row of rows) {
          if (row.key != null) out[String(row.key)] = Number(row.count);
        }
        return out;
      };
      counts = {
        companyIds: await groupCount("user.companyId"),
        roleIds: await groupCount("user.roleId"),
        positionIds: await groupCount("user.positionId"),
      };
    }

    const mapped = users.map((user) => ({
      id: String(user.id),
      email: user.email,
      name: user.name,
      phone: user.phone ?? null,
      roleId: user.roleId,
      roleName: user.role?.name ?? null,
      positionId: user.positionId,
      positionName: user.position?.name ?? null,
      companyId: user.companyId ?? null,
      companyName: user.company?.name ?? null,
      isActive: user.isActive,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    }));
    const result = paginateTotal(mapped, total, params);
    return counts ? { ...result, counts } : result;
  }

  /**
   * Lightweight member list for the board (assignee/reporter pickers).
   * Only exposes id/name/role - no email - so it can be read by anyone
   * who is allowed to see the board, not only by `user.view` holders.
   *
   * `companyId` rides along because the board's **company filter** resolves
   * "which reporters belong to the selected company(s)" in memory
   * (`boards/page.tsx` → `companyReporterIds`) — the members endpoint is the
   * only user list a `board.view` seat gets (`GET /users` needs `user.view`).
   * It is a plain column, so no extra query, and the board's filter panel
   * already shows company names to the same audience.
   */
  async findMembers() {
    const users = await this.users
      .createQueryBuilder("user")
      .leftJoinAndSelect("user.role", "role")
      .orderBy("user.id", "ASC")
      .getMany();

    return users.map((user) => ({
      id: String(user.id),
      name: user.name,
      roleId: user.roleId,
      roleName: user.role?.name ?? null,
      companyId: user.companyId ?? null,
      isActive: user.isActive,
    }));
  }

  async create(data: {
    email: string;
    password: string;
    name: string;
    roleId?: number | null;
    positionId?: number | null;
    companyId?: number | null;
    phone?: string | null;
  }) {
    const passwordHash = await bcrypt.hash(data.password, 12);
    const roleId = data.roleId ?? null;
    const roleName = await this.roleNameOf(roleId);
    const companyId = await this.resolveCompanyId(roleName, data.companyId ?? null);
    const positionId = await this.validatePositionForRole(data.positionId ?? null, roleId);
    /**
     * **ระบุ field เอง ห้าม spread ร่าง body** — `create({ ...data })` จะให้
     * TypeORM copy ทุกคีย์ที่ตรงกับ entity (PlainObjectToNewEntityTransformer)
     * ดังนั้น key ที่ไม่ได้ประกาศใน TS แต่มีจริงใน DB เช่น `id` / `isActive`
     * จะหลุดเข้าไป = mass assignment (ส่ง `{ id: 1 }` ทับ row เดิมได้) —
     * DTO ฝั่ง controller strip ให้แล้ว แต่เข็มขัดน้ำเสื้อตัวนี้กันชั้นสอง
     */
    const user = await this.users.save(
      this.users.create({
        email: data.email,
        name: data.name,
        passwordHash,
        phone: data.phone?.trim() || null,
        roleId,
        positionId,
        companyId,
      }),
    );
    const positionName = user.positionId
      ? (await this.positions.findOne({ where: { id: user.positionId } }))?.name ?? null
      : null;
    return this.toPublicUser(user, positionName, roleName);
  }

  async update(
    id: number,
    data: {
      email?: string;
      name?: string;
      roleId?: number | null;
      password?: string;
      positionId?: number | null;
      companyId?: number | null;
      phone?: string | null;
    },
  ) {
    const user = await this.users.findOne({ where: { id } });
    if (!user) return null;

    const previousName = user.name;
    if (data.email) user.email = data.email;
    if (data.name) user.name = data.name;
    if (data.phone !== undefined) user.phone = data.phone?.trim() || null;
    const roleChanged = data.roleId !== undefined && data.roleId !== user.roleId;
    if (data.roleId !== undefined) user.roleId = data.roleId;
    if (data.password) {
      user.passwordHash = await bcrypt.hash(data.password, 12);
    }
    if (data.positionId !== undefined) {
      user.positionId = await this.validatePositionForRole(data.positionId, user.roleId);
    } else if (roleChanged && user.positionId !== null) {
      const position = await this.positions.findOne({ where: { id: user.positionId } });
      if (!position || !position.isActive || position.roleId !== user.roleId) {
        user.positionId = null;
      }
    }

    /**
     * บริษัทถูกตัดสินจาก **บทบาทที่จะเป็นหลังบันทึก** — การเปลี่ยนจากลูกค้าเป็น
     * แอดมินในรอบเดียวกันต้องเคลียร์ `company_id` เป็น null ด้วย (คอลัมน์นี้
     * มีความหมายเฉพาะบทบาท `customer`) และฝั่งฟอร์มก็ส่ง `companyId: null`
     * มาพร้อม `roleId` ใหม่อยู่แล้ว
     */
    const roleName = await this.roleNameOf(user.roleId);
    user.companyId = await this.resolveCompanyId(
      roleName,
      data.companyId !== undefined ? data.companyId : user.companyId,
    );

    await this.users.save(user);
    if (user.name !== previousName) await this.ruleNames.refresh("user", id);
    const positionName = user.positionId
      ? (await this.positions.findOne({ where: { id: user.positionId } }))?.name ?? null
      : null;
    return this.toPublicUser(user, positionName, roleName);
  }

  async updateActive(id: number, isActive: boolean) {
    const user = await this.users.findOne({ where: { id } });
    if (!user) return null;
    user.isActive = isActive;
    await this.users.save(user);
    return this.toPublicUser(user);
  }

  async remove(id: number) {
    const result = await this.users.delete(id);
    if (result.affected !== 0) await this.ruleNames.refresh("user", id);
    return result.affected !== 0;
  }

  private async roleNameOf(roleId: number | null): Promise<string | null> {
    if (!roleId) return null;
    return (await this.roles.findOne({ where: { id: roleId } }))?.name ?? null;
  }

  private async validatePositionForRole(
    positionId: number | null | undefined,
    roleId: number | null,
  ): Promise<number | null> {
    if (positionId == null) return null;
    const position = await this.positions.findOne({ where: { id: positionId } });
    if (!position || !position.isActive || position.roleId !== roleId) {
      throw new BadRequestException("Position does not belong to the selected role");
    }
    return position.id;
  }

  /**
   * **บริษัทเป็นข้อมูลของลูกค้าเท่านั้น** — บทบาทอื่นถูกบังคับเป็น `null`
   * (แอดมิน/โปรแกรมเมอร์ไม่ได้เป็นของบริษัทไหน) ส่วนลูกค้าที่ไม่ได้เลือก
   * บริษัทถือว่าบันทึกไม่ผ่าน เพราะคอลัมน์นี้คือตัวรู้ว่าลูกค้าเป็นคนของ
   * บริษัทไหน ปล่อยว่างไม่ได้ ทั้งนี้ id ต้องชี้ไปยังแถว `companies` จริง
   * ไม่งั้นจะชน FK แล้วกลายเป็น 500 จึงเช็กก่อนเสมอ
   */
  private async resolveCompanyId(
    roleName: string | null,
    companyId: number | null,
  ): Promise<number | null> {
    if (roleName !== "customer") return null;
    if (!companyId) {
      throw new BadRequestException("A customer must belong to a company");
    }
    const company = await this.companies.findOne({ where: { id: companyId } });
    if (!company) {
      throw new BadRequestException(`Company ${companyId} not found`);
    }
    return company.id;
  }

  private async toPublicUser(
    user: User,
    positionName: string | null = null,
    roleName: string | null = null,
  ) {
    const companyName = user.companyId
      ? (await this.companies.findOne({ where: { id: user.companyId } }))?.name ?? null
      : null;
    return {
      id: String(user.id),
      email: user.email,
      name: user.name,
      phone: user.phone ?? null,
      roleId: user.roleId,
      roleName,
      positionId: user.positionId,
      positionName,
      companyId: user.companyId ?? null,
      companyName,
      isActive: user.isActive,
    };
  }
}
