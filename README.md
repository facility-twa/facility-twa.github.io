# FAC Daily Check · Facility TWA

| ไฟล์ | ใช้ทำอะไร |
|---|---|
| `index.html` | ฟอร์มเดินตรวจ Daily Check (ให้ทีมใช้บนมือถือ/คอม) |
| `dashboard.html` | Dashboard สำหรับหัวหน้างาน (ต้อง login) |
| `schema.sql` | โครงสร้างฐานข้อมูล Supabase (ติดตั้งให้แล้ว ใช้สำรองไว้) |

ข้อมูลเก็บที่ Supabase โปรเจกต์ `ltfnhniichcllppwonru` (ใส่ URL และ publishable key ในไฟล์ให้แล้ว)

---

## 1) ขึ้น GitHub Pages

1. ไปที่ https://github.com/new
   - Repository name: `fac-daily-check`
   - เลือก **Public** (GitHub Pages แบบฟรีต้องเป็น Public · ข้อมูลรายงานไม่ได้อยู่ใน repo จึงไม่รั่ว)
   - กด **Create repository**
2. ในหน้า repo ที่สร้าง กด **uploading an existing file**
3. ลากไฟล์ `index.html`, `dashboard.html`, `README.md` ลงไป (ห้ามเปลี่ยนชื่อไฟล์) แล้วกด **Commit changes**
4. ไปที่ **Settings → Pages**
   - Source: **Deploy from a branch**
   - Branch: `main` / `(root)` → **Save**
5. รอ 1–2 นาที แล้วรีเฟรชหน้า Settings → Pages จะเห็นลิงก์

   - ฟอร์ม: `https://<ชื่อผู้ใช้>.github.io/fac-daily-check/`
   - Dashboard: `https://<ชื่อผู้ใช้>.github.io/fac-daily-check/dashboard.html`

6. บนมือถือ: เปิดลิงก์ฟอร์ม → เมนูเบราว์เซอร์ → **เพิ่มไปยังหน้าจอหลัก (Add to Home Screen)**

**อัปเดตไฟล์ครั้งต่อไป:** เข้า repo → **Add file → Upload files** → ลากไฟล์ใหม่ทับชื่อเดิม → Commit (รอ 1–2 นาที)

---

## 2) สร้างบัญชี login สำหรับ Dashboard (ใช้แค่ชื่อผู้ใช้)

หน้า Dashboard ให้พิมพ์แค่ **ชื่อผู้ใช้** เช่น `admin` ระบบจะเติม `@fac-twa.example.com` ต่อท้ายให้เอง
(Supabase บังคับว่าบัญชีต้องเป็นอีเมล จึงใช้อีเมลแฝงนี้แทน · ไม่มีการส่งอีเมลจริง)

1. เข้า https://supabase.com/dashboard → เลือกโปรเจกต์
2. **Authentication → Users → Add user → Create new user**
   - Email: `admin@fac-twa.example.com` (เปลี่ยน `admin` เป็นชื่อที่ต้องการได้)
   - Password: ตั้งรหัสผ่าน
   - ติ๊ก **Auto Confirm User** แล้วกด Create
3. ให้สิทธิ์ดูรายงาน: **SQL Editor** → รันคำสั่ง (ใช้อีเมลเดียวกับข้อ 2)

   ```sql
   insert into public.dashboard_viewers (email) values ('admin@fac-twa.example.com');
   ```
4. เปิด dashboard.html → พิมพ์ชื่อผู้ใช้ `admin` + รหัสผ่าน → เข้าสู่ระบบ

เพิ่มหัวหน้าคนอื่น: ทำข้อ 2–3 ซ้ำด้วยชื่อใหม่ เช่น `somchai@fac-twa.example.com`
ยกเลิกสิทธิ์:

```sql
delete from public.dashboard_viewers where email = 'somchai@fac-twa.example.com';
```

> พิมพ์อีเมลเต็มในช่องชื่อผู้ใช้ก็ได้ (เช่น kajootona49@gmail.com ซึ่งมีสิทธิ์อยู่แล้ว)

**แนะนำ:** ปิดการสมัครสมาชิกเอง ที่ **Authentication → Sign In / Providers → Allow new users to sign up** (ปิด)
แม้ไม่ปิด คนที่ไม่อยู่ในรายชื่อ `dashboard_viewers` ก็ดูข้อมูลไม่ได้อยู่แล้ว

**ลืมรหัสผ่าน:** Authentication → Users → เลือกผู้ใช้ → ตั้งรหัสใหม่

---

## สิทธิ์การเข้าถึงข้อมูล

| ใคร | ส่งรายงาน | ดูรายงาน | ดูประวัติมิเตอร์น้ำ |
|---|---|---|---|
| ทุกคนที่มีลิงก์ฟอร์ม | ✓ | ✗ | ✓ |
| login แต่ไม่อยู่ใน `dashboard_viewers` | ✓ | ✗ | ✓ |
| อยู่ใน `dashboard_viewers` | ✓ | ✓ | ✓ |
| ลบ / แก้ข้อมูล | เฉพาะใน Supabase dashboard |||
