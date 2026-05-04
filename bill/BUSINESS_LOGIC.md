# Business Logic - App quan ly san pham tap hoa local

## 1. Muc tieu ung dung

Ung dung Android chay local tren dien thoai, dung cho cua hang tap hoa nho de:

- Nhap thong tin san pham bang ma vach.
- Nhap thong tin san pham bang QR code.
- Luu ten san pham va gia tien vao local storage cua thiet bi.
- Luu nhieu muc gia theo don vi ban cua cung mot san pham, vi du `hop`, `loc`, `thung`.
- Nhap va luu ten tap hoa de hien thi ten cua hang trong app va tren hoa don.
- Khi ban hang, quet ma vach hoac QR code de tim san pham.
- Hien thi ten san pham, cho chon don vi ban va lay dung gia cua don vi do.
- Chia se file data san pham cho nguoi dung khac dang cai app.
- Hoat dong duoc khi khong co internet.

## 2. Pham vi nghiep vu

Ung dung chi quan ly du lieu tren mot thiet bi local.

Trong phien ban dau, ung dung tap trung vao:

- Quan ly danh sach san pham.
- Them moi san pham.
- Sua thong tin san pham.
- Tim san pham bang ma vach hoac QR code.
- Quet ma vach hoac QR code khi ban hang.
- Quan ly gia ban theo don vi cua san pham.
- Tao danh sach san pham trong don hang hien tai.
- Tinh tong tien don hang.
- Xuat file data san pham tu may hien tai.
- Nhap file data san pham tu nguoi dung khac.
- Gop du lieu san pham khi trung ma vach.
- In hoa don ban hang bang may in nhiet ESC/POS qua WiFi hoac Bluetooth.
- Cau hinh ten tap hoa hien thi dang `Tap Hoa <Ten moi nhap>`.

Chua xu ly:

- Dong bo cloud.
- Dang nhap tai khoan.
- Quan ly nhieu chi nhanh.
- Quan ly ton kho phuc tap.
- Thanh toan online.
- In hoa don qua may in khong ho tro ESC/POS.

## 3. Doi tuong nguoi dung

Nguoi dung chinh la chu cua hang hoac nhan vien ban hang.

Nguoi dung co the:

- Quet ma vach/QR tren bao bi san pham.
- Nhap ten san pham.
- Nhap mot hoac nhieu don vi ban va gia tuong ung.
- Luu san pham vao may.
- Quet san pham khi ban hang.
- Chon don vi ban khi san pham co nhieu muc gia.
- Xem tong tien can thu.
- Chia se file data san pham cho nguoi dung khac.
- Nhan va nhap file data san pham tu nguoi dung khac.

## 4. Du lieu chinh

### 4.1. Product

San pham la du lieu cot loi cua ung dung.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| id | String/Integer | Co | Ma dinh danh noi bo cua san pham |
| barcode | String | Co | Ma nhan dien san pham, co the la ma vach 1D hoac QR |
| name | String | Co | Ten san pham |
| price | Integer/Decimal | Co | Gia mac dinh cua san pham, lay tu don vi dau tien |
| unitPrices | List<ProductUnitPrice> | Co | Danh sach gia theo tung don vi ban |
| createdAt | DateTime | Co | Thoi diem tao san pham |
| updatedAt | DateTime | Co | Thoi diem cap nhat gan nhat |
| isActive | Boolean | Co | Trang thai san pham con su dung hay khong |

Quy tac:

- Ve mat hien thi va ban hang, moi `barcode` chi nen dai dien cho mot san pham hien hanh.
- Khi nhap file data neu co nhieu item cung `barcode`, ban ghi co `createdAt` moi hon la ban ghi thang; `name` va `unitPrices` lay tu ban ghi do.
- Neu local storage tam thoi co nhieu dong cung `barcode`, moi truy van san pham phai lay dong co `createdAt` moi nhat trong nhom `barcode`.
- QR code co the chua chu, so, URL hoac ky tu dac biet; vi vay `barcode` luon phai luu bang `String`, khong ep kieu so.
- `name` khong duoc rong.
- San pham phai co it nhat mot don vi gia.
- Gia cua moi don vi phai lon hon hoac bang 0.
- Ten don vi trong cung mot san pham khong duoc trung nhau.
- Neu san pham bi xoa, nen dung xoa mem bang `isActive = false` de tranh mat lich su ban hang sau nay.

### 4.2. ProductUnitPrice

Gia ban theo don vi cua san pham.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| id | String/Integer | Co | Ma dinh danh noi bo |
| productId | String/Integer | Co | Id san pham |
| unitName | String | Co | Ten don vi, vi du `hop`, `loc`, `thung` |
| price | Integer/Decimal | Co | Gia ban cua don vi do |
| sortOrder | Integer | Co | Thu tu hien thi |

Quy tac:

- Moi san pham phai co it nhat mot `ProductUnitPrice`.
- Trong cung mot san pham, `unitName` khong duoc trung nhau.
- Gia theo don vi luu bang so nguyen VND.
- Don vi dau tien duoc xem la gia mac dinh khi can hien thi nhanh.

### 4.3. CartItem

San pham trong don hang tam thoi khi ban hang.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| productId | String/Integer | Co | Id san pham |
| barcode | String | Co | Ma vach san pham |
| name | String | Co | Ten san pham tai thoi diem ban |
| unitName | String | Co | Don vi ban tai thoi diem ban |
| unitPrice | Integer/Decimal | Co | Gia ban tai thoi diem ban |
| quantity | Integer | Co | So luong |
| lineTotal | Integer/Decimal | Co | Thanh tien |

Quy tac:

- `quantity` mac dinh la 1 khi quet san pham lan dau.
- Neu quet lai san pham cung don vi da co trong don hang, tang `quantity` them 1.
- Neu cung san pham nhung khac don vi, tao dong gio hang rieng.
- `lineTotal = unitPrice * quantity`.

### 4.4. Sale

Don hang da hoan tat.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| id | String/Integer | Co | Ma don hang |
| items | List<CartItem> | Co | Danh sach san pham da ban |
| totalAmount | Integer/Decimal | Co | Tong tien don hang |
| createdAt | DateTime | Co | Thoi diem tao don hang |

Trong phien ban dau, co the chua can luu lich su `Sale`. Neu can xem lai don hang, nen luu them bang/collection `sales`.

### 4.5. StoreSettings

Cau hinh ten tap hoa luu local tren thiet bi.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| shopName | String | Khong | Ten rieng cua tap hoa do nguoi dung nhap |
| updatedAt | DateTime | Co | Thoi diem cap nhat gan nhat |

Quy tac:

- Neu `shopName` rong, app hien `Tap Hoa`.
- Neu `shopName` co gia tri, app hien `Tap Hoa <shopName>`.
- Ten nay duoc dung tren thanh tieu de app va tren hoa don in.
- Ten nay chi luu local tren thiet bi.

### 4.6. PrinterSettings

Cau hinh may in hoa don luu local tren thiet bi.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| connectionType | String | Co | `wifi` hoac `bluetooth` |
| wifiIp | String | Khong | Dia chi IP may in WiFi |
| wifiPort | Integer | Khong | Port may in WiFi, mac dinh `9100` |
| bluetoothName | String | Khong | Ten may in Bluetooth da chon |
| bluetoothAddress | String | Khong | MAC/address may in Bluetooth |
| paperWidthChars | Integer | Co | So ky tu moi dong, thuong la `32` cho 58mm hoac `48` cho 80mm |
| updatedAt | DateTime | Co | Thoi diem cap nhat cau hinh |

Quy tac:

- Neu `connectionType = wifi`, bat buoc co `wifiIp` va `wifiPort`.
- Neu `connectionType = bluetooth`, bat buoc co `bluetoothAddress`.
- May in Bluetooth nen duoc ghep doi trong cai dat Android truoc khi chon trong app.
- Hoa don nen duoc render thanh ESC/POS bytes truoc khi gui den may in.
- Ten san pham tieng Viet nen duoc bo dau khi in text ESC/POS de tuong thich voi nhieu may in nhiet pho thong.

### 4.7. DataShareFile

File data dung de chia se danh sach san pham giua cac thiet bi dang cai app.

| Truong | Kieu du lieu | Bat buoc | Mo ta |
| --- | --- | --- | --- |
| fileType | String | Co | Loai file, vi du `bill_product_data` |
| schemaVersion | Integer | Co | Version cau truc file |
| exportedAt | DateTime | Co | Thoi diem xuat file |
| products | List<Product> | Co | Danh sach san pham duoc chia se |

Quy tac:

- File chia se chi nen chua du lieu can thiet de nhap vao may khac.
- Phien ban dau chi can chia se `products`.
- Khong nen chia se `sales` mac dinh, vi lich su ban hang thuong thuoc ve tung cua hang/thiet bi.
- File phai co `schemaVersion` de sau nay co the nang cap cau truc du lieu.

## 5. Local storage

Du lieu phai duoc luu truc tiep tren thiet bi.

Lua chon khuyen nghi:

- SQLite: phu hop neu can truy van, tim kiem, luu lich su don hang.
- Hive/Isar: phu hop voi Flutter, de luu local nhanh.
- SharedPreferences: chi nen dung cho cau hinh nho, khong nen dung lam noi luu danh sach san pham.

Khuyen nghi cho app nay:

- Dung SQLite hoac Isar/Hive cho `products`.
- Dung SQLite hoac Isar/Hive cho `sales` neu can lich su ban hang.
- Dung SharedPreferences cho cau hinh nhu tien te, may quet mac dinh, ngay khoi tao app.
- Khi chia se du lieu, nen xuat ra file JSON co duoi file rieng, vi du `.billdata`, thay vi chia se truc tiep file database noi bo.
- Khi nhap file, app doc file JSON, validate cau truc, sau do merge vao local storage.
- Ma nhan dien san pham duoc luu trong truong `barcode`, nhung gia tri co the den tu ma vach 1D hoac QR code.

## 6. Luong nghiep vu: Them san pham

### 6.1. Mo ta

Nguoi dung them san pham moi bang cach quet ma vach/QR, nhap ten va danh sach gia theo don vi.

### 6.2. Cac buoc xu ly

1. Nguoi dung chon man hinh "Them san pham".
2. Ung dung mo camera de quet ma vach hoac QR code.
3. Sau khi doc duoc ma, ung dung kiem tra ma trong local storage.
4. Neu ma vach chua ton tai, hien form nhap:
   - Ma vach.
   - Ten san pham.
   - Danh sach don vi va gia ban, vi du `hop`, `loc`, `thung`.
5. Nguoi dung nhap thong tin va bam luu.
6. Ung dung validate du lieu.
7. Neu hop le, luu san pham vao local storage.
8. Hien thong bao luu thanh cong.

### 6.3. Validation

Khi luu san pham:

- Ma vach khong duoc rong.
- Neu ma vach da ton tai, khong tao moi truc tiep; hien san pham da co va cho phep sua/cap nhat.
- Ten san pham khong duoc rong.
- Phai co it nhat mot don vi gia.
- Ten don vi khong duoc rong.
- Ten don vi khong duoc trung nhau trong cung san pham.
- Gia cua moi don vi phai la so.
- Gia cua moi don vi phai lon hon hoac bang 0.

### 6.4. Truong hop ngoai le

| Tinh huong | Cach xu ly |
| --- | --- |
| Khong quet duoc ma vach/QR | Cho phep nguoi dung nhap ma thu cong |
| Ma vach da ton tai | Hien thong tin san pham da co va cho phep sua |
| Gia tien khong hop le | Hien loi va khong cho luu |
| Local storage loi | Hien thong bao khong luu duoc, cho phep thu lai |

## 7. Luong nghiep vu: Sua san pham

### 7.1. Mo ta

Nguoi dung co the cap nhat ten san pham hoac danh sach gia theo don vi cua san pham da luu.

### 7.2. Cac buoc xu ly

1. Nguoi dung tim san pham bang ma vach hoac ten.
2. Ung dung hien thong tin san pham.
3. Nguoi dung sua ten, them/xoa don vi, hoac sua gia theo don vi.
4. Ung dung validate du lieu.
5. Neu hop le, cap nhat san pham trong local storage.
6. Cap nhat `updatedAt`.

### 7.3. Quy tac

- Khong nen cho sua `barcode` neu khong can thiet.
- Neu cho sua `barcode`, ma vach moi khong duoc trung voi san pham hien hanh khac; neu trung, ap dung luong sua/merge thay vi tao ban ghi moi cho nguoi dung.
- Gia theo don vi moi chi ap dung cho cac lan ban sau.
- Don hang da ban truoc do neu co luu lich su thi giu gia tai thoi diem ban.

## 8. Luong nghiep vu: Ban hang bang quet ma vach

### 8.1. Mo ta

Nguoi dung quet ma vach hoac QR code san pham khi ban hang. Ung dung tim san pham trong local storage va dua vao don hang hien tai.

### 8.2. Cac buoc xu ly

1. Nguoi dung vao man hinh "Ban hang".
2. Ung dung mo camera quet ma vach hoac QR code.
3. Khi doc duoc ma, ung dung tim trong danh sach `products` local.
4. Neu tim thay san pham:
   - Lay `name`.
   - Lay danh sach don vi gia.
   - Neu san pham co mot don vi, them truc tiep vao gio hang.
   - Neu san pham co nhieu don vi, hien dialog chon don vi truoc khi them vao gio hang.
   - Neu san pham cung don vi da co trong gio hang, tang so luong.
5. Ung dung tinh lai thanh tien tung dong.
6. Ung dung tinh lai tong tien don hang.
7. Hien danh sach san pham va tong tien cho nguoi dung.

### 8.3. Neu khong tim thay san pham

Ung dung hien thong bao: "San pham chua co trong du lieu".

Nguoi dung co cac lua chon:

- Them san pham moi ngay.
- Nhap gia tam thoi cho lan ban nay.
- Bo qua san pham.

Khuyen nghi phien ban dau:

- Cho phep "Them san pham moi" de tranh mat du lieu cho nhung lan ban sau.

### 8.4. Quy tac tinh tien

- `lineTotal = unitPrice * quantity`.
- `totalAmount = tong lineTotal cua tat ca san pham trong gio hang`.
- Don vi va gia tai thoi diem ban nen duoc copy vao `CartItem.unitName` va `CartItem.unitPrice`.
- Neu sau nay gia san pham thay doi, don hang hien tai khong bi thay doi ngoai y muon.

## 9. Luong nghiep vu: Hoan tat don hang

### 9.1. Mo ta

Nguoi dung xac nhan don hang sau khi da quet xong san pham.

### 9.2. Cac buoc xu ly

1. Nguoi dung kiem tra danh sach san pham.
2. Nguoi dung co the tang/giam so luong hoac xoa san pham khoi don hang.
3. Ung dung tinh lai tong tien.
4. Nguoi dung bam "Hoan tat".
5. Neu co luu lich su, ung dung tao ban ghi `Sale`.
6. Ung dung tao snapshot hoa don vua ban de co the in ngay.
7. Ung dung xoa gio hang hien tai va quay ve trang ban hang moi.
8. Ung dung hien tuy chon in hoa don hoac in lai hoa don vua ban.

### 9.3. Quy tac

- Khong cho hoan tat don hang rong.
- Neu so luong san pham bang 0, xoa san pham khoi gio hang.
- Tong tien khong duoc am.
- Hoa don chi duoc in sau khi don hang da hoan tat thanh cong.
- Gia tren hoa don la gia tai thoi diem ban, khong lay lai gia moi tu san pham.

## 10. Luong nghiep vu: In hoa don

### 10.1. Mo ta

Nguoi dung co the in hoa don ban hang bang may in nhiet ESC/POS qua WiFi hoac Bluetooth.

### 10.2. Cau hinh may in WiFi

1. Nguoi dung vao man hinh "May in".
2. Chon kieu ket noi `WiFi`.
3. Nhap IP may in, vi du `192.168.1.50`.
4. Nhap port, mac dinh `9100`.
5. Chon kho giay `58mm` hoac `80mm`.
6. Bam luu cau hinh.
7. Co the bam "In thu" de kiem tra ket noi.

Quy tac:

- Dien thoai va may in WiFi phai cung mang noi bo.
- App gui ESC/POS bytes den IP/port may in bang TCP socket.
- Neu khong ket noi duoc trong thoi gian cho phep, hien thong bao loi.

### 10.3. Cau hinh may in Bluetooth

1. Nguoi dung ghep doi may in Bluetooth trong cai dat Android.
2. Nguoi dung vao man hinh "May in".
3. Chon kieu ket noi `Bluetooth`.
4. Cap quyen Bluetooth/Nearby devices neu app yeu cau.
5. Tai danh sach thiet bi da ghep doi.
6. Chon may in can dung.
7. Chon kho giay `58mm` hoac `80mm`.
8. Bam luu cau hinh.
9. Co the bam "In thu" de kiem tra ket noi.

Quy tac:

- App chi hien cac may Bluetooth da ghep doi hoac may plugin co the doc duoc.
- Neu Bluetooth dang tat, hien thong bao yeu cau bat Bluetooth.
- Neu chua cap quyen, hien thong bao yeu cau cap quyen.

### 10.4. In hoa don sau khi ban

1. Nguoi dung quet san pham va hoan tat don hang.
2. Ung dung luu don hang vao local storage.
3. Ung dung tao `SaleReceipt` tu danh sach san pham vua ban.
4. Nguoi dung bam "In" hoac "In lai".
5. Ung dung doc `PrinterSettings`.
6. Ung dung render hoa don thanh ESC/POS bytes.
7. Neu cau hinh la WiFi, gui bytes den IP/port may in.
8. Neu cau hinh la Bluetooth, ket noi may in Bluetooth va gui bytes.
9. Ung dung thong bao da gui lenh in hoac hien loi neu that bai.

### 10.5. Noi dung hoa don

Hoa don nen co:

- Ten cua hang.
- Tieu de hoa don.
- So hoa don.
- Thoi gian ban.
- Danh sach san pham.
- So luong.
- Don gia.
- Thanh tien.
- Tong tien.
- Loi cam on.

### 10.6. Truong hop ngoai le

| Tinh huong | Cach xu ly |
| --- | --- |
| Chua cau hinh may in | Huong dan nguoi dung vao man hinh "May in" |
| May in WiFi khong ket noi duoc | Kiem tra IP, port, mang WiFi va nguon may in |
| Bluetooth dang tat | Yeu cau nguoi dung bat Bluetooth |
| Chua cap quyen Bluetooth | Yeu cau cap quyen Nearby devices/Bluetooth |
| May in Bluetooth chua ghep doi | Huong dan ghep doi trong cai dat Android |
| In loi giua chung | Hien loi va cho phep bam in lai |

## 11. Man hinh chinh

### 11.1. Man hinh Ban hang

Chuc nang:

- Quet ma vach.
- Quet QR code.
- Hien danh sach san pham trong gio hang.
- Tang/giam so luong.
- Xoa san pham khoi gio hang.
- Hien tong tien.
- Hoan tat don hang.
- In hoa don sau khi hoan tat.
- In lai hoa don vua ban.
- Doi ten tap hoa tren thanh tieu de app.

### 11.2. Man hinh Them/Sua san pham

Chuc nang:

- Quet ma vach.
- Quet QR code.
- Nhap ma vach thu cong.
- Nhap ten san pham.
- Nhap nhieu don vi ban va gia tuong ung.
- Luu san pham.

### 11.3. Man hinh Danh sach san pham

Chuc nang:

- Xem danh sach san pham da luu.
- Tim kiem theo ten hoac ma vach.
- Sua san pham.
- Xoa mem san pham.

### 11.4. Man hinh Lich su ban hang

Chuc nang tuy chon:

- Xem danh sach don hang da ban.
- Xem chi tiet don hang.
- Xem tong tien theo ngay.

### 11.5. Man hinh Chia se du lieu

Chuc nang:

- Xuat file data san pham tu local storage.
- Chia se file qua Android share sheet cho nguoi dung khac.
- Mo file data duoc nguoi khac gui toi.
- Xem tom tat so san pham trong file truoc khi nhap.
- Xac nhan nhap file vao local storage.
- Hien ket qua nhap: so san pham them moi, so san pham cap nhat, so san pham bo qua.

### 11.6. Man hinh May in

Chuc nang:

- Chon kieu ket noi WiFi hoac Bluetooth.
- Nhap IP/port may in WiFi.
- Tai danh sach may in Bluetooth da ghep doi.
- Chon may in Bluetooth.
- Chon kho giay 58mm hoac 80mm.
- Luu cau hinh may in.
- In thu hoa don.

### 11.7. Dialog Doi ten tap hoa

Chuc nang:

- Nguoi dung nhap ten tap hoa moi.
- Ung dung luu ten nay vao local storage.
- Thanh tieu de app cap nhat thanh `Tap Hoa <Ten moi nhap>`.
- Hoa don in ra dung ten tap hoa moi.

## 12. Luong nghiep vu: Chia se va nhap file data

### 12.1. Mo ta

Nguoi dung co the xuat danh sach san pham tren may hien tai thanh mot file data, sau do gui file nay cho nguoi dung khac dang cai app.

Nguoi nhan mo file bang app va nhap du lieu vao local storage cua may minh.

Day la chuc nang chia se file thu cong, khong phai dong bo cloud.

### 12.2. Xuat file data

1. Nguoi dung vao man hinh "Chia se du lieu".
2. Nguoi dung bam "Xuat file data".
3. Ung dung doc danh sach san pham local co `isActive = true`.
4. Ung dung tao file data voi:
   - `fileType`.
   - `schemaVersion`.
   - `exportedAt`.
   - `products`.
5. Ung dung luu file tam trong vung cache/export cua app.
6. Ung dung mo Android share sheet.
7. Nguoi dung chon cach gui file cho nguoi khac.

Quy tac:

- File xuat ra nen co ten de nhan biet, vi du `bill-products-2026-05-04.billdata`.
- File nen duoc tao moi moi lan xuat.
- Chi xuat san pham dang hoat dong.
- Ma vach trong file van phai luu duoi dang `String`.
- Gia tien trong file van luu bang so nguyen VND.
- Moi san pham trong file nen co `unitPrices`; field `price` chi giu nhu gia mac dinh de tuong thich voi file cu.

### 12.3. Nhap file data

1. Nguoi dung nhan file data tu nguoi khac.
2. Nguoi dung mo file bang app.
3. Ung dung doc file va kiem tra:
   - Dung `fileType`.
   - `schemaVersion` duoc ho tro.
   - Co danh sach `products`.
   - Tung san pham co `barcode`, `name`, `createdAt`.
   - Tung san pham co `unitPrices` hop le; neu la file cu chi co `price`, app tu tao don vi mac dinh.
4. Ung dung hien man hinh xac nhan nhap file.
5. Nguoi dung bam "Nhap du lieu".
6. Ung dung merge tung san pham vao local storage.
7. Ung dung hien ket qua sau khi nhap.

### 12.4. Quy tac merge khi nhap file

Khi nhap file data, app merge theo `barcode`.

Neu `barcode` chua ton tai trong local storage:

- Them san pham moi vao local storage.

Neu `barcode` da ton tai trong local storage:

- So sanh `createdAt` cua item trong file voi `createdAt` cua item local hien hanh.
- Neu item trong file co `createdAt` moi hon item local, cap nhat `name` va `unitPrices` cua san pham local theo item trong file.
- Neu item local co `createdAt` moi hon hoac bang item trong file, giu nguyen du lieu local.

Neu trong chinh file nhap co nhieu item cung `barcode`:

- Chi lay item co `createdAt` moi nhat trong nhom do.
- Neu `createdAt` bang nhau, lay item co `updatedAt` moi hon.
- Neu van bang nhau, lay item xuat hien sau cung trong file.

Du lieu duoc cap nhat khi item trong file thang:

- `name`.
- `unitPrices`.
- `price` mac dinh theo don vi dau tien, neu can giu field tuong thich.
- `createdAt` theo item thang.
- `updatedAt` la thoi diem merge hoac `updatedAt` cua item thang, tuy cach luu du lieu duoc chon.

Khong cap nhat:

- Lich su ban hang da co.
- Gia san pham trong don hang da hoan tat.

### 12.5. Vi du merge

Du lieu local:

| barcode | name | unitPrices | createdAt |
| --- | --- | --- | --- |
| 893000001 | Sua A | `hop: 12000`, `loc: 68000` | 2026-05-01T08:00:00 |

Du lieu trong file:

| barcode | name | unitPrices | createdAt |
| --- | --- | --- | --- |
| 893000001 | Sua A moi | `hop: 13000`, `loc: 72000`, `thung: 270000` | 2026-05-03T09:00:00 |

Ket qua sau khi nhap:

| barcode | name | unitPrices | Giai thich |
| --- | --- | --- | --- |
| 893000001 | Sua A moi | `hop: 13000`, `loc: 72000`, `thung: 270000` | Item trong file co `createdAt` moi hon |

### 12.6. Truong hop ngoai le

| Tinh huong | Cach xu ly |
| --- | --- |
| File sai dinh dang | Hien thong bao file khong hop le, khong nhap |
| File co `schemaVersion` khong ho tro | Hien thong bao can cap nhat app hoac chon file khac |
| San pham trong file thieu ma vach | Bo qua san pham do va ghi vao ket qua nhap |
| Gia tien trong file khong hop le | Bo qua san pham do va ghi vao ket qua nhap |
| Loi khi ghi local storage | Dung qua trinh nhap va thong bao loi |

## 13. Quy tac tim kiem san pham

Khi quet ma vach hoac QR code:

1. Chuan hoa ma doc duoc.
2. Tim san pham co `barcode` trung khop.
3. Chi lay san pham co `isActive = true`.
4. Neu co nhieu san pham cung `barcode`, lay san pham co `createdAt` moi nhat.
5. Neu co ket qua, tra ve san pham.
6. Neu khong co ket qua, tra ve trang thai `NOT_FOUND`.

Chuan hoa ma:

- Cat khoang trang dau/cuoi.
- Khong tu y doi noi dung ma, vi QR co the chua chu, so, URL hoac ky tu dac biet.
- Luu ma duoi dang chuoi `String` de tranh mat so 0 o dau va giu nguyen noi dung QR.

## 14. Quy tac gop du lieu khi trung ma vach

Day la rule bat buoc khi trong DB hoac trong file import co nhieu san pham cung ma vach.

Quy tac chon san pham hien hanh:

1. Gom nhom san pham theo `barcode`.
2. Trong moi nhom, uu tien item co `createdAt` moi nhat.
3. `name` va `unitPrices` cua san pham hien hanh lay tu item co `createdAt` moi nhat.
4. Neu `createdAt` bang nhau, uu tien item co `updatedAt` moi nhat.
5. Neu van bang nhau, uu tien item co `id` lon hon hoac item duoc doc sau cung.

Quy tac nay ap dung cho:

- Quet ma vach khi ban hang.
- Hien thi danh sach san pham.
- Tim kiem san pham.
- Nhap file data tu nguoi dung khac.
- Xuat file data san pham.

Luu y:

- Theo yeu cau phien ban nay, rule uu tien dung `createdAt`.
- Neu sau nay muon gia/tien theo lan sua moi nhat, co the doi rule uu tien sang `updatedAt`.

## 15. Quy tac luu gia tien

Gia tien theo tung don vi nen luu bang so nguyen theo don vi VND.

Vi du:

- Nguoi dung nhap `12000`.
- Ung dung luu `12000`.
- Khi hien thi, format thanh `12.000 VND`.

Khong nen luu gia tien bang chuoi da format nhu `12.000 VND`, vi se kho tinh toan.

Moi san pham co the co nhieu don vi gia. Vi du:

| Don vi | Gia |
| --- | --- |
| hop | 12000 |
| loc | 68000 |
| thung | 270000 |

Khi ban hang, app phai luu snapshot `unitName` va `unitPrice` vao dong gio hang/hoa don, khong chi luu gia mac dinh cua san pham.

## 16. Bao mat va rieng tu

- Tat ca du lieu luu tren thiet bi cua nguoi dung.
- Ung dung khong can internet cho chuc nang cot loi.
- File data chia se chi nen chua danh sach san pham can dung, khong nen chua thong tin rieng tu khong can thiet.
- Neu sau nay co sao luu cloud, can thong bao ro cho nguoi dung.
- Can xin quyen camera de quet ma vach.

## 17. Quyen thiet bi

Ung dung can:

- Quyen camera: dung de quet ma vach.
- Quyen doc file/nhan file theo co che Android file picker hoac share intent, neu can.
- Quyen internet/network: dung de gui lenh in den may in WiFi trong mang noi bo.
- Quyen Bluetooth/Nearby devices: dung de ket noi may in Bluetooth.
- Quyen vi tri voi Android cu: co the can khi doc thiet bi Bluetooth tren mot so may Android.

Ung dung khong bat buoc can:

- Quyen danh ba.
- Quyen micro.

## 18. Xu ly loi

| Loi | Cach xu ly |
| --- | --- |
| Khong co quyen camera | Huong dan nguoi dung cap quyen camera trong cai dat |
| Camera khong doc duoc ma vach | Cho phep nhap ma vach thu cong |
| San pham khong ton tai | De xuat them san pham moi |
| Local storage khong doc duoc | Hien thong bao loi va thu lai |
| Gia tri nhap khong hop le | Hien loi tai field can sua |
| File data khong hop le | Hien thong bao file khong dung dinh dang va khong nhap |
| File data qua moi so voi app | Hien thong bao can cap nhat app |
| Trung ma vach khi nhap file | Ap dung rule lay item co `createdAt` moi hon |
| Chua cau hinh may in | Hien thong bao vao man hinh "May in" de cau hinh |
| Khong ket noi duoc may in WiFi | Hien IP/port dang dung va yeu cau kiem tra mang |
| Khong ket noi duoc may in Bluetooth | Yeu cau bat Bluetooth, cap quyen va ghep doi lai may in |

## 19. Business rules tom tat

- Moi `barcode` chi hien thi mot san pham hien hanh cho nguoi dung.
- Neu co nhieu item cung `barcode`, `name` va `unitPrices` lay tu item co `createdAt` moi nhat.
- Ma vach/QR phai luu duoi dang `String`.
- Ten san pham bat buoc phai co.
- San pham phai co it nhat mot don vi gia.
- Gia cua moi don vi phai la so khong am.
- Khi quet ban hang, neu san pham co nhieu don vi thi phai chon don vi truoc khi them vao gio hang.
- Khi quet ban hang, neu cung san pham va cung don vi da co trong gio hang thi tang so luong.
- Tong tien don hang bang tong thanh tien tung san pham.
- Don hang rong khong duoc hoan tat.
- App phai hoat dong offline voi du lieu da luu local.
- Gia trong don hang nen la gia tai thoi diem ban, khong phu thuoc vao gia san pham bi sua sau nay.
- App cho phep xuat file data san pham va chia se cho nguoi dung khac dang cai app.
- Khi nhap file data, app phai validate file truoc khi ghi vao local storage.
- Hoa don chi in sau khi don hang duoc luu thanh cong.
- App ho tro in hoa don ESC/POS qua WiFi va Bluetooth.
- Cau hinh may in duoc luu local tren thiet bi.
- Neu in that bai, don hang da ban khong bi huy.

## 20. Goi y cau truc service

### ProductService

Trach nhiem:

- Them san pham.
- Sua san pham.
- Xoa mem san pham.
- Tim san pham theo ma vach.
- Tim san pham theo ten.
- Lay danh sach san pham.
- Merge san pham tu file data.

Ham nghiep vu goi y:

```text
createProduct(barcode, name, unitPrices)
updateProduct(productId, barcode, name, unitPrices)
deleteProduct(productId)
findProductByBarcode(barcode)
findLatestProductByBarcode(barcode)
searchProducts(keyword)
mergeProducts(products)
```

### CartService

Trach nhiem:

- Quan ly gio hang hien tai.
- Them san pham vao gio hang.
- Tang/giam so luong.
- Xoa san pham khoi gio hang.
- Tinh tong tien.

Ham nghiep vu goi y:

```text
addProductToCart(product, unitPrice)
increaseQuantity(lineKey)
decreaseQuantity(lineKey)
removeItem(lineKey)
clearCart()
calculateTotal()
```

### SaleService

Trach nhiem:

- Hoan tat don hang.
- Luu lich su don hang neu can.
- Lay lich su don hang.
- Tra ve snapshot hoa don vua ban de co the in.

Ham nghiep vu goi y:

```text
completeSale(cartItems)
getSalesByDate(date)
getSaleDetail(saleId)
```

### PrinterSettingsService

Trach nhiem:

- Luu cau hinh may in local.
- Doc cau hinh may in local.
- Cap nhat kieu ket noi WiFi/Bluetooth.
- Luu IP/port WiFi hoac Bluetooth address.

Ham nghiep vu goi y:

```text
getPrinterSettings()
savePrinterSettings(settings)
```

### StoreSettingsService

Trach nhiem:

- Luu ten tap hoa local.
- Doc ten tap hoa local.
- Tra ve tieu de hien thi dang `Tap Hoa <Ten moi nhap>`.

Ham nghiep vu goi y:

```text
getStoreSettings()
saveShopName(shopName)
getDisplayTitle()
```

### ReceiptPrinterService

Trach nhiem:

- Render hoa don thanh ESC/POS bytes.
- In hoa don qua WiFi.
- Doc danh sach may in Bluetooth da ghep doi.
- In hoa don qua Bluetooth.
- In thu hoa don.

Ham nghiep vu goi y:

```text
printReceipt(receipt)
printTestReceipt()
getPairedBluetoothPrinters()
printByWifi(bytes, ip, port)
printByBluetooth(bytes, bluetoothAddress)
```

### DataShareService

Trach nhiem:

- Xuat file data san pham.
- Doc file data duoc chia se toi app.
- Validate cau truc file data.
- Goi service merge san pham vao local storage.
- Tra ve ket qua nhap file.

Ham nghiep vu goi y:

```text
exportProductData()
validateDataFile(file)
importProductData(file)
mergeImportedProducts(products)
```

## 21. Goi y database schema

### products

```sql
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  barcode TEXT NOT NULL,
  name TEXT NOT NULL,
  price INTEGER NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX idx_products_barcode_created_at
ON products (barcode, created_at DESC);
```

`products.price` la gia mac dinh theo don vi dau tien, giu lai de tuong thich voi du lieu/file cu. Danh sach gia dung that su nam o bang `product_unit_prices`.

### product_unit_prices

```sql
CREATE TABLE product_unit_prices (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  product_id INTEGER NOT NULL,
  unit_name TEXT NOT NULL,
  price INTEGER NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (product_id) REFERENCES products(id)
);
```

Moi san pham can co it nhat mot dong trong `product_unit_prices`. Khi sua san pham, co the xoa va ghi lai danh sach don vi theo `sort_order`.

Neu muon giu database gon hon, co the them UNIQUE cho `barcode` va ap dung rule merge truoc khi ghi DB. Neu cho phep DB luu nhieu item cung `barcode`, moi cau query lay san pham hien hanh phai sap xep theo `created_at DESC`.

Query tim san pham hien hanh theo ma vach:

```sql
SELECT *
FROM products
WHERE barcode = ?
  AND is_active = 1
ORDER BY created_at DESC, updated_at DESC, id DESC
LIMIT 1;
```

### sales

```sql
CREATE TABLE sales (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  total_amount INTEGER NOT NULL,
  created_at TEXT NOT NULL
);
```

### sale_items

```sql
CREATE TABLE sale_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sale_id INTEGER NOT NULL,
  product_id INTEGER,
  barcode TEXT NOT NULL,
  name TEXT NOT NULL,
  unit_name TEXT NOT NULL DEFAULT 'Don vi',
  unit_price INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  line_total INTEGER NOT NULL,
  FOREIGN KEY (sale_id) REFERENCES sales(id)
);
```

### printer_settings

```sql
CREATE TABLE printer_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  connection_type TEXT NOT NULL,
  wifi_ip TEXT NOT NULL DEFAULT '',
  wifi_port INTEGER NOT NULL DEFAULT 9100,
  bluetooth_name TEXT NOT NULL DEFAULT '',
  bluetooth_address TEXT NOT NULL DEFAULT '',
  paper_width_chars INTEGER NOT NULL DEFAULT 32,
  updated_at TEXT NOT NULL
);
```

### store_settings

```sql
CREATE TABLE store_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  shop_name TEXT NOT NULL DEFAULT '',
  updated_at TEXT NOT NULL
);
```

## 22. Dieu kien hoan thanh phien ban dau

Phien ban dau duoc xem la dat yeu cau khi:

- Nguoi dung quet duoc ma vach san pham.
- Nguoi dung them duoc san pham voi ten, mot hoac nhieu don vi va gia tuong ung.
- San pham duoc luu local tren thiet bi.
- Dong app mo lai van con du lieu san pham.
- Nguoi dung quet ma vach khi ban hang va lay duoc ten/gia theo don vi.
- Nguoi dung quet QR code khi ban hang va lay duoc ten/gia theo don vi.
- Neu san pham co nhieu don vi, nguoi dung chon dung don vi truoc khi them vao don hang.
- Nguoi dung them nhieu san pham vao mot don hang.
- Ung dung tinh dung tong tien.
- App van dung duoc khi khong co internet.
- Nguoi dung xuat duoc file data san pham.
- Nguoi dung khac dang cai app co the mo file data va nhap vao may.
- Khi trung ma vach, ten va danh sach gia theo don vi lay theo item co `createdAt` moi hon.
- Nguoi dung cau hinh duoc may in WiFi bang IP/port.
- Nguoi dung cau hinh duoc may in Bluetooth da ghep doi.
- Nguoi dung in thu duoc hoa don.
- Sau khi hoan tat don hang, nguoi dung co the in hoa don hoac in lai hoa don vua ban.
- Nguoi dung nhap duoc ten tap hoa moi.
- App hien thi tieu de `Tap Hoa <Ten moi nhap>` sau khi luu ten.
- Hoa don in ra dung ten tap hoa da nhap.
