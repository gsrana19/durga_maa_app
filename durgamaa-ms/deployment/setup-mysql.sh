#!/bin/bash
# PostgreSQL Database Setup Script for DurgaMaa Application
# Run this on EC2 after installing PostgreSQL

set -e

echo "======================================"
echo "DurgaMaa Database Setup"
echo "======================================"

# Database Configuration
DB_NAME="durgamaa_db"
DB_USER="postgres"
DB_PASSWORD="${DB_PASSWORD:-S@ubhash24}"  # Change this!

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}This script will:${NC}"
echo "  1. Create database: $DB_NAME"
echo "  2. Create user: $DB_USER"
echo "  3. Grant privileges"
echo ""
echo -e "${RED}IMPORTANT: Change the default password!${NC}"
echo ""
read -p "Press Enter to continue or Ctrl+C to cancel..."

# Check if PostgreSQL is installed (psql client)
if ! command -v psql &> /dev/null; then
    echo -e "${RED}PostgreSQL (psql) is not installed!${NC}"
    echo "Install it with: sudo apt-get install postgresql postgresql-contrib"
    exit 1
fi

# Create database and user
echo -e "${GREEN}Creating database and user...${NC}"

sudo -u postgres psql <<SQL
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '${DB_USER}') THEN
        CREATE USER ${DB_USER} WITH PASSWORD '${DB_PASSWORD}';
    END IF;
END
$$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_database WHERE datname = '${DB_NAME}') THEN
        CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};
    END IF;
END
$$;

GRANT ALL PRIVILEGES ON DATABASE ${DB_NAME} TO ${DB_USER};
SQL

echo -e "${GREEN}✓ Database setup complete!${NC}"
echo ""
echo "Database Details:"
echo "  Name: $DB_NAME"
echo "  User: $DB_USER"
echo "  Password: $DB_PASSWORD"
echo ""
echo -e "${YELLOW}Add these to /etc/environment:${NC}"
echo "DB_HOST=localhost"
echo "DB_PORT=5432"
echo "DB_NAME=$DB_NAME"
echo "DB_USERNAME=$DB_USER"
echo "DB_PASSWORD=$DB_PASSWORD"
echo ""
echo -e "${GREEN}Tables will be created automatically by Hibernate on first run.${NC}"

