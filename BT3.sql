-- PHAN 1: TAO BANG LOG
CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    status_change VARCHAR(20),
    difference_amount DECIMAL(10,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- PHAN 2: TAO TRIGGER KIEM TRA VA GHI LOG
DROP TRIGGER IF EXISTS TrackMedicinePriceChanges;

DELIMITER //
CREATE TRIGGER TrackMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_difference DECIMAL(10,2);
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;
    IF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN
            SET v_status = 'TANG GIA';
            SET v_difference = NEW.price - OLD.price;
        ELSE
            SET v_status = 'GIAM GIA';
            SET v_difference = OLD.price - NEW.price;
        END IF;
        INSERT INTO Price_Changes_Log (
            medicine_id,
            old_price,
            new_price,
            status_change,
            difference_amount
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            v_status,
            v_difference
        );
    END IF;
END //

DELIMITER ;

-- PHAN 3: KIEM THU
UPDATE Medicines
SET price = 150000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = 120000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock = 500
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;