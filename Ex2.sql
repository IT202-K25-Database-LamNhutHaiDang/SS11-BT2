CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Inventory (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0
);

INSERT INTO Inventory (item_id, item_name, stock_quantity) VALUES
(10, 'Khau trang y te N95', 1000),
(11, 'Gang tay vo trung', 500),
(12, 'Dung dich sat khuan', 200);

DELIMITER //

CREATE PROCEDURE AddInventory(
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    UPDATE Inventory
    SET stock_quantity = stock_quantity + p_quantity
    WHERE item_id = p_item_id;
END //

DELIMITER ;

-- Tái hiện lỗi hệ thống:
-- Nhân viên nhập nhầm số lượng âm (-500)
-- làm hệ thống tự động trừ vào tồn kho hiện tại

CALL AddInventory(10, -500);

SELECT item_id, item_name, stock_quantity
FROM Inventory
WHERE item_id = 10;

-- Nguyên nhân lỗi:
-- Procedure cũ không kiểm tra dữ liệu đầu vào
-- nên UPDATE vẫn cộng trực tiếp với số âm làm giảm tồn kho

DROP PROCEDURE IF EXISTS AddInventory;

DELIMITER //

CREATE PROCEDURE AddInventory(
    IN p_item_id INT,
    IN p_quantity INT
)
BEGIN
    IF p_quantity > 0 THEN

        UPDATE Inventory
        SET stock_quantity = stock_quantity + p_quantity
        WHERE item_id = p_item_id;

    END IF;
END //

DELIMITER ;

-- Kiểm thử hợp lệ:
-- Nhập thêm 200 sản phẩm vào kho

CALL AddInventory(10, 200);

SELECT item_id, item_name, stock_quantity
FROM Inventory
WHERE item_id = 10;

-- Kiểm thử không hợp lệ:
-- Nhập số lượng âm sẽ không được cập nhật

CALL AddInventory(10, -300);

SELECT item_id, item_name, stock_quantity
FROM Inventory
WHERE item_id = 10;