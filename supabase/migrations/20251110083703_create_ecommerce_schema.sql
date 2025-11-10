/*
  # E-Commerce Platform Database Schema

  ## Overview
  This migration creates the complete database schema for a production-ready e-commerce platform
  with authentication, product catalog, and shopping cart functionality.

  ## New Tables
  
  ### 1. `products`
  Stores product catalog information
  - `id` (uuid, primary key) - Unique product identifier
  - `name` (text) - Product name
  - `description` (text) - Detailed product description
  - `price` (decimal) - Product price
  - `image_url` (text) - Product image URL
  - `stock` (integer) - Available inventory
  - `category` (text) - Product category
  - `created_at` (timestamptz) - Creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp

  ### 2. `cart_items`
  Stores shopping cart items for authenticated users
  - `id` (uuid, primary key) - Unique cart item identifier
  - `user_id` (uuid, foreign key) - References auth.users
  - `product_id` (uuid, foreign key) - References products
  - `quantity` (integer) - Item quantity
  - `created_at` (timestamptz) - When item was added
  - `updated_at` (timestamptz) - Last update timestamp

  ## Security (RLS Policies)
  
  ### Products Table
  - Public read access (anyone can browse products)
  - No write access (products managed by admin only)
  
  ### Cart Items Table
  - Users can only view their own cart items
  - Users can only add items to their own cart
  - Users can only update their own cart items
  - Users can only delete their own cart items

  ## Indexes
  - Index on cart_items.user_id for fast cart lookups
  - Index on cart_items.product_id for inventory checks
  - Unique constraint on (user_id, product_id) to prevent duplicate cart entries
*/

-- Create products table
CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text NOT NULL,
  price decimal(10, 2) NOT NULL CHECK (price >= 0),
  image_url text NOT NULL,
  stock integer NOT NULL DEFAULT 0 CHECK (stock >= 0),
  category text NOT NULL DEFAULT 'general',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create cart_items table
CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(user_id, product_id)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_cart_items_user_id ON cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_product_id ON cart_items(product_id);

-- Enable RLS on products table
ALTER TABLE products ENABLE ROW LEVEL SECURITY;

-- Products policies: Public read access
CREATE POLICY "Anyone can view products"
  ON products FOR SELECT
  TO public
  USING (true);

-- Enable RLS on cart_items table
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;

-- Cart items policies: Users can only manage their own cart
CREATE POLICY "Users can view own cart items"
  ON cart_items FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can add items to own cart"
  ON cart_items FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own cart items"
  ON cart_items FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own cart items"
  ON cart_items FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);