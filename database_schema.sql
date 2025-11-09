-- Local Tourism Social Network - Database Schema
-- MariaDB 10.11.13 - UTF8MB4

CREATE DATABASE IF NOT EXISTS localturismo_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE localturismo_db;

-- Users table
CREATE TABLE users (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    bio TEXT,
    avatar_url VARCHAR(500),
    latitude DECIMAL(10, 8) NOT NULL COMMENT 'User location',
    longitude DECIMAL(11, 8) NOT NULL,
    city VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    email_verified_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_location (latitude, longitude),
    INDEX idx_email (email),
    INDEX idx_username (username)
) ENGINE=InnoDB;

-- Events table (concerts, fairs, sports, etc.)
CREATE TABLE events (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    event_type ENUM('concert', 'food_fair', 'sports', 'cultural', 'nature', 'other') NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    address VARCHAR(300) NOT NULL,
    city VARCHAR(100) NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,
    is_free BOOLEAN DEFAULT FALSE,
    price_range VARCHAR(50) COMMENT 'e.g., $5-$15',
    image_url VARCHAR(500),
    organizer_id CHAR(36),
    status ENUM('draft', 'published', 'cancelled', 'completed') DEFAULT 'published',
    view_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (organizer_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_location (latitude, longitude),
    INDEX idx_date (start_date, end_date),
    INDEX idx_type (event_type),
    INDEX idx_city (city)
) ENGINE=InnoDB;

-- Places (tourist spots, venues)
CREATE TABLE places (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    name VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    place_type ENUM('park', 'museum', 'restaurant', 'viewpoint', 'market', 'beach', 'mountain', 'other') NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    address VARCHAR(300) NOT NULL,
    city VARCHAR(100) NOT NULL,
    is_free BOOLEAN DEFAULT TRUE,
    average_cost DECIMAL(10, 2) COMMENT 'Average visit cost',
    rating DECIMAL(3, 2) DEFAULT 0.00 COMMENT '0.00 to 5.00',
    review_count INT DEFAULT 0,
    image_url VARCHAR(500),
    opening_hours JSON COMMENT 'Weekly schedule',
    created_by_user_id CHAR(36),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by_user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_location (latitude, longitude),
    INDEX idx_type (place_type),
    INDEX idx_rating (rating)
) ENGINE=InnoDB;

-- Friendships (bidirectional)
CREATE TABLE friendships (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    user_id CHAR(36) NOT NULL,
    friend_id CHAR(36) NOT NULL,
    status ENUM('pending', 'accepted', 'blocked') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_friendship (user_id, friend_id),
    INDEX idx_user (user_id),
    INDEX idx_friend (friend_id),
    INDEX idx_status (status)
) ENGINE=InnoDB;

-- Outings (planned group activities)
CREATE TABLE outings (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    creator_id CHAR(36) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    event_id CHAR(36) COMMENT 'Optional: link to event',
    place_id CHAR(36) COMMENT 'Optional: link to place',
    custom_location VARCHAR(300) COMMENT 'If not event/place',
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    scheduled_date DATETIME NOT NULL,
    max_participants INT DEFAULT 10,
    status ENUM('planning', 'confirmed', 'completed', 'cancelled') DEFAULT 'planning',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (creator_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE SET NULL,
    FOREIGN KEY (place_id) REFERENCES places(id) ON DELETE SET NULL,
    INDEX idx_creator (creator_id),
    INDEX idx_date (scheduled_date)
) ENGINE=InnoDB;

-- Outing participants
CREATE TABLE outing_participants (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    outing_id CHAR(36) NOT NULL,
    user_id CHAR(36) NOT NULL,
    status ENUM('invited', 'accepted', 'declined', 'maybe') DEFAULT 'invited',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (outing_id) REFERENCES outings(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_participant (outing_id, user_id),
    INDEX idx_outing (outing_id),
    INDEX idx_user (user_id)
) ENGINE=InnoDB;

-- Reviews for places
CREATE TABLE place_reviews (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    place_id CHAR(36) NOT NULL,
    user_id CHAR(36) NOT NULL,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (place_id) REFERENCES places(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_review (place_id, user_id),
    INDEX idx_place (place_id),
    INDEX idx_rating (rating)
) ENGINE=InnoDB;

-- User activity feed (optional for social features)
CREATE TABLE activities (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    user_id CHAR(36) NOT NULL,
    activity_type ENUM('joined_outing', 'created_event', 'reviewed_place', 'new_friend') NOT NULL,
    entity_id CHAR(36) COMMENT 'ID of related entity',
    content TEXT,
    is_public BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_type (activity_type),
    INDEX idx_date (created_at)
) ENGINE=InnoDB;

-- Session management (secure)
CREATE TABLE user_sessions (
    id CHAR(36) PRIMARY KEY COMMENT 'UUID',
    user_id CHAR(36) NOT NULL,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    ip_address VARCHAR(45),
    user_agent VARCHAR(500),
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_token (token_hash),
    INDEX idx_expires (expires_at)
) ENGINE=InnoDB;