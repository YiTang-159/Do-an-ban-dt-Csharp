-- Sửa TongTien = 0 của hóa đơn. Chạy trên database QuanLyBanDienThoai. Chạy lại nhiều lần vẫn an toàn.
USE QuanLyBanDienThoai;
GO

-- 1. Đảm bảo trigger tự đồng bộ TongTien tồn tại (để hóa đơn mới không bị 0 nữa)
CREATE OR ALTER TRIGGER TR_CTHD_DongBoTongTien ON CHITIETHOADON
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE h SET TongTien = ISNULL((SELECT SUM(c.ThanhTien) FROM CHITIETHOADON c WHERE c.MaHD = h.MaHD), 0)
    FROM HOADON h
    WHERE h.MaHD IN (SELECT MaHD FROM inserted UNION SELECT MaHD FROM deleted);
END;
GO

-- 2. Tính lại TongTien cho mọi hóa đơn đang có dòng chi tiết
UPDATE h SET TongTien = s.Tong
FROM HOADON h
JOIN (SELECT MaHD, SUM(ThanhTien) AS Tong FROM CHITIETHOADON GROUP BY MaHD) s ON s.MaHD = h.MaHD
WHERE h.TongTien <> s.Tong;
GO

-- 3. Hóa đơn vẫn bằng 0 = hóa đơn không có dòng chi tiết nào (kỳ vọng: không có dòng)
SELECT h.MaHD, h.NgayLap, h.TongTien
FROM HOADON h
WHERE h.TongTien = 0;
GO

-- 4. Kiểm tra tổng cuối (kỳ vọng: 0 dòng lệch)
SELECT * FROM vw_DoiSoatTongTien;
SELECT COUNT(*) AS SoHoaDon, SUM(TongTien) AS TongDoanhThu FROM HOADON;
GO

/* 5. NẾU bước 3 còn hóa đơn rỗng, chọn MỘT trong hai cách:
   (a) Xóa hóa đơn rỗng (không có chi tiết nên không ảnh hưởng tồn kho):
       DELETE FROM HOADON WHERE TongTien = 0 AND NOT EXISTS (SELECT 1 FROM CHITIETHOADON c WHERE c.MaHD = HOADON.MaHD);
       (nếu vướng khóa ngoại BAOHANH thì báo lại)
   (b) Giữ lại và thêm 1 dòng chi tiết thủ công cho từng hóa đơn.
*/
