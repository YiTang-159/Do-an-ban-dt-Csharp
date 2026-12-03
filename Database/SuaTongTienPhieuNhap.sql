-- Đồng bộ lại TongTien của phiếu nhập = tổng ThanhTien các dòng chi tiết.
USE QuanLyBanDienThoai;
GO
UPDATE p SET TongTien = s.Tong
FROM PHIEUNHAPHANG p
JOIN (SELECT MaPN, SUM(ThanhTien) AS Tong FROM CHITIETPHIEUNHAPHANG GROUP BY MaPN) s ON s.MaPN = p.MaPN
WHERE p.TongTien <> s.Tong;
GO
SELECT MaPN, TongTien FROM PHIEUNHAPHANG ORDER BY MaPN DESC;
