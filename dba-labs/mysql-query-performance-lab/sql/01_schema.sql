-- Creates the shoplab database: a small online shop.
-- Secondary indexes are missing ON PURPOSE, so the queries start slow.
-- Foreign keys are left out too, because InnoDB creates an index for each one.
-- WARNING: drops and recreates the shoplab database.
DROP DATABASE IF EXISTS shoplab;
CREATE DATABASE shoplab CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE shoplab;

CREATE TABLE customers (
  id         INT UNSIGNED NOT NULL PRIMARY KEY,
  email      VARCHAR(120) NOT NULL,
  full_name  VARCHAR(100) NOT NULL,
  country    CHAR(2)      NOT NULL,
  created_at DATETIME     NOT NULL
) ENGINE=InnoDB;

CREATE TABLE products (
  id          INT UNSIGNED      NOT NULL PRIMARY KEY,
  name        VARCHAR(120)      NOT NULL,
  category_id SMALLINT UNSIGNED NOT NULL,
  price       DECIMAL(10,2)     NOT NULL
) ENGINE=InnoDB;

CREATE TABLE orders (
  id               INT UNSIGNED  NOT NULL PRIMARY KEY,
  customer_id      INT UNSIGNED  NOT NULL,
  status           VARCHAR(12)   NOT NULL,
  total            DECIMAL(12,2) NOT NULL,
  shipping_address VARCHAR(200)  NOT NULL,
  created_at       DATETIME      NOT NULL
) ENGINE=InnoDB;

CREATE TABLE order_items (
  id         INT UNSIGNED     NOT NULL PRIMARY KEY,
  order_id   INT UNSIGNED     NOT NULL,
  product_id INT UNSIGNED     NOT NULL,
  quantity   TINYINT UNSIGNED NOT NULL,
  unit_price DECIMAL(10,2)    NOT NULL
) ENGINE=InnoDB;

CREATE TABLE product_reviews (
  id          INT UNSIGNED     NOT NULL PRIMARY KEY,
  product_id  INT UNSIGNED     NOT NULL,
  customer_id INT UNSIGNED     NOT NULL,
  rating      TINYINT UNSIGNED NOT NULL,
  is_approved TINYINT(1)       NOT NULL,
  body        VARCHAR(500)     NOT NULL,
  created_at  DATETIME         NOT NULL
) ENGINE=InnoDB;
