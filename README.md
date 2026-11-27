# Xúc xắc điện tử 8051

Đồ án CNPM Nhúng · Nhóm 5

Ở trạng thái chờ, các đoạn LED sáng lần lượt. Nhấn rồi nhả nút để gieo. LED chạy ba vòng từ 1 đến 6 với tốc độ chậm dần, giữ kết quả khoảng 3 giây rồi quay lại chờ.

## Demo trên SimulIDE

1. Giải nén toàn bộ thư mục. Để `ProjectCNPMN.sim1` và `dice_8051.hex` cạnh nhau.
2. Mở `ProjectCNPMN.sim1` bằng **SimulIDE 1.1.0-SR2**. Log dưới mạch sẽ báo **Firmware successfully loaded**. Nếu cần nạp lại, nhấp phải vào chip **8051-1**, chọn **Load firmware** và mở `dice_8051.hex`.
3. Bật mô phỏng bằng nút **Power** trên thanh công cụ. Nhấn rồi nhả nút vuông nhỏ dưới chip, nối với P3.2. Có thể cuộn chuột để phóng to mạch.
4. Đợi LED quay về trạng thái chờ rồi gieo lần tiếp theo.

## Tệp dự án

| Tệp | Vai trò |
|---|---|
| `main.asm` | Khởi tạo chip, điều khiển hiệu ứng quay và giữ kết quả |
| `display.asm` | Bảng mã LED, trễ bằng Timer1, hiệu ứng chờ và chống rung |
| `input.asm` | Khởi tạo Timer0 và chọn số từ 1 đến 6 |
| `quy_uoc.inc` | Địa chỉ thanh ghi, chân nút và các hằng số thời gian |
| `dice_8051.hex` | Firmware Intel HEX nạp trực tiếp vào SimulIDE |
| `ProjectCNPMN.sim1` | Mạch mô phỏng |
| `python/dice_8051_sim.py` | Giao diện LED, thống kê và nhập mẫu CSV/TXT |

## Mạch và luồng hoạt động

- **8051 ở 12 MHz.** Timer0 và Timer1 đều ở mode 1, đếm bằng xung nội. SimulIDE cấp xung mô phỏng theo thuộc tính **Frequency** của chip. EA ở mức cao và RST ở mức thấp khi chạy.
- **LED 7 đoạn cathode chung.** P1.0–P1.6 đi qua bảy buffer không đảo và bảy điện trở 300 Ω riêng đến các đoạn a–g. Chân cathode chung nối GND.
- **Nút nhấn tích cực mức thấp.** P3.2 được kéo lên 5 V qua 10 kΩ. Nhấn nút đưa P3.2 xuống GND.
- **Chống rung bằng phần mềm.** Firmware đọc P3.2 khoảng mỗi 1 ms. Khi thấy đủ 20 mẫu thấp liên tiếp, firmware chốt số. Sau 20 mẫu cao liên tiếp, hiệu ứng quay bắt đầu. Nút bị giữ trong lúc quay hoặc hiển thị kết quả phải được nhả ổn định trước lần gieo tiếp theo.
- **Thời gian.** Mỗi bước quay bắt đầu từ 40 ms rồi tăng 12 ms, đến 244 ms ở bước cuối. Với 18 bước, tổng thời gian quay xấp xỉ 2,6 giây. Thời gian giữ kết quả khoảng 3 giây theo đồng hồ mô phỏng.

## Chọn số bằng Timer0

Đọc TH0, TL0 rồi kiểm tra lại TH0 để lấy được giá trị 16 bit nhất quán. Bốn giá trị từ 65.532 đến 65.535 được bỏ qua. Với giá trị hợp lệ, mặt xúc xắc được tính bằng `(Timer0 mod 6) + 1`.

Trong 65.532 giá trị hợp lệ, có đúng 10.922 giá trị cho mỗi mặt. Tỷ lệ lý thuyết 16,667% áp dụng khi đầu vào được lấy mẫu đều và độc lập. Thời điểm nhấn và nhịp kiểm tra nút quyết định mẫu trên chip, còn Python lấy mẫu giả ngẫu nhiên để so sánh hai công thức. Dữ liệu SimulIDE có thể nhập riêng vào biểu đồ để đối chiếu.

## Chạy phần Python trên Windows

Mở PowerShell trong thư mục đã giải nén và dùng Python 3.10 trở lên. Giao diện dùng Tkinter có trong bộ cài Python Windows thông thường.

```powershell
python .\python\dice_8051_sim.py
python .\python\dice_8051_sim.py --trials 100000 --seed 8051 --no-gui
python .\python\dice_8051_sim.py --samples .\ket_qua.csv
```

File mẫu chỉ gồm các số 1–6, phân tách bằng dấu phẩy hoặc xuống dòng. Có thể mở file từ nút **Tải kết quả SimulIDE…**. Biểu đồ tự mở rộng trục phần trăm để hiển thị được cả mẫu nhỏ có tỷ lệ cao, ví dụ file gồm `1,1,2`.

## Build lại bằng Keil µVision

1. Tạo project C51 cho **AT89C51** tại thư mục chứa mã nguồn. Nếu Keil hỏi thêm `STARTUP.A51`, chọn **No** vì mã nguồn đã có điểm khởi động ở địa chỉ 0000H.
2. Chỉ thêm `main.asm` vào nhóm tệp nguồn. File này tự chèn `quy_uoc.inc`, `display.asm` và `input.asm`.
3. Trong **Options for Target → Output**, bật **Create HEX File**, đặt tên đầu ra **dice_8051**, rồi **Rebuild all target files**.
4. Nạp file HEX vừa build vào chip trong SimulIDE. Để mạch tự tìm đúng file, đặt HEX cạnh file `.sim1` với tên `dice_8051.hex`.

## Kiểm tra khi demo

| Thao tác | Kết quả mong đợi |
|---|---|
| Bật mô phỏng | LED chạy lần lượt các đoạn a–f |
| Nhấn rồi giữ nút | Chưa bắt đầu quay |
| Nhả nút | LED quay ba vòng rồi hiện đúng một mặt từ 1 đến 6 |
| Giữ nút khi LED đang quay | Không phát sinh lần gieo thứ hai |
| Đợi hết thời gian hiển thị | LED về trạng thái chờ và sẵn sàng cho lượt tiếp theo sau khi nút được nhả |
| Python với file mẫu `1,1,2` | Hai cột mẫu hiện đúng tỷ lệ 66,67% và 33,33% |

## Phân công theo bản gốc

Kim phụ trách chương trình chính, hiệu ứng quay và ghép code. Khoa phụ trách hiển thị, thời gian trễ và hiệu ứng chờ. Cường phụ trách phần random. Kim và nhóm cùng kiểm tra mạch SimulIDE. Toản phụ trách phần Python.
