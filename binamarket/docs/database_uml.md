# BinaMarket — Local SQLite Database Schema (15 Tables)

## Entity-Relationship Diagram

```mermaid
erDiagram
    wilayas ||--o{ communes : contains
    wilayas ||--o{ users : locates
    wilayas ||--o{ suppliers : locates
    wilayas ||--o{ professionals : locates
    wilayas ||--o{ projects : locates
    wilayas ||--o{ orders : delivers_to
    communes ||--o{ orders : delivers_to
    users ||--o{ projects : owns
    users ||--o{ premium_requests : submits
    users ||--o{ notifications : receives
    suppliers ||--o{ store_products : supplies
    projects ||--o{ project_phases : has
    projects ||--o{ project_expenses : tracks
    projects ||--o{ calculator_estimates : estimates
    projects ||--o{ orders : places
    projects ||--o{ premium_requests : references
    project_phases ||--o{ project_expenses : categorizes
    calculator_estimates ||--o{ calculator_material_items : contains
    store_products ||--o{ calculator_material_items : maps_to
    store_products ||--o{ order_items : ordered_in
    orders ||--o{ order_items : includes
    professionals ||--o{ premium_requests : assigned_to

    wilayas {
        INTEGER code PK
        TEXT name
        TEXT region
        REAL lat
        REAL lng
        INTEGER delivery_available
        REAL delivery_fee
        TEXT remote_id
    }

    communes {
        INTEGER id PK
        INTEGER wilaya_code FK
        TEXT name
        TEXT ar_name
        TEXT post_code
        REAL latitude
        REAL longitude
    }

    users {
        INTEGER id PK
        TEXT remote_id
        TEXT name
        TEXT email
        TEXT phone
        INTEGER wilaya_code FK
        INTEGER commune_id FK
        TEXT address
        TEXT profile_image_path
        TEXT created_at
    }

    suppliers {
        INTEGER id PK
        TEXT remote_id
        TEXT name
        INTEGER wilaya_code FK
        TEXT phone
        REAL rating
        INTEGER is_verified
        TEXT created_at
    }

    professionals {
        INTEGER id PK
        TEXT remote_id
        TEXT name
        TEXT specialty
        INTEGER wilaya_code FK
        TEXT bio
        REAL rating
        TEXT photo_url
        TEXT created_at
    }

    store_products {
        INTEGER id PK
        TEXT remote_id
        TEXT name
        TEXT category
        TEXT unit
        REAL price
        INTEGER stock
        TEXT image_url
        TEXT spec_badge
        TEXT norm_badge
        TEXT updated_label
        TEXT delivery_label
        INTEGER has_delivery
        INTEGER supplier_id FK
    }

    projects {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER user_id FK
        TEXT name
        TEXT building_type
        REAL land_area_m2
        REAL total_budget
        INTEGER wilaya_code FK
        TEXT status
        TEXT created_at
    }

    project_phases {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER project_id FK
        TEXT name
        INTEGER order_index
        REAL allocated_budget
        TEXT status
        INTEGER progress_percent
    }

    project_expenses {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER project_id FK
        INTEGER phase_id FK
        REAL amount
        TEXT description
        TEXT expense_date
    }

    calculator_estimates {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER project_id FK
        TEXT title
        TEXT building_type
        REAL area_m2
        INTEGER level_index
        INTEGER loss_percent
        TEXT created_at
    }

    calculator_material_items {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER estimate_id FK
        TEXT material_name
        REAL quantity
        TEXT unit
        INTEGER product_id FK
    }

    orders {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER project_id FK
        TEXT status
        INTEGER wilaya_code FK
        INTEGER commune_id FK
        TEXT address
        TEXT delivery_method
        TEXT payment_method
        REAL delivery_fee
        REAL total
        TEXT created_at
    }

    order_items {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER order_id FK
        INTEGER product_id FK
        INTEGER quantity
        REAL unit_price
    }

    premium_requests {
        INTEGER id PK
        TEXT remote_id
        INTEGER synced
        INTEGER user_id FK
        INTEGER project_id FK
        INTEGER professional_id FK
        TEXT service_type
        TEXT status
        TEXT message
        REAL price
        TEXT attachment_path
        TEXT created_at
    }

    notifications {
        INTEGER id PK
        INTEGER user_id FK
        TEXT title
        TEXT body
        TEXT type
        INTEGER is_read
        TEXT created_at
    }
```

## Table List

| # | Table | Ownership | Primary Key | Foreign Keys |
|---|---|---|---|---|
| 1 | `wilayas` | Server-owned | `code` | — |
| 2 | `communes` | Server-owned | `id` | `wilaya_code -> wilayas(code) ON DELETE CASCADE` |
| 3 | `users` | Cached profile | `id` | `wilaya_code -> wilayas(code) ON DELETE SET NULL` |
| 4 | `suppliers` | Server-owned | `id` | `wilaya_code -> wilayas(code) ON DELETE SET NULL` |
| 5 | `professionals` | Server-owned | `id` | `wilaya_code -> wilayas(code) ON DELETE SET NULL` |
| 6 | `store_products` | Server-owned | `id` | `supplier_id -> suppliers(id) ON DELETE SET NULL` |
| 7 | `projects` | User-owned | `id` | `user_id -> users(id) ON DELETE CASCADE`, `wilaya_code -> wilayas(code) ON DELETE SET NULL` |
| 8 | `project_phases` | User-owned | `id` | `project_id -> projects(id) ON DELETE CASCADE` |
| 9 | `project_expenses` | User-owned | `id` | `project_id -> projects(id) ON DELETE CASCADE`, `phase_id -> project_phases(id) ON DELETE SET NULL` |
| 10 | `calculator_estimates` | User-owned | `id` | `project_id -> projects(id) ON DELETE CASCADE` |
| 11 | `calculator_material_items` | User-owned | `id` | `estimate_id -> calculator_estimates(id) ON DELETE CASCADE`, `product_id -> store_products(id) ON DELETE SET NULL` |
| 12 | `orders` | User-owned | `id` | `project_id -> projects(id) ON DELETE CASCADE`, `wilaya_code -> wilayas(code) ON DELETE SET NULL`, `commune_id -> communes(id) ON DELETE SET NULL` |
| 13 | `order_items` | User-owned | `id` | `order_id -> orders(id) ON DELETE CASCADE`, `product_id -> store_products(id) ON DELETE RESTRICT` |
| 14 | `premium_requests` | User-owned | `id` | `user_id -> users(id) ON DELETE CASCADE`, `project_id -> projects(id) ON DELETE SET NULL`, `professional_id -> professionals(id) ON DELETE SET NULL` |
| 15 | `notifications` | User-owned | `id` | `user_id -> users(id) ON DELETE CASCADE` |
