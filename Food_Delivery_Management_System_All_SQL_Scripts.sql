/*
FOOD DELIVERY MANAGEMENT SYSTEM
MySQL Source Code & SQL Scripts
Group: G14 | Platform: MySQL 8.0

This file combines the Phase 3 schema, sample data and verification queries
with the Phase 4 cursors, procedures, functions and triggers.

INTEGRATION NOTES:
1. Phase 3 names the database food_delivery_management, while Phase 4 says
   food_delivery. This combined script consistently uses food_delivery_management.
2. Phase 4 uses the status value 'Confirmed', while the Phase 3 ORDERS ENUM
   originally listed 'Accepted'. The combined ENUM below includes both values
   so the Phase 4 routines can use the status names written in the report.
3. This is an assembled script based on the submitted project report. Run it
   in MySQL Workbench and verify results in your own MySQL instance.
*/

CREATE DATABASE IF NOT EXISTS food_delivery_management;
USE food_delivery_management;

-- =========================================================
-- PHASE 3: TABLE CREATION
-- =========================================================

CREATE TABLE CUSTOMER (
  Customer_ID INT AUTO_INCREMENT PRIMARY KEY,
  First_Name VARCHAR(50) NOT NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Email VARCHAR(150) NOT NULL UNIQUE,
  Phone VARCHAR(20) NOT NULL UNIQUE,
  Registration_Date DATE NOT NULL,
  Account_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
);

CREATE TABLE RESTAURANT (
  Restaurant_ID INT AUTO_INCREMENT PRIMARY KEY,
  Restaurant_Name VARCHAR(120) NOT NULL,
  Phone VARCHAR(20) NOT NULL,
  Email VARCHAR(150),
  Address VARCHAR(255) NOT NULL,
  Cuisine_Type VARCHAR(80) NOT NULL,
  Opening_Time TIME NOT NULL,
  Closing_Time TIME NOT NULL,
  Restaurant_Status ENUM('Open','Closed','Temporarily Unavailable')
    NOT NULL DEFAULT 'Open'
);

CREATE TABLE DELIVERY_PARTNER (
  DeliveryPartner_ID INT AUTO_INCREMENT PRIMARY KEY,
  First_Name VARCHAR(50) NOT NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Phone VARCHAR(20) NOT NULL UNIQUE,
  Vehicle_Type VARCHAR(50) NOT NULL,
  Vehicle_Number VARCHAR(30) NOT NULL,
  Partner_Status ENUM('Available','Busy','Inactive','Offline')
    NOT NULL DEFAULT 'Available',
  Joining_Date DATE NOT NULL
);

CREATE TABLE COUPON (
  Coupon_ID INT AUTO_INCREMENT PRIMARY KEY,
  Coupon_Code VARCHAR(50) NOT NULL UNIQUE,
  Description TEXT,
  Discount_Type ENUM('Percentage','Fixed') NOT NULL,
  Discount_Value DECIMAL(10,2) NOT NULL,
  Minimum_Order_Value DECIMAL(10,2) NOT NULL DEFAULT 0,
  Maximum_Discount DECIMAL(10,2),
  Start_Date DATE NOT NULL,
  End_Date DATE NOT NULL,
  Coupon_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
  CHECK (Discount_Value > 0),
  CHECK (Minimum_Order_Value >= 0),
  CHECK (Maximum_Discount IS NULL OR Maximum_Discount >= 0),
  CHECK (End_Date >= Start_Date)
);

CREATE TABLE ADDRESS (
  Address_ID INT AUTO_INCREMENT PRIMARY KEY,
  Customer_ID INT NOT NULL,
  House_Number VARCHAR(30) NOT NULL,
  Street VARCHAR(100) NOT NULL,
  Area VARCHAR(100) NOT NULL,
  City VARCHAR(60) NOT NULL,
  State VARCHAR(60) NOT NULL,
  Postal_Code VARCHAR(15) NOT NULL,
  Address_Type ENUM('Home','Work','Other') NOT NULL DEFAULT 'Home',
  FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE MENU (
  Menu_ID INT AUTO_INCREMENT PRIMARY KEY,
  Restaurant_ID INT NOT NULL,
  Menu_Name VARCHAR(100) NOT NULL,
  Description TEXT,
  Created_Date DATE NOT NULL,
  Menu_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
  FOREIGN KEY (Restaurant_ID) REFERENCES RESTAURANT(Restaurant_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE MENU_ITEM (
  MenuItem_ID INT AUTO_INCREMENT PRIMARY KEY,
  Menu_ID INT NOT NULL,
  Item_Name VARCHAR(120) NOT NULL,
  Description TEXT,
  Category VARCHAR(60) NOT NULL,
  Price DECIMAL(10,2) NOT NULL,
  Availability_Status ENUM('Available','Unavailable')
    NOT NULL DEFAULT 'Available',
  Preparation_Time INT NOT NULL,
  CHECK (Price > 0),
  CHECK (Preparation_Time > 0),
  FOREIGN KEY (Menu_ID) REFERENCES MENU(Menu_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE ORDERS (
  Order_ID INT AUTO_INCREMENT PRIMARY KEY,
  Customer_ID INT NOT NULL,
  Restaurant_ID INT NOT NULL,
  Address_ID INT NOT NULL,
  DeliveryPartner_ID INT NULL,
  Coupon_ID INT NULL,
  Order_DateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Order_Status ENUM('Placed','Accepted','Confirmed','Preparing','Ready',
    'Out for Delivery','Delivered','Cancelled','Rejected')
    NOT NULL DEFAULT 'Placed',
  Total_Amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  Delivery_Fee DECIMAL(10,2) NOT NULL DEFAULT 0,
  Discount_Amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  CHECK (Total_Amount >= 0),
  CHECK (Delivery_Fee >= 0),
  CHECK (Discount_Amount >= 0),
  FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (Restaurant_ID) REFERENCES RESTAURANT(Restaurant_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (Address_ID) REFERENCES ADDRESS(Address_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (DeliveryPartner_ID)
    REFERENCES DELIVERY_PARTNER(DeliveryPartner_ID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  FOREIGN KEY (Coupon_ID) REFERENCES COUPON(Coupon_ID)
    ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE ORDER_ITEM (
  OrderItem_ID INT AUTO_INCREMENT PRIMARY KEY,
  Order_ID INT NOT NULL,
  MenuItem_ID INT NOT NULL,
  Quantity INT NOT NULL,
  Unit_Price DECIMAL(10,2) NOT NULL,
  Subtotal DECIMAL(10,2)
    GENERATED ALWAYS AS (Quantity * Unit_Price) STORED,
  CHECK (Quantity > 0),
  CHECK (Unit_Price > 0),
  FOREIGN KEY (Order_ID) REFERENCES ORDERS(Order_ID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (MenuItem_ID) REFERENCES MENU_ITEM(MenuItem_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE PAYMENT (
  Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
  Order_ID INT NOT NULL,
  Payment_DateTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Amount DECIMAL(10,2) NOT NULL,
  Payment_Method ENUM('Card','UPI','Net Banking','Cash on Delivery')
    NOT NULL,
  Payment_Status ENUM('Pending','Successful','Failed','Refunded')
    NOT NULL DEFAULT 'Pending',
  Transaction_Reference VARCHAR(150),
  CHECK (Amount > 0),
  FOREIGN KEY (Order_ID) REFERENCES ORDERS(Order_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE REVIEW (
  Review_ID INT AUTO_INCREMENT PRIMARY KEY,
  Customer_ID INT NOT NULL,
  Restaurant_ID INT NOT NULL,
  Order_ID INT NOT NULL,
  Rating INT NOT NULL,
  Review_Text TEXT,
  Review_Date DATE NOT NULL,
  CHECK (Rating BETWEEN 1 AND 5),
  FOREIGN KEY (Customer_ID) REFERENCES CUSTOMER(Customer_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (Restaurant_ID) REFERENCES RESTAURANT(Restaurant_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (Order_ID) REFERENCES ORDERS(Order_ID)
    ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =========================================================
-- PHASE 3: SAMPLE DATA
-- =========================================================

INSERT INTO CUSTOMER
(First_Name, Last_Name, Email, Phone, Registration_Date, Account_Status)
VALUES
('Aarav','Sharma','aarav@example.com','9876500001','2026-01-10','Active'),
('Priya','Verma','priya@example.com','9876500002','2026-01-12','Active'),
('Rohan','Mehta','rohan@example.com','9876500003','2026-02-01','Active');

INSERT INTO RESTAURANT
(Restaurant_Name,Phone,Email,Address,Cuisine_Type,Opening_Time,Closing_Time)
VALUES
('Spice Garden','01140001001','spice@example.com','Sector 8, New Delhi','North Indian','10:00','23:00'),
('Pasta Corner','01140001002','pasta@example.com','Central Market, New Delhi','Italian','11:00','22:30');

INSERT INTO DELIVERY_PARTNER
(First_Name,Last_Name,Phone,Vehicle_Type,Vehicle_Number,Partner_Status,Joining_Date)
VALUES
('Kabir','Singh','9876500101','Motorcycle','DL01AB1234','Available','2025-08-01'),
('Meera','Joshi','9876500102','Scooter','DL02CD5678','Available','2025-09-15');

INSERT INTO COUPON
(Coupon_Code,Description,Discount_Type,Discount_Value,Minimum_Order_Value,
 Maximum_Discount,Start_Date,End_Date,Coupon_Status)
VALUES
('WELCOME50','Welcome discount','Percentage',10,199,50,
 '2026-01-01','2026-12-31','Active');

INSERT INTO ADDRESS
(Customer_ID,House_Number,Street,Area,City,State,Postal_Code,Address_Type)
VALUES
(1,'12','Park Road','Model Town','Delhi','Delhi','110009','Home'),
(2,'44','Lake View Road','Rohini','Delhi','Delhi','110085','Home'),
(3,'8','College Road','Pitampura','Delhi','Delhi','110034','Work');

INSERT INTO MENU
(Restaurant_ID,Menu_Name,Description,Created_Date,Menu_Status)
VALUES
(1,'Main Menu','Main food menu','2026-01-01','Active'),
(2,'Italian Menu','Pasta and sides','2026-01-01','Active');

INSERT INTO MENU_ITEM
(Menu_ID,Item_Name,Description,Category,Price,Availability_Status,Preparation_Time)
VALUES
(1,'Paneer Tikka','Grilled paneer','Starter',220,'Available',20),
(1,'Dal Makhani','Creamy lentils','Main Course',260,'Available',25),
(2,'White Sauce Pasta','Creamy pasta','Main Course',310,'Available',25);

INSERT INTO ORDERS
(Customer_ID,Restaurant_ID,Address_ID,DeliveryPartner_ID,Coupon_ID,
 Order_Status,Total_Amount,Delivery_Fee,Discount_Amount)
VALUES
(1,1,1,1,1,'Delivered',750,30,20),
(2,2,2,2,NULL,'Preparing',335,25,0);

INSERT INTO ORDER_ITEM (Order_ID,MenuItem_ID,Quantity,Unit_Price)
VALUES (1,1,1,220),(1,2,2,260),(2,3,1,310);

INSERT INTO PAYMENT
(Order_ID,Amount,Payment_Method,Payment_Status,Transaction_Reference)
VALUES
(1,520,'UPI','Successful','TXN-FD-1001'),
(2,335,'Card','Pending','TXN-FD-1002');

INSERT INTO REVIEW
(Customer_ID,Restaurant_ID,Order_ID,Rating,Review_Text,Review_Date)
VALUES
(1,1,1,5,'Good food and timely delivery','2026-02-10');

-- =========================================================
-- PHASE 3: SELECT / VERIFICATION QUERIES
-- =========================================================

-- Q1. Display orders with customer and restaurant names
SELECT o.Order_ID, CONCAT(c.First_Name,' ',c.Last_Name) AS Customer_Name,
       r.Restaurant_Name, o.Order_Status, o.Order_DateTime
FROM ORDERS o
JOIN CUSTOMER c ON c.Customer_ID = o.Customer_ID
JOIN RESTAURANT r ON r.Restaurant_ID = o.Restaurant_ID;

-- Q2. Display every item included in each order
SELECT oi.Order_ID, mi.Item_Name, oi.Quantity, oi.Unit_Price,
       oi.Subtotal
FROM ORDER_ITEM oi
JOIN MENU_ITEM mi ON mi.MenuItem_ID = oi.MenuItem_ID
ORDER BY oi.Order_ID, oi.OrderItem_ID;

-- Q3. Calculate the total payable amount for each order
SELECT o.Order_ID,
       COALESCE(SUM(oi.Subtotal),0) AS Items_Total,
       o.Delivery_Fee, o.Discount_Amount,
       COALESCE(SUM(oi.Subtotal),0) + o.Delivery_Fee
         - o.Discount_Amount AS Calculated_Total
FROM ORDERS o
LEFT JOIN ORDER_ITEM oi ON oi.Order_ID = o.Order_ID
GROUP BY o.Order_ID, o.Delivery_Fee, o.Discount_Amount;

-- Q4. Display payment history
SELECT p.Payment_ID, p.Order_ID, p.Amount, p.Payment_Method,
       p.Payment_Status, p.Payment_DateTime
FROM PAYMENT p
ORDER BY p.Order_ID, p.Payment_DateTime;

-- Q5. Calculate average restaurant rating
SELECT r.Restaurant_ID, r.Restaurant_Name,
       ROUND(AVG(rv.Rating),2) AS Average_Rating,
       COUNT(rv.Review_ID) AS Review_Count
FROM RESTAURANT r
LEFT JOIN REVIEW rv ON rv.Restaurant_ID = r.Restaurant_ID
GROUP BY r.Restaurant_ID, r.Restaurant_Name;

-- Q6. Find menu items that are currently available
SELECT mi.MenuItem_ID, mi.Item_Name, mi.Price, m.Menu_Name,
       r.Restaurant_Name
FROM MENU_ITEM mi
JOIN MENU m ON m.Menu_ID = mi.Menu_ID
JOIN RESTAURANT r ON r.Restaurant_ID = m.Restaurant_ID
WHERE mi.Availability_Status = 'Available';

-- Q7. Show customer delivery addresses
SELECT c.Customer_ID, c.First_Name, c.Last_Name,
       a.Address_ID, a.House_Number, a.Street, a.Area, a.City
FROM CUSTOMER c
JOIN ADDRESS a ON a.Customer_ID = c.Customer_ID;

-- Q8. Find orders with no assigned delivery partner
SELECT Order_ID, Order_Status, Order_DateTime
FROM ORDERS
WHERE DeliveryPartner_ID IS NULL;

-- Basic verification commands
SHOW TABLES;
DESCRIBE CUSTOMER;
DESCRIBE ORDERS;
DESCRIBE ORDER_ITEM;
SELECT * FROM CUSTOMER;
SELECT * FROM ORDERS;
SELECT * FROM ORDER_ITEM;
SELECT * FROM PAYMENT;
SELECT * FROM REVIEW;

-- =========================================================
-- PHASE 4: CURSOR 1 - RESTAURANT-WISE REVENUE REPORT
-- =========================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_cursor_restaurant_report$$
CREATE PROCEDURE sp_cursor_restaurant_report()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE rid INT;
  DECLARE rname VARCHAR(150);
  DECLARE cnt INT;
  DECLARE rev DECIMAL(12,2);

  DECLARE cur CURSOR FOR
    SELECT Restaurant_ID, Restaurant_Name
    FROM RESTAURANT ORDER BY Restaurant_ID;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    RESIGNAL;
  END;

  DROP TEMPORARY TABLE IF EXISTS tmp_restaurant_report;
  CREATE TEMPORARY TABLE tmp_restaurant_report(
    Restaurant_ID INT,
    Restaurant_Name VARCHAR(150),
    Total_Orders INT,
    Total_Order_Value DECIMAL(12,2)
  );

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO rid,rname;
    IF done=1 THEN
      LEAVE read_loop;
    END IF;

    SELECT COUNT(*),COALESCE(SUM(Total_Amount),0)
      INTO cnt,rev
    FROM ORDERS WHERE Restaurant_ID=rid;

    INSERT INTO tmp_restaurant_report
    VALUES(rid,rname,cnt,rev);
  END LOOP;
  CLOSE cur;

  SELECT * FROM tmp_restaurant_report ORDER BY Restaurant_ID;
END$$

-- =========================================================
-- PHASE 4: CURSOR 2 - PENDING ORDER FOLLOW-UP
-- =========================================================

DROP PROCEDURE IF EXISTS sp_cursor_pending_orders$$
CREATE PROCEDURE sp_cursor_pending_orders()
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE oid INT;
  DECLARE cname VARCHAR(120);
  DECLARE ost VARCHAR(30);
  DECLARE odt DATETIME;

  DECLARE cur CURSOR FOR
    SELECT o.Order_ID,CONCAT(c.First_Name,' ',c.Last_Name),
           o.Order_Status,o.Order_DateTime
    FROM ORDERS o
    JOIN CUSTOMER c ON c.Customer_ID=o.Customer_ID
    WHERE o.Order_Status IN ('Placed','Confirmed','Preparing')
    ORDER BY o.Order_DateTime;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    RESIGNAL;
  END;

  DROP TEMPORARY TABLE IF EXISTS tmp_pending_orders;
  CREATE TEMPORARY TABLE tmp_pending_orders(
    Order_ID INT,
    Customer_Name VARCHAR(120),
    Order_Status VARCHAR(30),
    Order_DateTime DATETIME
  );

  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO oid,cname,ost,odt;
    IF done=1 THEN
      LEAVE read_loop;
    END IF;
    INSERT INTO tmp_pending_orders VALUES(oid,cname,ost,odt);
  END LOOP;
  CLOSE cur;

  SELECT * FROM tmp_pending_orders ORDER BY Order_DateTime;
END$$

-- =========================================================
-- PHASE 4: PROCEDURE 1 - ASSIGN DELIVERY PARTNER
-- =========================================================

DROP PROCEDURE IF EXISTS sp_assign_delivery_partner$$
CREATE PROCEDURE sp_assign_delivery_partner(
  IN p_order_id INT,
  IN p_partner_id INT,
  OUT p_message VARCHAR(200)
)
BEGIN
  DECLARE v_status VARCHAR(30);
  DECLARE v_partner_status VARCHAR(30);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_message='Assignment failed; transaction rolled back.';
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT Order_Status INTO v_status
  FROM ORDERS WHERE Order_ID=p_order_id FOR UPDATE;

  SELECT Partner_Status INTO v_partner_status
  FROM DELIVERY_PARTNER
  WHERE DeliveryPartner_ID=p_partner_id FOR UPDATE;

  IF v_status NOT IN ('Placed','Confirmed','Preparing') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Order is not eligible for assignment';
  END IF;

  IF v_partner_status <> 'Available' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Delivery partner is not available';
  END IF;

  UPDATE ORDERS
  SET DeliveryPartner_ID=p_partner_id
  WHERE Order_ID=p_order_id;

  UPDATE DELIVERY_PARTNER
  SET Partner_Status='Busy'
  WHERE DeliveryPartner_ID=p_partner_id;

  COMMIT;
  SET p_message='Delivery partner assigned successfully.';
END$$

-- =========================================================
-- PHASE 4: PROCEDURE 2 - UPDATE ORDER STATUS
-- =========================================================

DROP PROCEDURE IF EXISTS sp_update_order_status$$
CREATE PROCEDURE sp_update_order_status(
  IN p_order_id INT,
  IN p_new_status VARCHAR(30),
  OUT p_message VARCHAR(200)
)
BEGIN
  DECLARE v_old_status VARCHAR(30);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_message='Order status update failed.';
    RESIGNAL;
  END;

  START TRANSACTION;

  SELECT Order_Status INTO v_old_status
  FROM ORDERS WHERE Order_ID=p_order_id FOR UPDATE;

  IF p_new_status NOT IN
    ('Placed','Confirmed','Preparing','Out for Delivery','Delivered','Cancelled') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Invalid order status';
  END IF;

  IF v_old_status IN ('Delivered','Cancelled') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Completed/cancelled order cannot be changed';
  END IF;

  UPDATE ORDERS
  SET Order_Status=p_new_status
  WHERE Order_ID=p_order_id;

  COMMIT;
  SET p_message='Order status updated successfully.';
END$$

-- =========================================================
-- PHASE 4: FUNCTION 1 - ORDER ITEMS TOTAL
-- =========================================================

DROP FUNCTION IF EXISTS fn_order_items_total$$
CREATE FUNCTION fn_order_items_total(p_order_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(12,2) DEFAULT 0;
  DECLARE v_exists INT DEFAULT 0;

  IF p_order_id IS NULL OR p_order_id<=0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Order ID must be positive';
  END IF;

  SELECT COUNT(*) INTO v_exists
  FROM ORDERS WHERE Order_ID=p_order_id;

  IF v_exists=0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Order does not exist';
  END IF;

  SELECT COALESCE(SUM(Subtotal),0) INTO v_total
  FROM ORDER_ITEM WHERE Order_ID=p_order_id;

  RETURN v_total;
END$$

-- =========================================================
-- PHASE 4: FUNCTION 2 - COUPON DISCOUNT
-- =========================================================

DROP FUNCTION IF EXISTS fn_coupon_discount$$
CREATE FUNCTION fn_coupon_discount(
  p_coupon_id INT,
  p_order_amount DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_type VARCHAR(20);
  DECLARE v_value DECIMAL(10,2);
  DECLARE v_min DECIMAL(10,2);
  DECLARE v_max DECIMAL(10,2);
  DECLARE v_status VARCHAR(20);
  DECLARE v_start DATE;
  DECLARE v_end DATE;
  DECLARE v_discount DECIMAL(10,2) DEFAULT 0;
  DECLARE missing INT DEFAULT 0;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET missing=1;

  IF p_order_amount IS NULL OR p_order_amount<0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Invalid order amount';
  END IF;

  SELECT Discount_Type,Discount_Value,Minimum_Order_Value,Maximum_Discount,
         Coupon_Status,Start_Date,End_Date
  INTO v_type,v_value,v_min,v_max,v_status,v_start,v_end
  FROM COUPON WHERE Coupon_ID=p_coupon_id;

  IF missing=1 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Coupon does not exist';
  END IF;

  IF v_status<>'Active' OR CURDATE()<v_start OR CURDATE()>v_end
     OR p_order_amount<v_min THEN
    RETURN 0.00;
  END IF;

  IF v_type='Percentage' THEN
    SET v_discount=p_order_amount*v_value/100;
  ELSEIF v_type='Fixed' THEN
    SET v_discount=v_value;
  ELSE
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Unsupported discount type';
  END IF;

  IF v_max IS NOT NULL AND v_max>0 AND v_discount>v_max THEN
    SET v_discount=v_max;
  END IF;

  IF v_discount>p_order_amount THEN
    SET v_discount=p_order_amount;
  END IF;

  RETURN ROUND(v_discount,2);
END$$

-- =========================================================
-- PHASE 4: TRIGGER 1 - VALIDATE ADDRESS OWNERSHIP
-- =========================================================

DROP TRIGGER IF EXISTS trg_validate_order_address$$
CREATE TRIGGER trg_validate_order_address
BEFORE INSERT ON ORDERS FOR EACH ROW
BEGIN
  DECLARE v_owner INT DEFAULT NULL;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_owner=NULL;

  SELECT Customer_ID INTO v_owner
  FROM ADDRESS
  WHERE Address_ID=NEW.Address_ID;

  IF v_owner IS NULL OR v_owner<>NEW.Customer_ID THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT='Selected address does not belong to this customer';
  END IF;
END$$

-- =========================================================
-- PHASE 4: TRIGGER 2 - AUDIT ORDER STATUS CHANGES
-- =========================================================

CREATE TABLE IF NOT EXISTS ORDER_STATUS_AUDIT(
  Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
  Order_ID INT NOT NULL,
  Old_Status VARCHAR(30) NOT NULL,
  New_Status VARCHAR(30) NOT NULL,
  Changed_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY(Order_ID) REFERENCES ORDERS(Order_ID) ON DELETE CASCADE
)$$

DROP TRIGGER IF EXISTS trg_audit_order_status$$
CREATE TRIGGER trg_audit_order_status
AFTER UPDATE ON ORDERS FOR EACH ROW
BEGIN
  IF NOT (OLD.Order_Status <=> NEW.Order_Status) THEN
    INSERT INTO ORDER_STATUS_AUDIT
      (Order_ID,Old_Status,New_Status,Changed_At)
    VALUES(NEW.Order_ID,OLD.Order_Status,NEW.Order_Status,NOW());
  END IF;
END$$

DELIMITER ;

-- =========================================================
-- PHASE 4: PROGRAM EXECUTION / TEST COMMANDS
-- Run these separately when you want to test the programs.
-- Check real AUTO_INCREMENT IDs before using example IDs.
-- =========================================================

-- CALL sp_cursor_restaurant_report();
-- CALL sp_cursor_pending_orders();

-- SET @msg='';
-- CALL sp_assign_delivery_partner(1,1,@msg);
-- SELECT @msg;

-- SET @msg='';
-- CALL sp_update_order_status(1,'Delivered',@msg);
-- SELECT @msg;

-- SELECT fn_order_items_total(1) AS Items_Total;
-- SELECT fn_coupon_discount(1,750.00) AS Discount_Amount;

-- Trigger 2 test (choose an order/status appropriate to your data):
-- UPDATE ORDERS SET Order_Status='Preparing' WHERE Order_ID=2;
-- SELECT * FROM ORDER_STATUS_AUDIT
-- WHERE Order_ID=2 ORDER BY Audit_ID DESC;

-- Final verification
SHOW TABLES;
