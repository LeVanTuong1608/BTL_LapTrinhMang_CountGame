CREATE TABLE players (
    username VARCHAR(50) PRIMARY KEY,
    password VARCHAR(50),
    points INT DEFAULT 0,
    total_wins INT DEFAULT 0,
    total_losses INT DEFAULT 0,
    total_afk INT DEFAULT 0,
    total_draw INT DEFAULT 0
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
CREATE TABLE matches (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    user1_username VARCHAR(50) NOT NULL,
    user2_username VARCHAR(50) NOT NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    result_user1 ENUM('win', 'loss', 'afk', 'cancelled', 'draw'),
    result_user2 ENUM('win', 'loss', 'afk', 'cancelled', 'draw'),
    points_change_user1 INT CHECK (points_change_user1 IN (1, 0, -1)),
    points_change_user2 INT CHECK (points_change_user2 IN (1, 0, -1)),
    FOREIGN KEY (user1_username) REFERENCES players(username),
    FOREIGN KEY (user2_username) REFERENCES players(username)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
INSERT INTO players (username, password)
VALUES ('test1', '1'),
    ('test2', '2'),
    ('test3', '3');


-- ==========================================
-- Bảng players (người chơi)
-- ==========================================
CREATE TABLE `players` (
    `username` VARCHAR(50) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    -- lưu hash password
    `points` INT(11) NOT NULL DEFAULT 0,
    `total_wins` INT(11) NOT NULL DEFAULT 0,
    `total_losses` INT(11) NOT NULL DEFAULT 0,
    `total_afk` INT(11) NOT NULL DEFAULT 0,
    `total_draw` INT(11) NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`username`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci;
-- ==========================================
-- Bảng matches (trận đấu)
-- ==========================================
CREATE TABLE `matches` (
    `match_id` INT(11) NOT NULL AUTO_INCREMENT,
    `user1_username` VARCHAR(50) NOT NULL,
    `user2_username` VARCHAR(50) NOT NULL,
    `match_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `result_user1` ENUM('win', 'loss', 'afk', 'cancelled', 'draw') DEFAULT NULL,
    `result_user2` ENUM('win', 'loss', 'afk', 'cancelled', 'draw') DEFAULT NULL,
    `points_change_user1` INT(11) DEFAULT NULL CHECK (`points_change_user1` IN (-1, 0, 1)),
    `points_change_user2` INT(11) DEFAULT NULL CHECK (`points_change_user2` IN (-1, 0, 1)),
    PRIMARY KEY (`match_id`),
    KEY `idx_user1` (`user1_username`),
    KEY `idx_user2` (`user2_username`),
    CONSTRAINT `fk_matches_user1` FOREIGN KEY (`user1_username`) REFERENCES `players` (`username`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_matches_user2` FOREIGN KEY (`user2_username`) REFERENCES `players` (`username`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci;