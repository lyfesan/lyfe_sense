# Appwrite Cloud Setup Guide for LyfeSense

Follow this quick guide to set up your Appwrite Cloud project for **LyfeSense**.

---

## 1. Project Configuration

1. Log into your [Appwrite Console](https://cloud.appwrite.io/).
2. Select your **LyfeSense** project.
3. Copy your **Project ID**.
4. Set your variables in `.env`:
   - `APPWRITE_ENDPOINT=https://cloud.appwrite.io/v1` (or your custom domain)
   - `APPWRITE_PROJECT_ID=your_copied_project_id`

---

## 2. Create Database

1. Go to **Databases** in the left menu of Appwrite Console.
2. Click **Create Database**.
3. Set **Database Name**: `LyfeSense DB`
4. Set **Database ID**: `lyfe_sense_db`

---

## 3. Create Collections / Tables & Attributes / Columns

> [!IMPORTANT]
> **Built-in System Fields Note (`$id`, `$createdAt`, `$updatedAt`)**:
> - Appwrite automatically generates a unique **Document ID (`$id`)**, **`$createdAt`**, and **`$updatedAt`** for every single document across all tables.
> - **Do NOT attempt to add an attribute named `$id`, `id`, `$createdAt`, or `$updatedAt` in the Attributes/Columns tab.** Appwrite will reject them because system fields are managed automatically.

> [!TIP]
> **Appwrite Relationship Modal Field Mapping**:
> When creating a **Relationship** column in the Appwrite Console modal:
> - **Relationship option**: Select `One-way relationship` (or `Two-way relationship`)
> - **Related table**: Select target table (`users`, `accounts`, `categories`)
> - **Column key**: Enter the attribute key name for the current table (`userId`, `accountId`, `categoryId`)
> - **Relation**: Select `Many to one`
> - **On deleting a row**: Select `Cascade`

---

### Table 1: `users`
- **Database ID / Table ID**: `users`
- **Permissions**: Under Settings -> Permissions, add role `Users` (or `Any`) with **Create, Read, Update, Delete** permissions.
- **Columns / Attributes**:
  | Column Key | Type | Size / Format | Required | Default / Array |
  | :--- | :--- | :--- | :--- | :--- |
  | `name` | String | 255 | Yes | No |
  | `email` | String | 255 (Email) | Yes | No |
  | `photo` | String | 1000 (URL) | No | No |

---

### Table 2: `accounts`
- **Database ID / Table ID**: `accounts`
- **Permissions**: Add role `Users` with **Create, Read, Update, Delete** permissions.
- **Columns / Attributes**:
  | Column Key | Type | Related Table | Relation | On Delete | Notes |
  | :--- | :--- | :--- | :--- | :--- | :--- |
  | `userId` | Relationship | `users` | Many to one | Cascade | Column key = `userId` |
  | `name` | String | - | - | - | Size: 255, Required: Yes |
- **Indexes** (under the *Indexes* tab):
  - Key: `userId_index` | Type: `Key` | Attributes: `userId` (Order: ASC)

---

### Table 3: `categories`
- **Database ID / Table ID**: `categories`
- **Permissions**: Add role `Users` with **Create, Read, Update, Delete** permissions.
- **Columns / Attributes**:
  | Column Key | Type | Related Table | Relation | On Delete | Notes |
  | :--- | :--- | :--- | :--- | :--- | :--- |
  | `userId` | Relationship | `users` | Many to one | Cascade | Column key = `userId` |
  | `name` | String | - | - | - | Size: 255, Required: Yes |
  | `icon` | String | - | - | - | Size: 255, Required: Yes |
  | `type` | Enum | - | - | - | Elements: `expense`, `income` |
- **Indexes**:
  - Key: `user_type_index` | Type: `Key` | Attributes: `userId`, `type`

---

### Table 4: `expenses`
- **Database ID / Table ID**: `expenses`
- **Permissions**: Add role `Users` with **Create, Read, Update, Delete** permissions.
- **Columns / Attributes**:
  | Column Key | Type | Related Table | Relation | On Delete | Notes |
  | :--- | :--- | :--- | :--- | :--- | :--- |
  | `userId` | Relationship | `users` | Many to one | Cascade | Column key = `userId` |
  | `accountId` | Relationship | `accounts` | Many to one | Cascade | Column key = `accountId` |
  | `categoryId` | Relationship | `categories` | Many to one | Cascade | Column key = `categoryId` |
  | `name` | String | - | - | - | Size: 255, Required: Yes |
  | `amount` | Float | - | - | - | Required: Yes |
  | `date` | String | - | - | - | Required: Yes |
- **Indexes**:
  - Key: `user_date_index` | Type: `Key` | Attributes: `userId`, `date` (Order: DESC)

---

### Table 5: `incomes`
- **Database ID / Table ID**: `incomes`
- **Permissions**: Add role `Users` with **Create, Read, Update, Delete** permissions.
- **Columns / Attributes**:
  | Column Key | Type | Related Table | Relation | On Delete | Notes |
  | :--- | :--- | :--- | :--- | :--- | :--- |
  | `userId` | Relationship | `users` | Many to one | Cascade | Column key = `userId` |
  | `accountId` | Relationship | `accounts` | Many to one | Cascade | Column key = `accountId` |
  | `categoryId` | Relationship | `categories` | Many to one | Cascade | Column key = `categoryId` |
  | `name` | String | - | - | - | Size: 255, Required: Yes |
  | `amount` | Float | - | - | - | Required: Yes |
  | `date` | String | - | - | - | Required: Yes |
- **Indexes**:
  - Key: `user_date_index` | Type: `Key` | Attributes: `userId`, `date` (Order: DESC)

---

## 4. Enable Authentication

1. Go to **Auth** in the Appwrite Console.
2. Ensure **Email / Password** authentication is enabled under **Settings**.
