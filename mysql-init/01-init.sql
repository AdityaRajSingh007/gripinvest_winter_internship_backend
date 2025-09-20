-- GripInvest Database Initialization Script
-- This script creates the database schema and initial data

-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS grip;
USE grip;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    risk_appetite ENUM('low','moderate','high') DEFAULT 'moderate',
    role ENUM('user','admin') DEFAULT 'user',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Investment Products table
CREATE TABLE IF NOT EXISTS investment_products (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    name VARCHAR(255) NOT NULL,
    investment_type ENUM('bond','fd','mf','etf','other') NOT NULL,
    tenure_months INT NOT NULL,
    annual_yield DECIMAL(5,2) NOT NULL,
    risk_level ENUM('low','moderate','high') NOT NULL,
    min_investment DECIMAL(12,2) DEFAULT 1000.00,
    max_investment DECIMAL(12,2),
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Investments table
CREATE TABLE IF NOT EXISTS investments (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id CHAR(36) NOT NULL,
    product_id CHAR(36) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    invested_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active','matured','cancelled') DEFAULT 'active',
    expected_return DECIMAL(12,2),
    maturity_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES investment_products(id) ON DELETE CASCADE
);

-- Transaction Logs table
CREATE TABLE IF NOT EXISTS transaction_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id CHAR(36),
    email VARCHAR(255),
    endpoint VARCHAR(255) NOT NULL,
    http_method ENUM('GET','POST','PUT','DELETE') NOT NULL,
    status_code INT NOT NULL,
    error_message TEXT,
    request_duration_ms INT,
    response_size_bytes INT,
    user_agent TEXT,
    ip_address VARCHAR(45),
    correlation_id VARCHAR(255),
    request_body JSON,
    response_body JSON,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Audit Logs table
CREATE TABLE IF NOT EXISTS audit_logs (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id CHAR(36) NOT NULL,
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(100) NOT NULL,
    resource_id VARCHAR(255) NOT NULL,
    details JSON,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Performance Metrics table
CREATE TABLE IF NOT EXISTS performance_metrics (
    id CHAR(36) PRIMARY KEY DEFAULT (UUID()),
    endpoint VARCHAR(255) NOT NULL,
    http_method VARCHAR(10) NOT NULL,
    average_latency_ms DECIMAL(10,2) NOT NULL,
    error_rate DECIMAL(5,2) NOT NULL,
    throughput_rps DECIMAL(10,2) NOT NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Insert default admin user
INSERT INTO users (id, first_name, last_name, email, password_hash, risk_appetite, role) VALUES
('admin-uuid-1234', 'Admin', 'User', 'admin@gripinvest.com', '$2b$10$rQZ8K9vL8xY5wE3tR6sB7uJ2nM4pQ7vC1dF5gH8iK3lN6oP9rS2tU5wX8yZ', 'moderate', 'admin')
ON DUPLICATE KEY UPDATE email=email;

-- Insert sample investment products
INSERT INTO investment_products (id, name, investment_type, tenure_months, annual_yield, risk_level, min_investment, max_investment, description, is_active) VALUES
('product-uuid-1', 'High Yield Fixed Deposit', 'fd', 12, 7.50, 'low', 10000, 1000000, 'Secure fixed deposit with competitive interest rates', TRUE),
('product-uuid-2', 'Corporate Bond Fund', 'bond', 24, 8.25, 'moderate', 5000, 500000, 'Diversified corporate bond portfolio', TRUE),
('product-uuid-3', 'Equity Mutual Fund', 'mf', 36, 12.00, 'high', 1000, 1000000, 'Growth-oriented equity mutual fund', TRUE),
('product-uuid-4', 'Government Securities ETF', 'etf', 18, 6.75, 'low', 2000, 200000, 'Low-risk government securities exchange-traded fund', TRUE),
('product-uuid-5', 'Real Estate Investment Trust', 'other', 60, 9.50, 'moderate', 25000, 500000, 'Real estate investment trust with steady returns', TRUE)
ON DUPLICATE KEY UPDATE name=name;

-- Insert sample investments for admin user
INSERT INTO investments (id, user_id, product_id, amount, status, expected_return, maturity_date) VALUES
('investment-uuid-1', 'admin-uuid-1234', 'product-uuid-1', 50000, 'active', 3750, DATE_ADD(NOW(), INTERVAL 12 MONTH)),
('investment-uuid-2', 'admin-uuid-1234', 'product-uuid-2', 25000, 'active', 4125, DATE_ADD(NOW(), INTERVAL 24 MONTH)),
('investment-uuid-3', 'admin-uuid-1234', 'product-uuid-3', 10000, 'active', 3600, DATE_ADD(NOW(), INTERVAL 36 MONTH))
ON DUPLICATE KEY UPDATE amount=amount;

-- Create indexes for better performance
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_investments_user_id ON investments(user_id);
CREATE INDEX idx_investments_product_id ON investments(product_id);
CREATE INDEX idx_investments_status ON investments(status);
CREATE INDEX idx_transaction_logs_user_id ON transaction_logs(user_id);
CREATE INDEX idx_transaction_logs_endpoint ON transaction_logs(endpoint);
CREATE INDEX idx_transaction_logs_created_at ON transaction_logs(created_at);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_resource ON audit_logs(resource_type, resource_id);
CREATE INDEX idx_performance_metrics_endpoint ON performance_metrics(endpoint);
CREATE INDEX idx_performance_metrics_timestamp ON performance_metrics(timestamp);
