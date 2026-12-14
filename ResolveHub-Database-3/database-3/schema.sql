CREATE DATABASE IF NOT EXISTS resolvehub_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE resolvehub_db;

CREATE TABLE organizations (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  slug VARCHAR(150) NOT NULL UNIQUE,
  organization_type VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(30),
  address TEXT,
  logo_url VARCHAR(500),
  status ENUM('pending','approved','suspended','rejected') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE users (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  firebase_uid VARCHAR(128) NOT NULL UNIQUE,
  full_name VARCHAR(150) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(30),
  profile_image VARCHAR(500),
  platform_role ENUM('user','super_admin') NOT NULL DEFAULT 'user',
  account_status ENUM('active','blocked','deleted') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE organization_members (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  role ENUM('complainant','admin','staff') NOT NULL DEFAULT 'complainant',
  membership_status ENUM('active','inactive','invited') NOT NULL DEFAULT 'active',
  joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_org_user (organization_id,user_id),
  UNIQUE KEY uq_org_member (organization_id,id),
  FOREIGN KEY (organization_id) REFERENCES organizations(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE departments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  UNIQUE KEY uq_department_org_id (organization_id,id),
  UNIQUE KEY uq_department_name (organization_id,name),
  FOREIGN KEY (organization_id) REFERENCES organizations(id)
) ENGINE=InnoDB;

CREATE TABLE categories (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  department_id BIGINT UNSIGNED,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  default_priority ENUM('low','medium','high','urgent') NOT NULL DEFAULT 'medium',
  default_deadline_hours INT UNSIGNED NOT NULL DEFAULT 72,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  UNIQUE KEY uq_category_org_id (organization_id,id),
  UNIQUE KEY uq_category_name (organization_id,name),
  FOREIGN KEY (organization_id) REFERENCES organizations(id),
  FOREIGN KEY (organization_id,department_id) REFERENCES departments(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE complaints (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_ref VARCHAR(30) NOT NULL,
  complainant_member_id BIGINT UNSIGNED NOT NULL,
  department_id BIGINT UNSIGNED,
  category_id BIGINT UNSIGNED,
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  priority ENUM('low','medium','high','urgent') NOT NULL DEFAULT 'medium',
  status ENUM('submitted','under_review','assigned','in_progress','resolved','closed','rejected','reopened','escalated') NOT NULL DEFAULT 'submitted',
  rejection_reason TEXT,
  submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  due_at DATETIME,
  resolved_at DATETIME,
  closed_at DATETIME,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_complaint_ref (organization_id,complaint_ref),
  UNIQUE KEY uq_complaint_org_id (organization_id,id),
  INDEX idx_complaint_status (organization_id,status),
  INDEX idx_complaint_priority (organization_id,priority),
  INDEX idx_complaint_due (organization_id,due_at),
  INDEX idx_complainant (organization_id,complainant_member_id),
  FOREIGN KEY (organization_id) REFERENCES organizations(id),
  FOREIGN KEY (organization_id,complainant_member_id) REFERENCES organization_members(organization_id,id),
  FOREIGN KEY (organization_id,department_id) REFERENCES departments(organization_id,id),
  FOREIGN KEY (organization_id,category_id) REFERENCES categories(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE assignments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_id BIGINT UNSIGNED NOT NULL,
  staff_member_id BIGINT UNSIGNED NOT NULL,
  assigned_by_member_id BIGINT UNSIGNED NOT NULL,
  assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  accepted_at DATETIME,
  completed_at DATETIME,
  assignment_status ENUM('assigned','accepted','in_progress','completed','cancelled') NOT NULL DEFAULT 'assigned',
  INDEX idx_assignment_staff (organization_id,staff_member_id),
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,staff_member_id) REFERENCES organization_members(organization_id,id),
  FOREIGN KEY (organization_id,assigned_by_member_id) REFERENCES organization_members(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE complaint_messages (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_id BIGINT UNSIGNED NOT NULL,
  sender_member_id BIGINT UNSIGNED NOT NULL,
  message TEXT NOT NULL,
  visibility ENUM('public','internal') NOT NULL DEFAULT 'public',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_message_timeline (organization_id,complaint_id,created_at),
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,sender_member_id) REFERENCES organization_members(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE complaint_attachments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_id BIGINT UNSIGNED NOT NULL,
  uploaded_by_member_id BIGINT UNSIGNED NOT NULL,
  original_filename VARCHAR(255) NOT NULL,
  storage_path VARCHAR(700) NOT NULL,
  mime_type VARCHAR(100) NOT NULL,
  file_size BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,uploaded_by_member_id) REFERENCES organization_members(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE complaint_status_history (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_id BIGINT UNSIGNED NOT NULL,
  changed_by_member_id BIGINT UNSIGNED,
  old_status VARCHAR(30),
  new_status VARCHAR(30) NOT NULL,
  remarks TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_status_timeline (organization_id,complaint_id,created_at),
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,changed_by_member_id) REFERENCES organization_members(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE notifications (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  organization_id BIGINT UNSIGNED,
  complaint_id BIGINT UNSIGNED,
  title VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  notification_type VARCHAR(50) NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_notifications (user_id,is_read,created_at),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE feedback (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_id BIGINT UNSIGNED NOT NULL,
  user_member_id BIGINT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  comments TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_feedback_complaint (organization_id,complaint_id),
  CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5),
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,user_member_id) REFERENCES organization_members(organization_id,id)
) ENGINE=InnoDB;

CREATE TABLE escalation_rules (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  priority ENUM('low','medium','high','urgent') NOT NULL,
  escalation_after_hours INT UNSIGNED NOT NULL,
  notify_admin BOOLEAN NOT NULL DEFAULT TRUE,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  UNIQUE KEY uq_escalation_priority (organization_id,priority),
  FOREIGN KEY (organization_id) REFERENCES organizations(id)
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED,
  actor_user_id BIGINT UNSIGNED,
  action VARCHAR(150) NOT NULL,
  entity_type VARCHAR(100),
  entity_id BIGINT UNSIGNED,
  details JSON,
  ip_address VARCHAR(45),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_audit_org_time (organization_id,created_at),
  FOREIGN KEY (organization_id) REFERENCES organizations(id),
  FOREIGN KEY (actor_user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE ai_suggestions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  organization_id BIGINT UNSIGNED NOT NULL,
  complaint_id BIGINT UNSIGNED NOT NULL,
  suggested_category_id BIGINT UNSIGNED,
  suggested_department_id BIGINT UNSIGNED,
  suggested_priority ENUM('low','medium','high','urgent'),
  summary TEXT,
  suggested_action TEXT,
  duplicate_of_complaint_id BIGINT UNSIGNED,
  confidence_score DECIMAL(5,4),
  review_status ENUM('pending','accepted','modified','rejected') NOT NULL DEFAULT 'pending',
  reviewed_by_member_id BIGINT UNSIGNED,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (organization_id,complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,suggested_category_id) REFERENCES categories(organization_id,id),
  FOREIGN KEY (organization_id,suggested_department_id) REFERENCES departments(organization_id,id),
  FOREIGN KEY (organization_id,duplicate_of_complaint_id) REFERENCES complaints(organization_id,id),
  FOREIGN KEY (organization_id,reviewed_by_member_id) REFERENCES organization_members(organization_id,id)
) ENGINE=InnoDB;
