# DurgaMaa MS - Database Structure Documentation

## Database Overview

### **Database Type**
- **Development (Local)**: H2 In-Memory Database
- **Production**: MySQL 8.0+

### **Database Configuration**

#### Development (H2)
- **URL**: `jdbc:h2:mem:durgamaa`
- **Driver**: `org.h2.Driver`
- **Username**: `sa`
- **Password**: (empty)
- **H2 Console**: Enabled at `/h2-console`
- **DDL Mode**: `update` (auto-create/update tables)

#### Production (MySQL)
- **Database Name**: `durgamaa_db`
- **URL**: `jdbc:mysql://${DB_HOST}:${DB_PORT}/durgamaa_db`
- **Driver**: `com.mysql.cj.jdbc.Driver`
- **Dialect**: `MySQL8Dialect`
- **DDL Mode**: `update` (auto-create/update tables)
- **Connection Pool**: HikariCP (max: 5, min: 2)

---

## Database Schema

### **Total Tables: 15**

---

## 1. **users** (Admin Authentication)

**Purpose**: Stores admin user credentials and login information.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `user_id` | VARCHAR | UNIQUE, NOT NULL | Admin username/user ID |
| `password_hash` | VARCHAR | NOT NULL | BCrypt hashed password |
| `role` | VARCHAR | NOT NULL | User role (e.g., "ADMIN") |
| `created_at` | TIMESTAMP | NOT NULL | Account creation timestamp |
| `last_login_time` | TIMESTAMP | NULLABLE | Last successful login time |

**Indexes**: 
- Primary key on `id`
- Unique index on `user_id`

**Relationships**: None (standalone table)

---

## 2. **donations** (Donation Records)

**Purpose**: Stores verified donation records that contribute to temple statistics.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | Donor's full name |
| `email` | VARCHAR | NULLABLE | Donor's email address |
| `phone` | VARCHAR | NOT NULL | Donor's phone number (10 digits) |
| `amount` | DECIMAL(19,2) | NOT NULL, POSITIVE | Donation amount in ₹ |
| `country_id` | BIGINT | NOT NULL | Foreign key to `countries.id` |
| `state_id` | BIGINT | NOT NULL | Foreign key to `states.id` |
| `district_id` | BIGINT | NOT NULL | Foreign key to `districts.id` |
| `thana_id` | BIGINT | NOT NULL | Foreign key to `thanas.id` |
| `village_id` | BIGINT | NULLABLE | Foreign key to `villages.id` |
| `custom_village_name` | VARCHAR | NULLABLE | Custom village name if not in list |
| `city` | VARCHAR | NULLABLE | City name (backward compatibility) |
| `show_public` | BOOLEAN | NOT NULL, DEFAULT TRUE | Whether to show in public donor list |
| `created_at` | TIMESTAMP | NOT NULL | Donation creation timestamp |
| `updated_at` | TIMESTAMP | NOT NULL | Last update timestamp |

**Indexes**: 
- Primary key on `id`
- Foreign keys: `country_id`, `state_id`, `district_id`, `thana_id`, `village_id`

**Relationships**: 
- Many-to-One with `countries`
- Many-to-One with `states`
- Many-to-One with `districts`
- Many-to-One with `thanas`
- Many-to-One with `villages`

**Note**: This table only contains **verified** donations. Unverified payment confirmations are stored in `donation_confirmations`.

---

## 3. **donation_confirmations** (Payment Confirmations)

**Purpose**: Stores payment confirmation requests from users (UPI/Bank Transfer) awaiting admin verification.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NULLABLE | Payer's name |
| `mobile` | VARCHAR | NULLABLE | Payer's mobile number (10 digits) |
| `amount` | DECIMAL(19,2) | NOT NULL, POSITIVE | Payment amount in ₹ |
| `method` | VARCHAR | NOT NULL | Payment method ("UPI", "Bank Transfer") |
| `utr` | VARCHAR | NULLABLE, UNIQUE | UTR/Transaction ID (optional if screenshot provided) |
| `transaction_screenshot` | VARCHAR | NULLABLE | URL to uploaded transaction screenshot |
| `message` | TEXT | NULLABLE | Optional message from payer |
| `purpose` | VARCHAR | NULLABLE | Payment purpose (e.g., "Donation", "Seva Booking - Annapurna Seva") |
| `status` | ENUM | NOT NULL, DEFAULT 'PENDING' | Status: PENDING, VERIFIED, REJECTED |
| `created_at` | TIMESTAMP | NOT NULL | Confirmation submission timestamp |
| `verified_at` | TIMESTAMP | NULLABLE | Admin verification timestamp |
| `verified_by` | VARCHAR | NULLABLE | Admin user ID who verified |
| `admin_note` | TEXT | NULLABLE | Admin's verification note |

**Indexes**: 
- Primary key on `id`
- Unique index on `utr` (if provided)

**Relationships**: None (standalone table)

**Business Logic**: 
- Either `utr` OR `transaction_screenshot` must be provided (validated in service layer)
- When status changes to `VERIFIED`, a corresponding record is created in `donations` table
- When status is `REJECTED`, no donation record is created

---

## 4. **updates** (Construction Updates)

**Purpose**: Stores temple construction progress updates with images.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `title` | VARCHAR | NOT NULL | Update title |
| `message` | TEXT | NOT NULL | Update description/content |
| `image_url` | VARCHAR | NULLABLE | Single image URL (backward compatibility) |
| `is_featured` | BOOLEAN | NOT NULL, DEFAULT FALSE | Whether to show as hero image |
| `is_published` | BOOLEAN | NOT NULL, DEFAULT TRUE | Whether update is published |
| `created_at` | TIMESTAMP | NOT NULL | Update creation timestamp |

**Indexes**: 
- Primary key on `id`

**Relationships**: 
- One-to-Many with `update_images` (collection table)

**Note**: Supports both single image (`image_url`) and multiple images (`update_images` table) for backward compatibility.

---

## 5. **update_images** (Construction Update Images)

**Purpose**: Stores multiple image URLs for each construction update (collection table).

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `update_id` | BIGINT | NOT NULL, FOREIGN KEY | References `updates.id` |
| `image_url` | VARCHAR | NOT NULL | Image URL/path |

**Indexes**: 
- Foreign key on `update_id` (references `updates.id`)

**Relationships**: 
- Many-to-One with `updates`

**Note**: This is a JPA `@ElementCollection` table, automatically managed by Hibernate.

---

## 6. **expenses** (Temple Expenses)

**Purpose**: Tracks temple construction and operational expenses.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `description` | VARCHAR | NOT NULL | Expense description |
| `amount` | DECIMAL(19,2) | NOT NULL | Expense amount in ₹ |
| `category` | VARCHAR | NULLABLE | Expense category |
| `notes` | TEXT | NULLABLE | Additional notes |
| `purchase_date` | DATE | NOT NULL | Date of purchase/expense |
| `supporting_document` | VARCHAR | NULLABLE | URL to supporting document |
| `created_at` | TIMESTAMP | NOT NULL | Record creation timestamp |
| `updated_at` | TIMESTAMP | NOT NULL | Last update timestamp |

**Indexes**: 
- Primary key on `id`

**Relationships**: None (standalone table)

---

## 7. **events** (Special Events & Festivals)

**Purpose**: Stores information about temple events and festivals (bilingual: English + Hindi).

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | Event name (English) |
| `name_hi` | VARCHAR | NOT NULL | Event name (Hindi) |
| `date_range` | VARCHAR | NOT NULL | Event date range (English) |
| `date_range_hi` | VARCHAR | NOT NULL | Event date range (Hindi) |
| `short_description` | TEXT | NOT NULL | Short description (English) |
| `short_description_hi` | TEXT | NOT NULL | Short description (Hindi) |
| `morning_schedule` | TEXT | NOT NULL | Morning schedule (English) |
| `morning_schedule_hi` | TEXT | NOT NULL | Morning schedule (Hindi) |
| `afternoon_schedule` | TEXT | NOT NULL | Afternoon schedule (English) |
| `afternoon_schedule_hi` | TEXT | NOT NULL | Afternoon schedule (Hindi) |
| `evening_schedule` | TEXT | NOT NULL | Evening schedule (English) |
| `evening_schedule_hi` | TEXT | NOT NULL | Evening schedule (Hindi) |
| `created_at` | TIMESTAMP | NOT NULL | Event creation timestamp |
| `updated_at` | TIMESTAMP | NOT NULL | Last update timestamp |

**Indexes**: 
- Primary key on `id`

**Relationships**: 
- One-to-Many with `event_media`

---

## 8. **event_media** (Event Images/Videos)

**Purpose**: Stores media files (images/videos) associated with events.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `event_id` | BIGINT | NOT NULL, FOREIGN KEY | References `events.id` |
| `media_url` | VARCHAR | NOT NULL | Media file URL/path |
| `media_type` | VARCHAR(20) | NOT NULL | Media type: "IMAGE" or "VIDEO" |
| `original_name` | VARCHAR | NULLABLE | Original file name |
| `created_at` | TIMESTAMP | NOT NULL | Media upload timestamp |
| `deleted` | BOOLEAN | NOT NULL, DEFAULT FALSE | Soft delete flag |
| `deleted_at` | TIMESTAMP | NULLABLE | Soft delete timestamp |

**Indexes**: 
- Primary key on `id`
- Foreign key on `event_id` (references `events.id`)

**Relationships**: 
- Many-to-One with `events`

**Note**: Uses soft delete pattern (not physically deleted).

---

## 9. **team_members** (Temple Team Members)

**Purpose**: Stores information about temple team members with photos.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | Team member name |
| `position` | VARCHAR | NOT NULL | Team member position/role |
| `mobile_number` | VARCHAR | NULLABLE | Contact mobile number |
| `image_url` | VARCHAR | NOT NULL | Profile photo URL/path |
| `original_file_name` | VARCHAR | NULLABLE | Original uploaded file name |
| `display_order` | INTEGER | NOT NULL, DEFAULT 0 | Display order for sorting |
| `created_at` | TIMESTAMP | NOT NULL | Record creation timestamp |
| `updated_at` | TIMESTAMP | NOT NULL | Last update timestamp |

**Indexes**: 
- Primary key on `id`

**Relationships**: None (standalone table)

---

## 10. **sankalpam** (Prayer Intentions)

**Purpose**: Stores devotee prayer intentions for daily puja.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `full_name` | VARCHAR | NOT NULL | Devotee's full name |
| `gotra` | VARCHAR | NULLABLE | Devotee's gotra |
| `city` | VARCHAR | NULLABLE | Devotee's city |
| `prayer` | TEXT | NOT NULL | Prayer/intention text |
| `created_at` | TIMESTAMP | NOT NULL | Submission timestamp |
| `updated_at` | TIMESTAMP | NOT NULL | Last update timestamp |

**Indexes**: 
- Primary key on `id`

**Relationships**: None (standalone table)

---

## 11. **prasad_sponsorships** (Prasad Sponsorships)

**Purpose**: Stores prasad sponsorship requests from devotees.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | Sponsor's name |
| `occasion` | VARCHAR | NULLABLE | Occasion (e.g., "Birthday", "Anniversary") |
| `preferred_date` | DATE | NOT NULL | Preferred sponsorship date |
| `created_at` | TIMESTAMP | NOT NULL | Request submission timestamp |
| `updated_at` | TIMESTAMP | NOT NULL | Last update timestamp |

**Indexes**: 
- Primary key on `id`

**Relationships**: None (standalone table)

---

## 12. **countries** (Country Master Data)

**Purpose**: Master data table for countries.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL, UNIQUE | Country name |
| `code` | VARCHAR | NULLABLE | Country code (e.g., "IN") |

**Indexes**: 
- Primary key on `id`
- Unique index on `name`

**Relationships**: 
- One-to-Many with `states`

---

## 13. **states** (State Master Data)

**Purpose**: Master data table for states/union territories.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | State name |
| `code` | VARCHAR | NULLABLE | State code |
| `country_id` | BIGINT | NOT NULL, FOREIGN KEY | References `countries.id` |

**Indexes**: 
- Primary key on `id`
- Foreign key on `country_id` (references `countries.id`)

**Relationships**: 
- Many-to-One with `countries`
- One-to-Many with `districts`

---

## 14. **districts** (District Master Data)

**Purpose**: Master data table for districts/cities.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | District name |
| `state_id` | BIGINT | NOT NULL, FOREIGN KEY | References `states.id` |

**Indexes**: 
- Primary key on `id`
- Foreign key on `state_id` (references `states.id`)

**Relationships**: 
- Many-to-One with `states`
- One-to-Many with `thanas`

---

## 15. **thanas** (Thana/Block Master Data)

**Purpose**: Master data table for thanas/blocks.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | Thana/block name |
| `district_id` | BIGINT | NOT NULL, FOREIGN KEY | References `districts.id` |

**Indexes**: 
- Primary key on `id`
- Foreign key on `district_id` (references `districts.id`)

**Relationships**: 
- Many-to-One with `districts`
- One-to-Many with `villages`

---

## 16. **villages** (Village Master Data)

**Purpose**: Master data table for villages.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | BIGINT | PRIMARY KEY, AUTO_INCREMENT | Unique identifier |
| `name` | VARCHAR | NOT NULL | Village name |
| `thana_id` | BIGINT | NOT NULL, FOREIGN KEY | References `thanas.id` |
| `active` | BOOLEAN | NOT NULL, DEFAULT TRUE | Whether village is active |

**Indexes**: 
- Primary key on `id`
- Foreign key on `thana_id` (references `thanas.id`)

**Relationships**: 
- Many-to-One with `thanas`

---

## Entity Relationships Diagram

```
countries (1) ──< (M) states (1) ──< (M) districts (1) ──< (M) thanas (1) ──< (M) villages
                                                                                    │
                                                                                    │ (M)
                                                                                    │
                                                                                    ▼
                                                                              donations
                                                                                    │
                                                                                    │
                                                                                    ▼
                                                                    donation_confirmations
                                                                                    │
                                                                                    │ (when verified)
                                                                                    ▼
                                                                              donations

events (1) ──< (M) event_media

updates (1) ──< (M) update_images

users (standalone)
expenses (standalone)
team_members (standalone)
sankalpam (standalone)
prasad_sponsorships (standalone)
```

---

## Key Business Rules

### 1. **Donation Flow**
- User submits payment confirmation → `donation_confirmations` (status: PENDING)
- Admin verifies → `donation_confirmations` (status: VERIFIED) + creates record in `donations`
- Admin rejects → `donation_confirmations` (status: REJECTED), no donation record created

### 2. **Location Hierarchy**
- Country → State → District → Thana → Village
- Donations must specify all levels except village (optional)

### 3. **Image Storage**
- Construction updates: Multiple images via `update_images` collection table
- Events: Multiple media files via `event_media` table
- Team members: Single image per member
- Expenses: Optional supporting document URL

### 4. **Soft Deletes**
- `event_media`: Uses `deleted` flag (soft delete)
- Other tables: Physical deletes (no soft delete)

### 5. **Bilingual Support**
- `events`: Stores both English and Hindi versions of all text fields

---

## Database Statistics Queries

### Total Donations
```sql
SELECT SUM(amount) AS total_amount, COUNT(*) AS total_donors 
FROM donations;
```

### Remaining Amount
```sql
SELECT 
  (SELECT COALESCE(SUM(amount), 0) FROM donations) - 
  (SELECT COALESCE(SUM(amount), 0) FROM expenses) AS remaining_amount;
```

### Pending Confirmations
```sql
SELECT COUNT(*) FROM donation_confirmations WHERE status = 'PENDING';
```

---

## Database Initialization

The application uses `DataInitializer.java` to:
- Create default admin user (if not exists)
- Seed location master data (countries, states, districts, thanas, villages)

---

## Notes

1. **H2 vs MySQL**: 
   - H2 is used for local development (in-memory, resets on restart)
   - MySQL is used in production (persistent data)

2. **DDL Auto Mode**: 
   - Set to `update` - Hibernate automatically creates/updates tables based on entities
   - No manual SQL scripts required

3. **Connection Pooling**: 
   - Production uses HikariCP with optimized settings for t3.micro EC2 instance

4. **File Storage**: 
   - Images/files are stored on filesystem (not in database)
   - Database only stores file paths/URLs

---

**Last Updated**: 2025-01-19  
**Database Version**: Schema v1.0  
**Total Tables**: 15

