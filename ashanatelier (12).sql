-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2025 at 02:41 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ashanatelier`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_calculate_late_fee` (IN `p_rental_id` INT)   BEGIN
  DECLARE days_late INT DEFAULT 0;
  DECLARE daily_rate DECIMAL(10,2);
  DECLARE total_fee DECIMAL(10,2);

  SELECT DATEDIFF(return_date, rental_end_date), oi.price
  INTO days_late, daily_rate
  FROM rental r
  JOIN orderitem oi ON oi.order_item_id = r.order_item_id
  WHERE r.rental_id = p_rental_id;

  IF days_late > 0 THEN
    SET total_fee = daily_rate * 0.05 * days_late;
    UPDATE rental
    SET late_fee = total_fee
    WHERE rental_id = p_rental_id;
  END IF;
  
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_calculate_total` (IN `p_order_id` INT)   BEGIN
    DECLARE total DECIMAL(10,2);

    SELECT 
        SUM(
            CASE 
                -- ถ้าเป็นออเดอร์เช่าชุด
                WHEN o.order_type = 'Rental' THEN
                    -- คำนวณจำนวนวันเช่า
                    oi.price
                    * GREATEST(
                        DATEDIFF(
                            COALESCE(r.return_date, r.rental_end_date),
                            r.rental_start_date
                        ) + 1,
                        1
                    )
                -- ถ้าเป็น Made-to-order / Made-for-rent ใช้ price * quantity ปกติ
                ELSE
                    oi.price * oi.quantity
            END
        ) INTO total
    FROM orderitem oi
    JOIN orders o      ON o.order_id = oi.order_id
    LEFT JOIN rental r ON r.order_item_id = oi.order_item_id
    WHERE oi.order_id = p_order_id;

    UPDATE `orders`
    SET total_amount = total
    WHERE order_id = p_order_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_login_check` (IN `p_username` VARCHAR(50), IN `p_password` VARCHAR(255), IN `p_key` VARCHAR(50))   BEGIN
    -- คืนค่า user_id, role และถอดรหัสชื่อ/อีเมลส่งกลับไปให้ PHP
    SELECT 
        user_id, 
        username, 
        role,
        CAST(AES_DECRYPT(full_name, p_key) AS CHAR) AS full_name,
        CAST(AES_DECRYPT(email, p_key) AS CHAR) AS email
    FROM ashanatelier.user 
    WHERE username = p_username 
      AND password = p_password;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_monthly_sales` (IN `p_year` INT, IN `p_month` INT)   BEGIN
    SELECT
        order_type,
        COUNT(*) AS order_count,
        SUM(total_amount) AS revenue
    FROM orders
    WHERE YEAR(order_date) = p_year
      AND MONTH(order_date) = p_month
      AND status = 'Completed'
    GROUP BY order_type;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `collection`
--

CREATE TABLE `collection` (
  `collection_id` int(11) NOT NULL,
  `collection_name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `season` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `collection`
--

INSERT INTO `collection` (`collection_id`, `collection_name`, `description`, `season`, `created_at`, `updated_at`) VALUES
(1, 'Eternal Bloom', 'A spring line inspired by Thai floral motifs.', 'Spring2025', '2025-11-13 05:34:41', '2025-11-13 05:34:41'),
(2, 'Moonlight Sonata', 'A dramatic fall/winter collection with deep textures.', 'Winter2025', '2025-11-13 05:34:41', '2025-11-13 07:43:23'),
(3, 'Siam Classic Heritage', 'A dramatic fall collection with timeless silhouettes with Thai silk accents.', 'Fall2025', '2025-11-13 05:34:41', '2025-11-13 05:34:41'),
(4, 'Velvet Dawn', 'A summer line inspired by resort-ready gowns with airy movement.', 'Summer2025', '2025-11-13 05:34:41', '2025-11-13 05:34:41'),
(5, 'Custom-made', 'A special design from our customers that have a unique design.', ' ', '2025-11-13 05:34:41', '2025-11-13 05:34:41');

-- --------------------------------------------------------

--
-- Table structure for table `customermeasurement`
--

CREATE TABLE `customermeasurement` (
  `measurement_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `height` decimal(5,2) DEFAULT NULL,
  `weight` decimal(5,2) DEFAULT NULL,
  `bust` decimal(5,2) DEFAULT NULL,
  `waist` decimal(5,2) DEFAULT NULL,
  `hip` decimal(5,2) DEFAULT NULL,
  `dress_size` varchar(10) DEFAULT NULL,
  `record_date` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customermeasurement`
--

INSERT INTO `customermeasurement` (`measurement_id`, `user_id`, `height`, `weight`, `bust`, `waist`, `hip`, `dress_size`, `record_date`) VALUES
(1, 5, 165.00, 52.00, 84.00, 64.00, 90.00, 'M', '2025-11-13 12:34:28'),
(2, 6, 160.00, 55.00, 88.00, 68.00, 94.00, 'XL', '2025-11-13 12:34:28'),
(3, 7, 158.00, 48.00, 82.00, 62.00, 88.00, 'XS', '2025-11-13 12:34:28'),
(4, 8, 163.00, 50.00, 86.00, 66.00, 92.00, 'S', '2025-11-13 12:34:28'),
(5, 9, 168.00, 56.00, 90.00, 70.00, 96.00, 'M', '2025-11-13 12:34:28'),
(6, 10, 162.00, 49.00, 83.00, 63.00, 88.00, 'S', '2025-11-13 12:34:28'),
(7, 11, 159.00, 51.00, 85.00, 65.00, 91.00, 'S', '2025-11-13 12:34:28'),
(8, 12, 166.00, 54.00, 87.00, 67.00, 93.00, 'M', '2025-11-13 12:34:28'),
(9, 13, 157.00, 47.00, 81.00, 61.00, 87.00, 'XS', '2025-11-13 12:34:28'),
(10, 14, 164.00, 53.00, 89.00, 69.00, 95.00, 'M', '2025-11-13 12:34:28'),
(11, 15, 161.00, 50.00, 84.00, 64.00, 90.00, 'S', '2025-11-13 12:34:28'),
(12, 16, 160.00, 48.00, 82.00, 62.00, 88.00, 'XS', '2025-11-13 12:34:28'),
(13, 17, 167.00, 55.00, 88.00, 68.00, 94.00, 'M', '2025-11-13 12:34:28'),
(14, 18, 162.00, 52.00, 86.00, 66.00, 92.00, 'S', '2025-11-13 12:34:28'),
(15, 19, 169.00, 56.00, 90.00, 70.00, 96.00, 'M', '2025-11-13 12:34:28');

--
-- Triggers `customermeasurement`
--
DELIMITER $$
CREATE TRIGGER `after_insert_customermeasurement_update_mfr_size` AFTER INSERT ON `customermeasurement` FOR EACH ROW BEGIN
    -- ถ้ามี made-for-rent dress ที่ใช้ measurement_id นี้
    -- ให้ sync size_snapshot ตาม dress_size ที่เพิ่งบันทึก
    UPDATE made_for_rent_dress m
    SET m.size_snapshot = NEW.dress_size
    WHERE m.measurement_id = NEW.measurement_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `after_update_customermeasurement_update_mfr_size` AFTER UPDATE ON `customermeasurement` FOR EACH ROW BEGIN
    -- ทำเฉพาะตอน size เปลี่ยนจริง ๆ
    IF NEW.dress_size <> OLD.dress_size THEN
        UPDATE made_for_rent_dress m
        SET m.size_snapshot = NEW.dress_size
        WHERE m.measurement_id = NEW.measurement_id;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `dress_for_rent`
--

CREATE TABLE `dress_for_rent` (
  `dfr_id` int(11) NOT NULL,
  `dress_name` varchar(100) NOT NULL,
  `size` enum('XS','S','M','L','XL') NOT NULL,
  `color` varchar(50) NOT NULL,
  `style` varchar(50) NOT NULL,
  `fabric_type` varchar(100) NOT NULL,
  `embellishment` varchar(150) NOT NULL,
  `price_rental` decimal(10,2) NOT NULL,
  `availability_status` enum('Available','Reserved','Rented','Unavailable') DEFAULT 'Available',
  `collection_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dress_for_rent`
--

INSERT INTO `dress_for_rent` (`dfr_id`, `dress_name`, `size`, `color`, `style`, `fabric_type`, `embellishment`, `price_rental`, `availability_status`, `collection_id`) VALUES
(1, 'Eternal Bloom 01', 'XS', 'Soft Ivory', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 23000.00, 'Available', 1),
(2, 'Eternal Bloom 02', 'XS', 'Soft Ivory', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 24500.00, 'Available', 1),
(3, 'Eternal Bloom 03', 'XS', 'Champagne Blush', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 23500.00, 'Available', 1),
(4, 'Eternal Bloom 04', 'XS', 'Champagne Blush', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 25000.00, 'Available', 1),
(5, 'Eternal Bloom 01', 'S', 'Soft Ivory', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 25000.00, 'Rented', 1),
(6, 'Eternal Bloom 02', 'S', 'Soft Ivory', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 26500.00, 'Available', 1),
(7, 'Eternal Bloom 03', 'S', 'Champagne Blush', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 25500.00, 'Available', 1),
(8, 'Eternal Bloom 04', 'S', 'Champagne Blush', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 27000.00, 'Available', 1),
(9, 'Eternal Bloom 01', 'M', 'Soft Ivory', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 27000.00, 'Available', 1),
(10, 'Eternal Bloom 02', 'M', 'Soft Ivory', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 29000.00, 'Available', 1),
(11, 'Eternal Bloom 03', 'M', 'Champagne Blush', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 27500.00, 'Available', 1),
(12, 'Eternal Bloom 04', 'M', 'Champagne Blush', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 29500.00, 'Available', 1),
(13, 'Eternal Bloom 01', 'L', 'Soft Ivory', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 29500.00, 'Available', 1),
(14, 'Eternal Bloom 02', 'L', 'Soft Ivory', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 31500.00, 'Available', 1),
(15, 'Eternal Bloom 03', 'L', 'Champagne Blush', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 30000.00, 'Available', 1),
(16, 'Eternal Bloom 04', 'L', 'Champagne Blush', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 32000.00, 'Available', 1),
(17, 'Eternal Bloom 01', 'XL', 'Soft Ivory', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 32000.00, 'Available', 1),
(18, 'Eternal Bloom 02', 'XL', 'Soft Ivory', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 34000.00, 'Available', 1),
(19, 'Eternal Bloom 03', 'XL', 'Champagne Blush', 'A-Line', 'French Floral Lace', 'Pearl & Crystal Beading', 32500.00, 'Available', 1),
(20, 'Eternal Bloom 04', 'XL', 'Champagne Blush', 'Ball Gown', 'French Floral Lace', 'Pearl & Crystal Beading', 34500.00, 'Rented', 1),
(21, 'Moonlight Sonata 01', 'XS', 'Diamond White', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 26000.00, 'Available', 2),
(22, 'Moonlight Sonata 02', 'XS', 'Diamond White', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 26800.00, 'Available', 2),
(23, 'Moonlight Sonata 03', 'XS', 'Frosted Silver', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 27500.00, 'Available', 2),
(24, 'Moonlight Sonata 04', 'XS', 'Frosted Silver', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 28000.00, 'Available', 2),
(25, 'Moonlight Sonata 01', 'S', 'Diamond White', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 28000.00, 'Available', 2),
(26, 'Moonlight Sonata 02', 'S', 'Diamond White', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 28800.00, 'Available', 2),
(27, 'Moonlight Sonata 03', 'S', 'Frosted Silver', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 29500.00, 'Available', 2),
(28, 'Moonlight Sonata 04', 'S', 'Frosted Silver', 'A-Line', 'Satin & Lace Overlay', 'Swarovski IceBeads', 30000.00, 'Available', 2),
(29, 'Moonlight Sonata 01', 'M', 'Diamond White', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 30500.00, 'Available', 2),
(30, 'Moonlight Sonata 02', 'M', 'Diamond White', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 31500.00, 'Available', 2),
(31, 'Moonlight Sonata 03', 'M', 'Frosted Silver', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 32000.00, 'Available', 2),
(32, 'Moonlight Sonata 04', 'M', 'Frosted Silver', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 33000.00, 'Available', 2),
(33, 'Moonlight Sonata 01', 'L', 'Diamond White', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 33500.00, 'Available', 2),
(34, 'Moonlight Sonata 02', 'L', 'Diamond White', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 34500.00, 'Available', 2),
(35, 'Moonlight Sonata 03', 'L', 'Frosted Silver', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 35000.00, 'Available', 2),
(36, 'Moonlight Sonata 04', 'L', 'Frosted Silver', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 36000.00, 'Available', 2),
(37, 'Moonlight Sonata 01', 'XL', 'Diamond White', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 36500.00, 'Available', 2),
(38, 'Moonlight Sonata 02', 'XL', 'Diamond White', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 37500.00, 'Available', 2),
(39, 'Moonlight Sonata 03', 'XL', 'Frosted Silver', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 38000.00, 'Available', 2),
(40, 'Moonlight Sonata 04', 'XL', 'Frosted Silver', 'A-Line', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 39000.00, 'Available', 2),
(41, 'Siam Classic Heritage 01', 'XS', 'Ivory Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 30000.00, 'Available', 3),
(42, 'Siam Classic Heritage 02', 'XS', 'Ivory Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 31000.00, 'Available', 3),
(43, 'Siam Classic Heritage 03', 'XS', 'Rose Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 31500.00, 'Available', 3),
(44, 'Siam Classic Heritage 04', 'XS', 'Rose Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 32000.00, 'Available', 3),
(45, 'Siam Classic Heritage 01', 'S', 'Ivory Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 32500.00, 'Rented', 3),
(46, 'Siam Classic Heritage 02', 'S', 'Ivory Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 33500.00, 'Rented', 3),
(47, 'Siam Classic Heritage 03', 'S', 'Rose Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 34000.00, 'Available', 3),
(48, 'Siam Classic Heritage 04', 'S', 'Rose Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 35000.00, 'Available', 3),
(49, 'Siam Classic Heritage 01', 'M', 'Ivory Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 35500.00, 'Available', 3),
(50, 'Siam Classic Heritage 02', 'M', 'Ivory Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 36500.00, 'Available', 3),
(51, 'Siam Classic Heritage 03', 'M', 'Rose Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 37000.00, 'Available', 3),
(52, 'Siam Classic Heritage 04', 'M', 'Rose Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 38000.00, 'Available', 3),
(53, 'Siam Classic Heritage 01', 'L', 'Ivory Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 39000.00, 'Available', 3),
(54, 'Siam Classic Heritage 02', 'L', 'Ivory Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 40000.00, 'Available', 3),
(55, 'Siam Classic Heritage 03', 'L', 'Rose Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 40500.00, 'Available', 3),
(56, 'Siam Classic Heritage 04', 'L', 'Rose Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 41500.00, 'Available', 3),
(57, 'Siam Classic Heritage 01', 'XL', 'Ivory Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 42000.00, 'Available', 3),
(58, 'Siam Classic Heritage 02', 'XL', 'Ivory Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 43000.00, 'Available', 3),
(59, 'Siam Classic Heritage 03', 'XL', 'Rose Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 43500.00, 'Available', 3),
(60, 'Siam Classic Heritage 04', 'XL', 'Rose Gold', 'A-Line', 'Thai Silk', 'Gold Metallic Embroidery', 44500.00, 'Rented', 3),
(61, 'Velvet Dawn 01', 'XS', 'Soft Ivory', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 22000.00, 'Rented', 4),
(62, 'Velvet Dawn 02', 'XS', 'Soft Ivory', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 23000.00, 'Available', 4),
(63, 'Velvet Dawn 03', 'XS', 'Sunset Peach', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 23500.00, 'Available', 4),
(64, 'Velvet Dawn 04', 'XS', 'Sunset Peach', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 24000.00, 'Available', 4),
(65, 'Velvet Dawn 01', 'S', 'Soft Ivory', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 24500.00, 'Available', 4),
(66, 'Velvet Dawn 02', 'S', 'Soft Ivory', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 25500.00, 'Available', 4),
(67, 'Velvet Dawn 03', 'S', 'Sunset Peach', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 26000.00, 'Available', 4),
(68, 'Velvet Dawn 04', 'S', 'Sunset Peach', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 27000.00, 'Available', 4),
(69, 'Velvet Dawn 01', 'M', 'Soft Ivory', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 27500.00, 'Available', 4),
(70, 'Velvet Dawn 02', 'M', 'Soft Ivory', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 28500.00, 'Rented', 4),
(71, 'Velvet Dawn 03', 'M', 'Sunset Peach', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 29000.00, 'Rented', 4),
(72, 'Velvet Dawn 04', 'M', 'Sunset Peach', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 30000.00, 'Rented', 4),
(73, 'Velvet Dawn 01', 'L', 'Soft Ivory', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 30500.00, 'Rented', 4),
(74, 'Velvet Dawn 02', 'L', 'Soft Ivory', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 31500.00, 'Rented', 4),
(75, 'Velvet Dawn 03', 'L', 'Sunset Peach', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 32000.00, 'Rented', 4),
(76, 'Velvet Dawn 04', 'L', 'Sunset Peach', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 33000.00, 'Rented', 4),
(77, 'Velvet Dawn 01', 'XL', 'Soft Ivory', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 33500.00, 'Reserved', 4),
(78, 'Velvet Dawn 02', 'XL', 'Soft Ivory', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 34500.00, 'Reserved', 4),
(79, 'Velvet Dawn 03', 'XL', 'Sunset Peach', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 35000.00, 'Reserved', 4),
(80, 'Velvet Dawn 04', 'XL', 'Sunset Peach', 'A-Line', 'Silk Chiffon', '3D Floral Lace', 36000.00, 'Rented', 4),
(82, 'Bua Sunshine Custom', 'M', 'Champagne Gold', 'Mermaid', 'Satin', 'Pearl Beading', 30000.00, 'Reserved', 5);

-- --------------------------------------------------------

--
-- Table structure for table `made_for_rent_dress`
--

CREATE TABLE `made_for_rent_dress` (
  `mfr_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `measurement_id` int(11) NOT NULL,
  `design_name` varchar(100) NOT NULL,
  `color` varchar(50) DEFAULT NULL,
  `style` varchar(50) DEFAULT NULL,
  `fabric_type` varchar(100) DEFAULT NULL,
  `embellishment` varchar(100) DEFAULT NULL,
  `size_snapshot` enum('XS','S','M','L','XL') DEFAULT NULL,
  `rental_price` decimal(10,2) NOT NULL,
  `notes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `made_for_rent_dress`
--

INSERT INTO `made_for_rent_dress` (`mfr_id`, `customer_id`, `measurement_id`, `design_name`, `color`, `style`, `fabric_type`, `embellishment`, `size_snapshot`, `rental_price`, `notes`) VALUES
(1, 13, 9, 'Mint Moonlight Custom', 'Frosted Silver', 'Mermaid', 'Satin & Lace Overlay', 'Swarovski Ice Beads', 'XS', 32000.00, 'Designed as a one-off evening gown to be added to the rental collection after use.'),
(2, 14, 10, 'Nok Velvet Custom', 'Soft Ivory', 'Fit and Flare', 'Silk Chiffon', '3D Floral Lace', 'M', 33500.00, 'Custom Velvet Dawn inspired gown that will join the Custom-made rental line.'),
(3, 19, 15, 'Bua Sunshine Custom', 'Champagne Gold', 'Mermaid', 'Satin', 'Pearl Beading', 'M', 30000.00, 'Test made-for-rent dress for trigger flow.');

--
-- Triggers `made_for_rent_dress`
--
DELIMITER $$
CREATE TRIGGER `before_insert_mfr_set_size_snapshot` BEFORE INSERT ON `made_for_rent_dress` FOR EACH ROW BEGIN
    DECLARE v_size VARCHAR(10);

    -- ต้องมี measurement_id ก่อนนะ
    IF NEW.measurement_id IS NOT NULL THEN
        
        SELECT dress_size
        INTO v_size
        FROM customermeasurement
        WHERE measurement_id = NEW.measurement_id
        LIMIT 1;

        -- ถ้าหาไม่เจอ แสดงว่า measurement_id ไม่ถูกต้อง
        IF v_size IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid measurement_id for made_for_rent_dress';
        ELSE
            SET NEW.size_snapshot = v_size;
        END IF;

    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `made_to_order_dress`
--

CREATE TABLE `made_to_order_dress` (
  `mto_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `measurement_id` int(11) NOT NULL,
  `dress_name` varchar(100) NOT NULL,
  `color` varchar(50) DEFAULT NULL,
  `style` varchar(50) DEFAULT NULL,
  `fabric_type` varchar(100) DEFAULT NULL,
  `embellishment` varchar(100) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `notes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `made_to_order_dress`
--

INSERT INTO `made_to_order_dress` (`mto_id`, `customer_id`, `measurement_id`, `dress_name`, `color`, `style`, `fabric_type`, `embellishment`, `price`, `notes`) VALUES
(1, 11, 7, 'Ice Aurora Gown', 'Diamond White', 'Mermaid', 'Satin & Lace Overlay', 'Crystal Beading', 38000.00, 'Custom fit for Ice based on Moonlight Sonata collection.'),
(2, 12, 8, 'June Heritage Silk', 'Ivory Gold', 'Traditional', 'Thai Silk', 'Gold Metallic Embroidery', 42000.00, 'Custom Thai-inspired gown for a traditional ceremony.');

-- --------------------------------------------------------

--
-- Table structure for table `orderitem`
--

CREATE TABLE `orderitem` (
  `order_item_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `dfr_id` int(11) DEFAULT NULL,
  `mto_id` int(11) DEFAULT NULL,
  `mfr_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT 1,
  `price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orderitem`
--

INSERT INTO `orderitem` (`order_item_id`, `order_id`, `dfr_id`, `mto_id`, `mfr_id`, `quantity`, `price`) VALUES
(1, 1, 5, NULL, NULL, 1, 25000.00),
(2, 2, 20, NULL, NULL, 1, 34500.00),
(3, 3, NULL, 1, NULL, 1, 38000.00),
(4, 4, NULL, 2, NULL, 1, 42000.00),
(5, 5, NULL, NULL, 1, 1, 32000.00),
(6, 6, NULL, NULL, 2, 1, 33500.00),
(7, 7, 45, NULL, NULL, 1, 32500.00),
(8, 7, 46, NULL, NULL, 1, 33500.00),
(9, 8, 61, NULL, NULL, 1, 22000.00),
(10, 9, 72, NULL, NULL, 1, 30000.00),
(11, 10, 80, NULL, NULL, 1, 36000.00),
(12, 11, NULL, NULL, 3, 1, 30000.00),
(26, 25, 72, NULL, NULL, 1, 30000.00),
(27, 26, 70, NULL, NULL, 1, 28500.00),
(28, 27, 60, NULL, NULL, 1, 44500.00),
(32, 31, 68, NULL, NULL, 1, 27000.00);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `order_type` enum('Rental','Made-to-order','Made-for-rent') NOT NULL,
  `order_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `total_amount` decimal(10,2) DEFAULT NULL,
  `status` enum('Pending','Completed','Cancelled') DEFAULT 'Pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `user_id`, `order_type`, `order_date`, `total_amount`, `status`) VALUES
(1, 9, 'Rental', '2025-10-25 03:30:00', 25000.00, 'Completed'),
(2, 10, 'Rental', '2025-10-28 07:00:00', 34500.00, 'Completed'),
(3, 11, 'Made-to-order', '2025-09-15 04:00:00', 38000.00, 'Completed'),
(4, 12, 'Made-to-order', '2025-09-20 09:30:00', 42000.00, 'Completed'),
(5, 13, 'Made-for-rent', '2025-10-10 06:15:00', 32000.00, 'Completed'),
(6, 14, 'Made-for-rent', '2025-10-12 08:45:00', 33500.00, 'Completed'),
(7, 15, 'Rental', '2025-11-05 02:20:00', 66000.00, 'Completed'),
(8, 16, 'Rental', '2025-11-08 10:10:00', 22000.00, 'Completed'),
(9, 17, 'Rental', '2025-11-10 05:00:00', 0.00, 'Pending'),
(10, 18, 'Rental', '2025-11-12 12:45:00', 36000.00, 'Completed'),
(11, 19, 'Made-for-rent', '2025-11-13 08:00:00', 30000.00, 'Completed'),
(25, 36, 'Rental', '2025-11-18 10:57:04', 60000.00, 'Pending'),
(26, 5, 'Rental', '2025-11-18 16:43:55', 28500.00, 'Completed'),
(27, 5, 'Rental', '2025-11-19 06:19:29', 133500.00, 'Pending'),
(31, 36, 'Rental', '2025-11-19 17:45:28', NULL, 'Pending');

--
-- Triggers `orders`
--
DELIMITER $$
CREATE TRIGGER `trg_cancel_order_and_cleanup` BEFORE UPDATE ON `orders` FOR EACH ROW BEGIN
    -- ตรวจสอบว่า status กำลังจะถูกเปลี่ยนเป็น 'Cancelled'
    -- (และยังไม่ได้เป็น 'Cancelled' มาก่อน)
    IF NEW.status = 'Cancelled' AND OLD.status != 'Cancelled' THEN

        -- 1. ส่วนนี้เหมือนเดิม: ลบข้อมูลการเช่าที่เกี่ยวข้อง (ทำได้ เพราะเป็นคนละตาราง)
        DELETE r
        FROM rental r
        JOIN orderitem oi ON oi.order_item_id = r.order_item_id
        WHERE oi.order_id = NEW.order_id;

        -- 2. นี่คือส่วนที่แก้ไข:
        -- แทนที่จะใช้ 'UPDATE orders...'
        -- เราใช้ 'SET NEW.' เพื่อเปลี่ยนค่าในแถวที่ "กำลังจะ" ถูกอัปเดต
        SET NEW.total_amount = 0;

    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

CREATE TABLE `payment` (
  `payment_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `payment_method` enum('Cash','Card','Bank Transfer') NOT NULL,
  `payment_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `amount` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payment`
--

INSERT INTO `payment` (`payment_id`, `order_id`, `payment_method`, `payment_date`, `amount`) VALUES
(1, 1, 'Cash', '2025-10-26 03:30:00', 25000.00),
(2, 2, 'Card', '2025-10-29 07:00:00', 34500.00),
(3, 3, 'Bank Transfer', '2025-09-16 04:00:00', 38000.00),
(4, 4, 'Cash', '2025-09-21 09:30:00', 42000.00),
(5, 5, 'Card', '2025-10-11 06:15:00', 32000.00),
(6, 6, 'Bank Transfer', '2025-10-13 08:45:00', 33500.00),
(7, 7, 'Cash', '2025-11-06 02:20:00', 66000.00),
(8, 8, 'Card', '2025-11-09 10:10:00', 22000.00),
(9, 10, 'Bank Transfer', '2025-11-13 12:45:00', 36000.00),
(21, 25, 'Cash', '2025-11-18 10:57:04', 30000.00),
(22, 26, 'Cash', '2025-11-18 16:43:55', 28500.00),
(23, 27, 'Card', '2025-11-19 06:19:29', 44500.00),
(27, 31, 'Cash', '2025-11-19 17:45:28', 27000.00);

--
-- Triggers `payment`
--
DELIMITER $$
CREATE TRIGGER `tr_block_payment_if_cancelled` BEFORE INSERT ON `payment` FOR EACH ROW BEGIN
    IF (SELECT status FROM orders WHERE order_id = NEW.order_id) = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot add payment: order is Cancelled';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `tr_revert_order_status_after_payment_delete` AFTER DELETE ON `payment` FOR EACH ROW BEGIN
    DECLARE total_paid DECIMAL(10,2);
    DECLARE total_order DECIMAL(10,2);
    DECLARE current_status ENUM('Pending','Completed','Cancelled');

    SELECT total_amount, status
    INTO total_order, current_status
    FROM orders
    WHERE order_id = OLD.order_id;

    IF current_status <> 'Cancelled' THEN
        SELECT COALESCE(SUM(amount),0)
        INTO total_paid
        FROM payment
        WHERE order_id = OLD.order_id;

        IF total_paid < total_order THEN
            UPDATE orders
            SET status = 'Pending'
            WHERE order_id = OLD.order_id;
        END IF;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `rental`
--

CREATE TABLE `rental` (
  `rental_id` int(11) NOT NULL,
  `order_item_id` int(11) NOT NULL,
  `rental_start_date` date DEFAULT NULL,
  `rental_end_date` date DEFAULT NULL,
  `return_date` date DEFAULT NULL,
  `late_fee` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rental`
--

INSERT INTO `rental` (`rental_id`, `order_item_id`, `rental_start_date`, `rental_end_date`, `return_date`, `late_fee`) VALUES
(1, 1, '2025-11-01', '2025-11-05', '2025-11-06', 1250.00),
(2, 2, '2025-11-03', '2025-11-07', '2025-11-07', 0.00),
(3, 5, '2025-10-20', '2025-10-25', '2025-10-28', 4800.00),
(4, 6, '2025-10-21', '2025-10-26', '2025-10-26', 0.00),
(5, 7, '2025-11-10', '2025-11-15', '2025-11-16', 1625.00),
(6, 8, '2025-11-10', '2025-11-15', NULL, 0.00),
(7, 9, '2025-11-12', '2025-11-18', '2025-11-18', 0.00),
(9, 11, '2025-11-10', '2025-11-14', '2025-11-17', 5400.00),
(10, 12, '2025-11-20', '2025-11-25', '2025-11-28', 4500.00),
(24, 26, '2025-11-18', '2025-11-19', NULL, 0.00),
(25, 27, '2025-11-19', '2025-11-20', '2025-11-19', 0.00),
(26, 28, '2025-11-20', '2025-11-22', NULL, 0.00);

--
-- Triggers `rental`
--
DELIMITER $$
CREATE TRIGGER `ad_rental_release_on_delete` AFTER DELETE ON `rental` FOR EACH ROW BEGIN
    UPDATE dress_for_rent dfr
    JOIN orderitem oi ON oi.order_item_id = OLD.order_item_id
    SET dfr.availability_status = 'Available'
    WHERE dfr.dfr_id = oi.dfr_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_insert_rental_late_fee` BEFORE INSERT ON `rental` FOR EACH ROW BEGIN
    DECLARE days_late INT DEFAULT 0;
    DECLARE daily_rate DECIMAL(10,2);

    -- ถ้า insert มาแล้วมี return_date เลย
    IF NEW.return_date IS NOT NULL THEN
        
        SELECT 
            GREATEST(DATEDIFF(NEW.return_date, NEW.rental_end_date), 0),
            oi.price
        INTO days_late, daily_rate
        FROM orderitem oi
        WHERE oi.order_item_id = NEW.order_item_id;

        IF days_late > 0 THEN
            SET NEW.late_fee = daily_rate * 0.05 * days_late;
        ELSE
            SET NEW.late_fee = 0;
        END IF;

    ELSE
        -- ถ้ายังไม่มีวันคืน ให้ตั้งต้นค่าปรับเป็น 0 ไปก่อน
        SET NEW.late_fee = 0;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_insert_rental_prevent_overlap` BEFORE INSERT ON `rental` FOR EACH ROW BEGIN
  DECLARE v_dfr_id INT;
  DECLARE v_cnt INT DEFAULT 0;

  -- 1) ตรวจวันที่ให้ถูกต้องก่อน
  IF NEW.rental_start_date IS NULL
     OR NEW.rental_end_date IS NULL
     OR NEW.rental_start_date > NEW.rental_end_date THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Invalid rental dates.';
  END IF;

  -- 2) ดึง dfr_id ของ order_item นี้ (ถ้ามี)
  SELECT oi.dfr_id
    INTO v_dfr_id
  FROM orderitem oi
  WHERE oi.order_item_id = NEW.order_item_id
  LIMIT 1;

  -- ถ้าไม่มี dfr_id = แปลว่าไม่ใช่ rental จาก dress_for_rent
  -- ข้ามการเช็ค overlap ไปเลย ไม่ต้องยิง error
  IF v_dfr_id IS NOT NULL THEN

      -- 3) เช็คว่า dress ตัวนี้ถูกจองช่วงวันที่ทับกันไหม
      SELECT COUNT(*)
        INTO v_cnt
      FROM rental r
      JOIN orderitem oi2 ON oi2.order_item_id = r.order_item_id
      JOIN orders o      ON o.order_id = oi2.order_id
      WHERE oi2.dfr_id = v_dfr_id
        AND o.status <> 'Cancelled'
        AND NOT (
              COALESCE(r.return_date, r.rental_end_date) < NEW.rental_start_date
           OR r.rental_start_date > NEW.rental_end_date
        );

      IF v_cnt > 0 THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'This dress is already booked for the selected dates.';
      END IF;

  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `before_update_rental_late_fee` BEFORE UPDATE ON `rental` FOR EACH ROW BEGIN
    DECLARE days_late INT DEFAULT 0;
    DECLARE daily_rate DECIMAL(10,2);

    -- คำนวณเฉพาะกรณีมีวันคืน
    IF NEW.return_date IS NOT NULL THEN
        
        -- หาจำนวนวันที่คืนช้า + ราคาเช่าต่อวันจาก orderitem
        SELECT 
            GREATEST(DATEDIFF(NEW.return_date, NEW.rental_end_date), 0),
            oi.price
        INTO days_late, daily_rate
        FROM orderitem oi
        WHERE oi.order_item_id = NEW.order_item_id;

        -- ถ้าช้าจริงก็คิดค่าปรับ 5% ต่อวัน ไม่งั้น = 0
        IF days_late > 0 THEN
            SET NEW.late_fee = daily_rate * 0.05 * days_late;
        ELSE
            SET NEW.late_fee = 0;
        END IF;

    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `tg_mfr_to_rental_collection_after_return` AFTER UPDATE ON `rental` FOR EACH ROW BEGIN
    -- ทำงานเฉพาะตอนมีการกรอก/เปลี่ยน return_date
    IF NEW.return_date IS NOT NULL
       AND (OLD.return_date IS NULL OR NEW.return_date <> OLD.return_date) THEN

        INSERT INTO dress_for_rent (
            dress_name,
            size,
            color,
            style,
            fabric_type,
            embellishment,
            price_rental,
            availability_status,
            collection_id
        )
        SELECT
            mfr.design_name,
            cm.dress_size,          -- ใช้ size ล่าสุดจาก customermeasurement
            mfr.color,
            mfr.style,
            mfr.fabric_type,
            mfr.embellishment,
            mfr.rental_price,
            'Available',
            5                       -- <<== Custom-made collection (ดูใน table collection)
        FROM orderitem oi
        JOIN made_for_rent_dress mfr 
              ON mfr.mfr_id = oi.mfr_id
        JOIN customermeasurement cm
              ON cm.measurement_id = mfr.measurement_id
        WHERE oi.order_item_id = NEW.order_item_id
              AND oi.mfr_id IS NOT NULL

        -- กัน insert ซ้ำ ถ้าเคยเปลี่ยนชุดนี้เป็น rental ไปแล้ว
        AND NOT EXISTS (
            SELECT 1
            FROM dress_for_rent d
            WHERE d.dress_name = mfr.design_name
              AND d.size       = cm.dress_size
              AND d.collection_id = 5
        );

    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `tr_dress_mark_rented_after_rental` AFTER INSERT ON `rental` FOR EACH ROW BEGIN
    DECLARE v_dfr_id INT;

    -- ดึง dress_id จาก orderitem ที่เชื่อมกับ rental นี้
    SELECT dfr_id
    INTO v_dfr_id
    FROM orderitem
    WHERE order_item_id = NEW.order_item_id
    LIMIT 1;

    -- อัปเดตสถานะชุดเป็น Rented
    UPDATE dress_for_rent
    SET availability_status = 'Rented'
    WHERE dfr_id = v_dfr_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `tr_rental_block_if_not_available` BEFORE INSERT ON `rental` FOR EACH ROW BEGIN
    DECLARE v_dfr_id INT;
    DECLARE v_status ENUM('Available','Rented','Unavailable');
    DECLARE v_order_type ENUM('Rental','Made-to-order','Made-for-rent');

    -- หา dfr_id + order_type จาก orderitem ที่กำลังจะเช่า
    SELECT oi.dfr_id, o.order_type
      INTO v_dfr_id, v_order_type
      FROM orderitem oi
      JOIN orders o ON o.order_id = oi.order_id
     WHERE oi.order_item_id = NEW.order_item_id
     LIMIT 1;

    -- เช็กเฉพาะกรณีที่เป็น Rental เท่านั้น
    IF v_order_type = 'Rental' THEN
        
        -- ถ้าเป็น Rental แต่ไม่ผูก dress_for_rent → ผิดปกติ
        IF v_dfr_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Cannot rent: order_item not linked to a rental dress';
        END IF;

        -- เช็กสถานะ availability ของชุด
        SELECT availability_status
          INTO v_status
          FROM dress_for_rent
         WHERE dfr_id = v_dfr_id;

        IF v_status <> 'Available' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Cannot rent: dress is not Available';
        END IF;

    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE `user` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) DEFAULT NULL,
  `full_name` varbinary(255) DEFAULT NULL,
  `email` varbinary(255) DEFAULT NULL,
  `phone_number` varbinary(255) DEFAULT NULL,
  `role` enum('Admin','Customer','Developer') DEFAULT 'Customer',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `user`
--

INSERT INTO `user` (`user_id`, `username`, `password`, `full_name`, `email`, `phone_number`, `role`, `created_at`, `updated_at`) VALUES
(1, 'nadia', '$2y$10$mX3/fq5VN1h/rb5ZtOkgJuGYI2WFBA8dfkP9qv.qwkWU0NAjEHB4K', 0xa92ecae179ee266c4a0da492fb2cc8a8, 0xb68371dd0dad4778a550fc96d4a6a71c, 0x43541fb5f57a41f336d75e4a1d9ada54, 'Admin', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(2, 'boat', '$2y$10$JBtL/V/kYkE2B0BL3T28wuzY1tDbC4/Pc2X7i2cDwYOE1ladDUDci', 0xe0bfcd814b53adf382dacb4ec1360b7f, 0xfae699a65426ff3b7d10bf947c32bd1f, 0x0ae0823119f6d5275199463d341f52ff, 'Admin', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(3, 'ashan', '$2y$10$CBKFsY3p6i7Z.pT4miWfw.SgUQx4SkbCVSRf17lBS4KD.M2wQE0oq', 0xebf1937d2830d8c52564191a31c9ec4e, 0x53fc79e80679f5eb93c6ae3f48b03654, 0xc41cc44af39238cee8af06d84813eaa0, 'Developer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(4, 'kim', '$2y$10$ZTYYrX.U/DDMUh6VaG5lZuK3UP0pD8xTarGkgRaExJ6KNCGMZgdTa', 0xb06ff7969ca69a8d8efe3454c08251e4, 0x67c6baa49e9dc0fff064e56cf3f52ed5, 0x7b9b9f8262c099e7ab68a6ae9baa6db5, 'Developer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(5, 'fahsai001', '$2y$10$9L8NISYzWJ2nuIrJl99Yre6TbAuveTQzXYXuelrHzuL7/SH9PWQ2m', 0xb782973ae0f4e1c2b16a4656a7856f10, 0x1b88e139186c967de449f2363f402ab14b656ef840e45b1f538ea4db98b36114, 0xa1fb935b00a27fbdd5d1e3b6584df465, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(6, 'aom002', '$2y$10$tXUAgCQXozxnz4Zt62Qr8.Hj8zhDsicF.6nOGIeuMvRr47sDbDfrS', 0x56885911b736972dd6436f8d96710358, 0x7bfbb1bde0bb2dfb89e10bfe419502c2, 0xeb677bff86c8c505dfec8f135d46f3ea, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(7, 'beam003', '$2y$10$/glis5joMHbFIzOc1U5gU.aD5fPGQHna/OiJhAprjgEMdc4Zeqsdu', 0x9efdd5ba91c2a5e5fb6d63e4bbdb48b6, 0x44b3efdbc92d0512d833057e044e625e, 0x226decd811c046e7b9eb978e514ecc73, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(8, 'dao004', '$2y$10$R/0i7NVbVcB2jf/MIvAkWe8yFpCfcNDKzOcFDTOXSji/xu3bZX5TG', 0xce605c8a6702c7bacd12ded5ffa1992f, 0x66d92174cbd68d437a7469d0fbd72443, 0xc7b3adb241c3d0ae2e01dd525732de39, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(9, 'fern005', '$2y$10$xAqX9ouczxJsdDGqDf6u1u/8B7xSYZDvl8d/bQPHypqoPUASKJrrS', 0xb4156eda7e750479406a0f9c2fe6081e, 0x41d39115e86591031cf8cde8f84de2e9, 0x7932c512e7d196f4d8846ac59727f4d7, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(10, 'hana006', '$2y$10$nFtWvdyyUA5qknDKHSfM1e9lvCCvztn4Q53SGNTN1lPGgUyhTuzSa', 0xbc26f4e526cc364ef7bff96531988196, 0xaaeb3f102eb75652caaaaa0c60d90108, 0x7d122815bc54539a2924e6dee27fd163, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(11, 'ice007', '$2y$10$tBK4LzG/at7y725if3rxouEw1KgWOc9ndR.c0WLgiHsIZsgYoUsE6', 0x0b9134f22c6fc441b04783154ce06444, 0xb0678dd241bc7dd7f14f4019df91cd76, 0xacdf5b6f16b083e8c2a75c42781e9695, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(12, 'june008', '$2y$10$ZxDTXFHvhpm8sELXaZhjVORGfwgfC7T/PxTAUBtvRcAF2CWQdWjMm', 0xe067a41fc72ab03afc7dd00e4af60913, 0x34dbaf2e1272b0b7e772dfc9ed48059b, 0x0822bff9d6705ba0b38cbe3258c54b6e, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(13, 'mint009', '$2y$10$eRntjUWGYnThxsJI7Hor9OT4aq2FdTPFwEpgYmAThYZiQd8i3MGTO', 0xb2df96cc391d5a7ab664de1f6781d718, 0x6917463650295c75179816053e11fa65, 0x84c56c3f46b924a5e04b92c6f9fba344, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(14, 'nok010', '$2y$10$Zcke3m3U1Tj6LdSdpQQPwOIPwE7XeCy11GVTwSewKOR3LPQtdmnIm', 0xe3a12b5674b6d77af01dccb81c37ab9a, 0x5e7d3933c26da82d34e155388c99c64b, 0xd5f5558244f6cdc381aacd00221ac602, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(15, 'ploy011', '$2y$10$fe9rI.9CTNvoZ7rfVCopk.XX5bIRvsYIRHGaI1uDXGAczc63PAeNK', 0xdfe07d4b595bb50d1232a42e28304fc0, 0x06a571c0b168516ca51a6348792630ef, 0x8d4501d569a521145cbac7b0d6033eaf, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(16, 'mai012', '$2y$10$f7mWUrxWdzTUT6r2QbXXVulI81EcU.GdN1ngXDBT6kTrEIJb4mvja', 0xd48d50e46001aaeb337c4e64a9050a83, 0x37d5ae0f3e806d6179ad8f38d9d4b7c2, 0x10f00149145fbd7331006cab33abb5dc, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(17, 'prang013', '$2y$10$xcJHxia/q0vQX9m1B.136OMXrWfQo5QtBoQHPSyAvuF51jNBXHn4q', 0xe6131f0d5cc8dd6dd8037047aba93251, 0x44944a48886a3ddb4aed0d003af2e57c, 0x2d10aceed2acc0aa871bb5fe947b4f4d, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(18, 'siri014', '$2y$10$8fhiE8TtzIMMq49oHvgLjeUHxperSlg7ywYFwwqTkEQCgDalp/WdS', 0x77046a3b5133c8ff9480e631e0d940b7, 0x56a63f21832010c56a4ebbd019c7b143, 0x38b8bd4f2e2e7bff70914e68a0b8d1b2, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(19, 'bua015', '$2y$10$Sjse3yhR1.ieH7w4jSEUbOfXFpoanGMVsmfZtEQkuIFzaM1Kwf0ne', 0x5974110ee41f040bfa01638abf021547, 0xf2dc138da31ea512b61abded667c761c, 0xb30ef5d4ae912e7882277abb7d63f24e, 'Customer', '2025-11-13 05:34:14', '2025-11-29 13:21:31'),
(36, 'Kim12345', '$2y$10$0tW247/Rwm0H50Klji9o/OjWrsguXH4PAFBL3ID4eMkEUyjUnqA9a', 0x6f663a8f1628b88356c7bc1eb3034f3c, 0x7fb557a41bed13339d14e11d6a3255c7efe6d8f04926828af2381d91b1d123d5, 0xc475c4926c94ad84bee3714f1fd82180, 'Customer', '2025-11-16 11:36:48', '2025-11-29 13:26:25'),
(37, 'fahfah11', '$2y$10$0G6qHNhbUQX5x7YGdXTgseJhZJrIdUZYdWwQlNvxlApq5samBOehu', 0x9951dbb72586d07137fa30036bad98cc, 0x14573ecaa19e289d261a64657ec66c0f4b656ef840e45b1f538ea4db98b36114, 0xd3ed24b3c2fda2b1aa0d64dcea4e6b9b, 'Admin', '2025-11-16 11:46:24', '2025-11-29 13:21:31'),
(38, 'boat1', '$2y$10$Sgerv7ZUs2P.UQmEFXRSO..T8qR/Zzh/PELfq6I9Wc0hQGCXCm9NS', 0x3d73481bbdb71e101587aea2535bb63f, 0xcc031e580080e170f48e6ed424a1de1f, 0x306cced80cfef90ee726ffa0a01ed319, 'Developer', '2025-11-16 11:56:56', '2025-11-18 04:28:52'),
(39, 'KI12', '$2y$10$9L8NISYzWJ2nuIrJl99Yre6TbAuveTQzXYXuelrHzuL7/SH9PWQ2m', 0x2c6e0da6d8e145efa618e8e3601ffd15, 0x24a463184e988cc317bd7ecd5dc608714b656ef840e45b1f538ea4db98b36114, 0x44d618144195dcd30135144e4bc71497, 'Customer', '2025-11-18 04:50:19', '2025-11-29 13:21:31');

-- --------------------------------------------------------

--
-- Stand-in structure for view `user_public_safe`
-- (See below for the actual view)
--
CREATE TABLE `user_public_safe` (
`user_id` int(11)
,`username` varchar(50)
,`role` enum('Admin','Customer','Developer')
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Structure for view `user_public_safe`
--
DROP TABLE IF EXISTS `user_public_safe`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `user_public_safe`  AS SELECT `user`.`user_id` AS `user_id`, `user`.`username` AS `username`, `user`.`role` AS `role`, `user`.`created_at` AS `created_at` FROM `user` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `collection`
--
ALTER TABLE `collection`
  ADD PRIMARY KEY (`collection_id`);

--
-- Indexes for table `customermeasurement`
--
ALTER TABLE `customermeasurement`
  ADD PRIMARY KEY (`measurement_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `dress_for_rent`
--
ALTER TABLE `dress_for_rent`
  ADD PRIMARY KEY (`dfr_id`),
  ADD KEY `collection_id` (`collection_id`);

--
-- Indexes for table `made_for_rent_dress`
--
ALTER TABLE `made_for_rent_dress`
  ADD PRIMARY KEY (`mfr_id`),
  ADD KEY `idx_mfr_customer` (`customer_id`),
  ADD KEY `idx_mfr_measurement` (`measurement_id`);

--
-- Indexes for table `made_to_order_dress`
--
ALTER TABLE `made_to_order_dress`
  ADD PRIMARY KEY (`mto_id`),
  ADD KEY `idx_mto_customer` (`customer_id`),
  ADD KEY `idx_mto_measurement` (`measurement_id`);

--
-- Indexes for table `orderitem`
--
ALTER TABLE `orderitem`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `fk_orderitem_order` (`order_id`),
  ADD KEY `fk_orderitem_dfr` (`dfr_id`),
  ADD KEY `fk_orderitem_mto` (`mto_id`),
  ADD KEY `fk_orderitem_mfr` (`mfr_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `order_id` (`order_id`);

--
-- Indexes for table `rental`
--
ALTER TABLE `rental`
  ADD PRIMARY KEY (`rental_id`),
  ADD KEY `order_item_id` (`order_item_id`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `collection`
--
ALTER TABLE `collection`
  MODIFY `collection_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `customermeasurement`
--
ALTER TABLE `customermeasurement`
  MODIFY `measurement_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `dress_for_rent`
--
ALTER TABLE `dress_for_rent`
  MODIFY `dfr_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=83;

--
-- AUTO_INCREMENT for table `made_for_rent_dress`
--
ALTER TABLE `made_for_rent_dress`
  MODIFY `mfr_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `made_to_order_dress`
--
ALTER TABLE `made_to_order_dress`
  MODIFY `mto_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `orderitem`
--
ALTER TABLE `orderitem`
  MODIFY `order_item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=33;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `payment`
--
ALTER TABLE `payment`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `rental`
--
ALTER TABLE `rental`
  MODIFY `rental_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `customermeasurement`
--
ALTER TABLE `customermeasurement`
  ADD CONSTRAINT `customermeasurement_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `dress_for_rent`
--
ALTER TABLE `dress_for_rent`
  ADD CONSTRAINT `dress_for_rent_fk_collection` FOREIGN KEY (`collection_id`) REFERENCES `collection` (`collection_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `made_for_rent_dress`
--
ALTER TABLE `made_for_rent_dress`
  ADD CONSTRAINT `fk_mfr_customer` FOREIGN KEY (`customer_id`) REFERENCES `user` (`user_id`),
  ADD CONSTRAINT `fk_mfr_measurement` FOREIGN KEY (`measurement_id`) REFERENCES `customermeasurement` (`measurement_id`);

--
-- Constraints for table `made_to_order_dress`
--
ALTER TABLE `made_to_order_dress`
  ADD CONSTRAINT `fk_mto_customer` FOREIGN KEY (`customer_id`) REFERENCES `user` (`user_id`),
  ADD CONSTRAINT `fk_mto_measurement` FOREIGN KEY (`measurement_id`) REFERENCES `customermeasurement` (`measurement_id`);

--
-- Constraints for table `orderitem`
--
ALTER TABLE `orderitem`
  ADD CONSTRAINT `fk_orderitem_dfr` FOREIGN KEY (`dfr_id`) REFERENCES `dress_for_rent` (`dfr_id`),
  ADD CONSTRAINT `fk_orderitem_mfr` FOREIGN KEY (`mfr_id`) REFERENCES `made_for_rent_dress` (`mfr_id`),
  ADD CONSTRAINT `fk_orderitem_mto` FOREIGN KEY (`mto_id`) REFERENCES `made_to_order_dress` (`mto_id`),
  ADD CONSTRAINT `fk_orderitem_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `payment_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE;

--
-- Constraints for table `rental`
--
ALTER TABLE `rental`
  ADD CONSTRAINT `rental_ibfk_1` FOREIGN KEY (`order_item_id`) REFERENCES `orderitem` (`order_item_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
