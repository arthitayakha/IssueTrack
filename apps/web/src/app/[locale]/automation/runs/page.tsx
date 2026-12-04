import { redirect } from "@/i18n/navigation";

/**
 * หน้าประวัติการทำงาน `/automation/runs` ถูกถอดออก — ปุ่ม "ดูประวัติการทำงาน"
 * ก็ถูกเอาออกจากแท็บ "ระบบอัตโนมัติ" ใน /master-data แล้วตามคำสั่งผู้ใช้
 * (เช่นเดียวกับหน้า list/wizard/edit ที่ถอดไปก่อนหน้า): URL เก่า (bookmark/ที่
 * แชร์ไว้) redirect ไปแท็บเดียวกันจะได้ไม่โดน 404
 * — `loading.tsx` ของ route นี้ถูกลบไปพร้อมกัน (ไม่มีอะไรโหลดแล้ว)
 */
export default function RunHistoryPage({ params }: { params: { locale: string } }) {
  redirect({
    href: { pathname: "/master-data", query: { tab: "automation" } },
    locale: params.locale,
  });
}
