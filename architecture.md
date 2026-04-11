# Architecture Overview

# System Design

User → EC2 Instance → Docker → WordPress + MySQL → EBS Volume


# Components Explanation

# EC2 Instance
The EC2 instance hosts the entire application environment. It runs Docker and Docker Compose to manage containers.

 Docker
Docker is used to containerize the application:
- WordPress (frontend CMS)
- MySQL (database backend)

Docker Compose manages both services together.



# WordPress Container WordPress runs as the web application and connects to the MySQL database using environment variables defined in the `.env` file.



# MySQL Container
MySQL stores all WordPress data such as:
- Posts
- Users
- Settings

Its data is stored in a Docker volume backed by EBS for persistence.



# EBS Volume
An EBS volume is used to ensure database persistence. This means data is not lost when:
- Containers restart
- EC2 instance reboots



# Backup Script (backup.sh)

A backup script is included to manually or automatically back up the MySQL database.

# Purpose:
- Protect database from accidental loss
- Allow recovery of WordPress data
- Create timestamped backups

# How it works:
- The script runs `mysqldump` inside the MySQL container
- It exports all databases into a `.sql` file
- The file is saved in a `backups/` directory with a timestamp

# Command used:
- `docker exec mysql mysqldump`

# Output:
- Backup files like:

