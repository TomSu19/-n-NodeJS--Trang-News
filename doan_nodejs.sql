-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jun 03, 2026 at 04:30 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `doan_nodejs`
--

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`, `description`, `created_at`) VALUES
(1, 'Tin tức', 'tin-tuc', 'Cập nhật tin tức mới nhất trong ngày', '2026-04-25 01:21:08'),
(2, 'Công nghệ', 'cong-nghe', 'Thế giới phần mềm và phần cứng', '2026-04-25 01:21:08'),
(3, 'Đời sống', 'doi-song', 'Kinh nghiệm và mẹo hay mỗi ngày', '2026-04-25 01:21:08'),
(4, 'Thời Trang', 'thoi-trang', NULL, '2026-04-28 09:05:30'),
(5, 'Hiện Đại', 'Hiện Đại', NULL, '2026-04-28 09:10:48'),
(6, 'thể thao', 'the-thao', NULL, '2026-05-01 01:40:55');

-- --------------------------------------------------------

--
-- Table structure for table `contacts`
--

CREATE TABLE `contacts` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `message` text NOT NULL,
  `status` tinyint(4) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `contacts`
--

INSERT INTO `contacts` (`id`, `name`, `email`, `subject`, `message`, `status`, `created_at`) VALUES
(1, 'Nguyễn Văn A', 'vana@gmail.com', 'Hợp tác quảng cáo', 'Tôi muốn đặt banner trên website của bạn.', 0, '2026-04-25 01:21:09'),
(2, 'Trần Thị B', 'thib@gmail.com', 'Góp ý nội dung', 'Website rất hay nhưng cần thêm chế độ Dark Mode.', 0, '2026-04-25 01:21:09');

-- --------------------------------------------------------

--
-- Table structure for table `posts`
--

CREATE TABLE `posts` (
  `id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `summary` text DEFAULT NULL,
  `content` longtext NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `status` tinyint(4) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `posts`
--

INSERT INTO `posts` (`id`, `category_id`, `user_id`, `title`, `slug`, `summary`, `content`, `image`, `status`, `created_at`) VALUES
(1, 2, 1, 'Lộ diện iPhone mới 2026', 'lo-dien-iphone-moi-2026', 'Những hình ảnh đầu tiên về mẫu điện thoại mới.', 'Nội dung chi tiết về cấu hình và tính năng đột phá của iPhone 2026...', 'iphone.jpg', 1, '2026-04-25 01:21:08'),
(2, 1, 2, 'Khai mạc hội chợ triển lãm CNTT', 'khai-mac-trien-lam-cntt', 'Hội chợ quy tụ nhiều ông lớn công nghệ.', 'Sáng nay tại TP.HCM đã diễn ra lễ khai mạc triển lãm công nghệ quy mô lớn...', 'expo.jpg', 1, '2026-04-25 01:21:08'),
(3, 3, 1, 'Cách cân bằng công việc và cuộc sống', 'can-bang-cong-viec-cuoc-song', 'Mẹo hay giúp bạn làm việc hiệu quả hơn.', 'Bài viết chia sẻ 5 bí quyết giúp sinh viên và người đi làm giữ tinh thần thoải mái...', 'lifestyle.jpg', 1, '2026-04-25 01:21:08'),
(9, 2, 3, 'Công Nghệ mới', 'cong-nghe-moi', 'Thời đại mới', 'abc', '1777363924399.png', 1, '2026-04-28 08:12:04'),
(10, 1, 3, 'abc', 'abc', 'abc', 'abc', '1777364232137.jpg', 1, '2026-04-28 08:17:12'),
(11, 2, 2, 'Tin đồn: OpenAI hợp tác Qualcomm và MediaTek phát triển smartphone không có app, AI agent làm mọi việc thay người dùng', 'tin-on-openai-hop-tac-qualcomm-va-mediatek-phat-trien-smartphone-khong-co-app-ai-agent-lam-moi-viec-thay-nguoi-dung', 'Theo lộ trình dự kiến, nếu thuận lợi, smartphone AI mang lại trải nghiệm mới này sẽ được giới thiệu vào cuối năm 2027 và bắt đầu sản xuất hàng loạt năm 2028.\r\n\r\nMột chiếc smartphone không còn ứng dụng, nơi người dùng chỉ cần “ra lệnh” và mọi thứ được xử lý tự động bởi AI. Đó là viễn cảnh đang được nhắc đến trong các tin đồn mới nhất xoay quanh OpenAI, khi công ty đứng sau ChatGPT được cho là đang phát triển một dòng điện thoại hoàn toàn mới cùng Qualcomm và MediaTek.\r\n\r\nTheo nhà phân tích Ming-Chi Kuo, OpenAI đang hợp tác với hai nhà sản xuất chip lớn này để thiết kế bộ xử lý dành riêng cho thiết bị, trong khi Luxshare có thể đóng vai trò đồng thiết kế và sản xuất. Thông tin này chưa được xác nhận chính thức, nhưng đáng chú ý bởi Kuo vốn có lịch sử đưa ra nhiều dự báo chính xác về chuỗi cung ứng công nghệ.\r\n\r\nĐiểm khác biệt lớn nhất của thiết bị, theo các nguồn tin, nằm ở cách nó thay đổi hoàn toàn trải nghiệm smartphone. Thay vì mở từng ứng dụng để thực hiện tác vụ, người dùng chỉ cần đưa ra yêu cầu và một hệ thống “AI agent” sẽ tự động xử lý, xuyên suốt nhiều dịch vụ khác nhau.\r\n\r\n', 'Ông Kuo cho biết: \"Người dùng không cố gắng sử dụng một đống ứng dụng. Họ đang cố gắng hoàn thành công việc và đáp ứng nhu cầu thông qua điện thoại. Điều này thay đổi căn bản cách mọi người nghĩ về smartphone.\"\r\n\r\nNói cách khác, thay vì tương tác với một “rừng ứng dụng”, người dùng chỉ tập trung vào mục tiêu cuối cùng. Như Kuo nhận định, người dùng không thực sự muốn sử dụng ứng dụng, họ muốn hoàn thành công việc thông qua thiết bị. Cách tiếp cận này, nếu trở thành hiện thực, có thể làm thay đổi cách người ta hiểu về smartphone trong nhiều năm qua.\r\n\r\nTuy nhiên, để làm được điều đó, OpenAI có thể cần kiểm soát sâu hơn toàn bộ hệ sinh thái thiết bị. Việc phát triển phần cứng riêng được cho là giúp công ty không bị giới hạn bởi các hệ điều hành hiện tại, nơi quyền truy cập của AI vào hệ thống vẫn bị kiểm soát bởi các nhà sản xuất như Apple hay Google.', '1777370611815.jpg', 1, '2026-04-28 10:03:31');

-- --------------------------------------------------------

--
-- Table structure for table `subscribers`
--

CREATE TABLE `subscribers` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `subscribers`
--

INSERT INTO `subscribers` (`id`, `email`, `created_at`) VALUES
(1, 'tom@gmail.com', '2026-04-25 16:44:31'),
(2, 'nam.editor@example.com', '2026-04-25 16:55:05');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `role` enum('admin','editor','user') DEFAULT 'user',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `full_name`, `email`, `role`, `created_at`) VALUES
(1, 'admin', '123456', 'Quản trị viên', 'admin@example.com', 'admin', '2026-04-25 01:21:08'),
(2, 'editor_nam', 'password123', 'Nguyễn Văn Nam', 'nam.editor@example.com', 'user', '2026-04-25 01:21:08'),
(3, 'anh vu', '1234', 'Nguyễn Hoàng Anh Vũ', 'anhvu@gmail.com', 'user', '2026-04-25 15:44:07'),
(4, 'deptrai', '123', 'Nguyễn Đẹp trai', 'dep@gmail.com', 'user', '2026-04-25 16:33:52');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`);

--
-- Indexes for table `contacts`
--
ALTER TABLE `contacts`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `posts`
--
ALTER TABLE `posts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`),
  ADD KEY `category_id` (`category_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `subscribers`
--
ALTER TABLE `subscribers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `contacts`
--
ALTER TABLE `contacts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `posts`
--
ALTER TABLE `posts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `subscribers`
--
ALTER TABLE `subscribers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `posts`
--
ALTER TABLE `posts`
  ADD CONSTRAINT `posts_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `posts_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
