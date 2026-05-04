-- TẠO DATABASE
CREATE DATABASE PLAYER_MANAGEMENT;
USE PLAYER_MANAGEMENT;
-- TẠO BẢNG TEAMS 
CREATE TABLE TEAMS (
	team_id VARCHAR(5) PRIMARY KEY,
    team_name VARCHAR(100) UNIQUE,
    stadium VARCHAR(100) NOT NULL,
    coach VARCHAR(100) NOT NULL,
    market_value DECIMAL(15,2) NOT NULL,
    status VARCHAR(20) NOT NULL
);
-- TẠO BẢNG PLAYERS 
CREATE TABLE PLAYERS (
	player_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    team_id VARCHAR(5),
    salary DECIMAL(15,2) NOT NULL,
    FOREIGN KEY (team_id) REFERENCES TEAMS(team_id)
); 
-- TẠO BẢNG MATCHES 
CREATE TABLE MATCHES (
	match_id INT AUTO_INCREMENT PRIMARY KEY,
    team_id VARCHAR(5),
    FOREIGN KEY (team_id) REFERENCES TEAMS(team_id),
    opponent_name VARCHAR(100) NOT NULL,
    match_date DATETIME NOT NULL,
    ticket_sold INT
);
-- TẠO BẢNG STATISTICS 
CREATE TABLE STATISTICS (
	stat_id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT,
    player_id VARCHAR(5),
    goals INT NOT NULL,
    assists INT NOT NULL,
    FOREIGN KEY (match_id) REFERENCES MATCHES(match_id),
    FOREIGN KEY (player_id) REFERENCES PLAYERS(player_id)
);
-- Thêm ràng buộc cho cột market_value: giá trị đội hình phải lớn hơn 0.
-- Thiết lập giá trị mặc định cho cột status là 'Active'.
-- Thêm cột birth_year (INT) vào bảng Players.
ALTER TABLE TEAMS ADD CONSTRAINT chk_market_value CHECK(market_value > 0);
ALTER TABLE TEAMS MODIFY status VARCHAR(20) DEFAULT 'Active';
ALTER TABLE PLAYERS ADD COLUMN birth_year INT;
-- CHÈN DỮ LIỆU TEAMS 
INSERT INTO TEAMS 
VALUES
('T01', 'Manchester City', 'Etihad', 'Pep Guardiola', 1200000000.00, 'Active'), 
('T02', 'Arsenal', 'Emirates', 'Mikel Arteta', 1100000000.00, 'Active'), 
('T03', 'Liverpool', 'Anfield', 'Arne Slot', 900000000.00, 'Active'), 
('T04', 'Manchester United', 'Old Trafford', 'Erik ten Hag', 850000000.00, 'Suspended'), 
('T05', 'Chelsea', 'Stamford Bridge', 'Enzo Maresca', 950000000.00, 'Active');
-- CHÈN DỮ LIỆU PLAYERS 
INSERT INTO PLAYERS 
VALUES
('P01', 'Erling Haaland', 'Tiền đạo', 'Na Uy', 'T01', 400000.00, 2000), 
('P02', 'Bukayo Saka', 'Tiền vệ', 'Anh', 'T02', 300000.00, 2001), 
('P03', 'Mohamed Salah', 'Tiền đạo', 'Ai Cập', 'T03', 350000.00, 1992), 
('P04', 'Bruno Fernandes', 'Tiền vệ', 'Bồ Đào Nha', 'T04', 250000.00, 1994), 
('P05', 'Cole Palmer', 'Tiền đạo', 'Anh', 'T05', 150000.00, 2002);   
-- CHÈN DỮ LIỆU MATCHES  
INSERT INTO MATCHES 
VALUES
(1, 'T01', 'Arsenal', '2025-11-10 20:00:00', 55000), 
(2, 'T03', 'Manchester United', '2025-11-12 18:30:00', 60000), 
(3, 'T05', 'Manchester City', '2025-11-15 22:00:00', 40000), 
(4, 'T02', 'Liverpool', '2025-12-01 21:00:00', 60000);
-- CHÈN DỮ LIỆU STATISTICS 
INSERT INTO STATISTICS
VALUES
(1, 1, 'P01', 2, 0),
(2, 1, 'P02', 1, 1), 
(3, 2, 'P03', 1, 0), 
(4, 3, 'P01', 1, 0),
(5, 3, 'P05', 0, 1);

-- Cập nhật coach của đội bóng 'T04' thành 'Ruud van Nistelrooy'.
UPDATE TEAMS
SET coach =  'Ruud van Nistelrooy'
WHERE team_id = 'T04';

-- Tăng lương tuần (salary) thêm 10% cho tất cả cầu thủ có quốc tịch 'Anh'.
UPDATE PLAYERS
SET salary = salary * 1.1
WHERE nationality = 'Anh';

-- Xóa các thống kê (Statistics) của cầu thủ không ghi bàn và không kiến tạo (goals = 0 và assists = 0).
DELETE FROM STATISTICS 
WHERE goals = 0 AND assists = 0;

-- Cập nhật status của các đội bóng có giá trị đội hình dưới 900,000,000 thành 'Relegated'.
UPDATE TEAMS
SET status = 'Relegated'
WHERE market_value < 900000000;

-- Cập nhật ticket_sold thành 0 cho các trận đấu diễn ra trong tháng 11/2025 mà số vé đang để trống (NULL). 
UPDATE MATCHES 
SET ticket_sold = 0
WHERE match_date BETWEEN '2025-11-01' AND '2025-11-30'
	AND ticket_sold = NULL;

-- Liệt kê các cầu thủ có mức lương tuần từ 200,000 đến 400,000 Euro.
SELECT * FROM PLAYERS
WHERE salary BETWEEN 200000 AND 400000;

-- Lấy full_name, position của cầu thủ có họ 'b' 
SELECT full_name, position FROM PLAYERS 
WHERE full_name LIKE '%B%';

-- Hiển thị team_name, stadium, sắp xếp theo market_value giảm dần.
SELECT team_name, stadium FROM TEAMS 
ORDER BY market_value DESC;

-- Lấy ra 3 cầu thủ trẻ nhất (dựa trên birth_year).
SELECT full_name,birth_year FROM PLAYERS
ORDER BY birth_year DESC
LIMIT 3;

-- Hiển thị danh sách các trận đấu diễn ra trong tháng 11/2025.
SELECT * FROM MATCHES 
WHERE match_date BETWEEN '2025-11-01' AND '2025-11-30';

-- Tìm đội bóng có tên bắt đầu bằng 'Man' hoặc kết thúc bằng 'City'.
SELECT * FROM TEAMS
WHERE team_name LIKE 'Man%' OR team_name LIKE '%City';

-- Lấy thông tin cầu thủ có số bàn thắng trong một trận đấu từ 1 đến 3 bàn.
SELECT * FROM PLAYERS p
JOIN STATISTICS s ON p.player_id = s.player_id
WHERE goals BETWEEN 1 AND 3;

-- Sắp xếp danh sách đội bóng theo tên sân vận động (stadium) từ A-Z
SELECT * FROM TEAMS
ORDER BY stadium ASC;

-- Hiển thị match_id, full_name (cầu thủ), goals, match_date của các cầu thủ thuộc quốc tịch 'Na Uy'.	
SELECT s.match_id, p.full_name, s.goals, m.match_date FROM STATISTICS s
JOIN PLAYERS p ON p.player_id = s.player_id
JOIN MATCHES m ON s.match_id = m.match_id
WHERE nationality = 'Na Uy';

-- Thống kê mỗi quốc tịch (nationality) hiện có bao nhiêu cầu thủ trong giải đấu.
SELECT nationality, COUNT(player_id) AS total_players
FROM PLAYERS
GROUP BY nationality;

-- Liệt kê tên đội bóng và tổng số trận đấu mà họ đã tham gia với tư cách là đội chủ nhà (hiển thị cả đội chưa đá trận chủ nhà nào).
SELECT t.team_name, COUNT(m.match_id) AS total_home_matches
FROM TEAMS t
LEFT JOIN MATCHES m ON t.team_id = m.team_id
GROUP BY t.team_id, t.team_name;

-- Tìm các cầu thủ chưa từng ghi bàn hoặc kiến tạo trong bất kỳ trận đấu nào.
SELECT * FROM PLAYERS
WHERE player_id NOT IN (
    SELECT player_id 
    FROM STATISTICS
    WHERE goals > 0 OR assists > 0
);

-- Tính tổng số tiền lương tuần mà mỗi đội bóng phải chi trả (dựa trên danh sách cầu thủ hiện có).
SELECT t.team_name, SUM(p.salary) AS total_salary
FROM TEAMS t
JOIN PLAYERS p ON t.team_id = p.team_id
GROUP BY t.team_id, t.team_name;

-- Hiển thị tên các cầu thủ đã từng ghi bàn trong từ 2 trận đấu khác nhau trở lên.
SELECT p.full_name FROM PLAYERS p
JOIN STATISTICS s ON p.player_id = s.player_id
WHERE s.goals > 0
GROUP BY p.player_id, p.full_name
HAVING COUNT(DISTINCT s.match_id) >= 2;

-- Tìm cầu thủ có mức lương tuần cao nhất giải đấu.
SELECT * FROM PLAYERS
WHERE salary = (
    SELECT MAX(salary) FROM PLAYERS
);

-- Liệt kê thông tin các trận đấu có sự tham gia của đội 'Manchester City' và có số vé bán ra trên 50,000.
SELECT m.* FROM MATCHES m
JOIN TEAMS t ON m.team_id = t.team_id
WHERE t.team_name = 'Manchester City'
	AND m.ticket_sold > 50000;
  
  


