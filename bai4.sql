-- IN
	-- p_patient_id (INT) - Mã bệnh nhân
    -- p_amount (DECIMAL) - Số tiền cần thanh toán
-- OUT
	-- p_status_message (VARCHAR) - Chuỗi thông báo trạng thái giao dịch
    
-- So sánh: 
-- Tiêu chí				1						2 
-- Độ phức tạp			Cao						Thấp
-- Quản lý thông báo	Kém						Tốt
-- Hiệu năng			Hao tốn tài nguyên		Tối ưu

-- Code
DELIMITER //

DROP PROCEDURE IF EXISTS ProcessPayment //

CREATE PROCEDURE ProcessPayment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_balance DECIMAL(18,2) DEFAULT 0;

    IF p_amount <= 0 THEN
        SET p_status_message = 'LỖI: Số tiền thanh toán không hợp lệ (phải > 0).';
    ELSE
        START TRANSACTION;

        SELECT balance INTO v_current_balance
        FROM Wallets
        WHERE patient_id = p_patient_id;

        IF v_current_balance < p_amount THEN
            ROLLBACK;
            SET p_status_message = 'LỖI: Số dư ví không đủ để thực hiện thanh toán.';
        ELSE
            UPDATE Wallets 
            SET balance = balance - p_amount 
            WHERE patient_id = p_patient_id;

            UPDATE Patient_Invoices 
            SET total_due = total_due - p_amount 
            WHERE patient_id = p_patient_id;

            COMMIT;
            SET p_status_message = 'THÀNH CÔNG: Thanh toán hoàn tất, đã trừ ví và giảm nợ.';
        END IF;
    END IF;

END //

DELIMITER ;

SET @status_message = '';
CALL pay_money(1, 100000, @status_message);

CALL pay_money(2, 50000, @status_message);

CALL pay_money(1, -50000, @status_message);
SELECT @status_message;
