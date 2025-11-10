# E-Commerce Platform Architecture

## System Overview

This is a modern, production-ready e-commerce platform built with React, TypeScript, and Supabase. The application provides full authentication, product browsing, shopping cart management, and secure database operations with Row Level Security (RLS).

### Tech Stack
- **Frontend**: React 18, TypeScript, Tailwind CSS, Vite
- **Backend**: Supabase (PostgreSQL database, Authentication, Edge Functions)
- **UI/UX**: Lucide React icons, responsive design
- **Deployment**: Vercel (frontend), Supabase (backend)

## Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│              React Frontend (Vercel)                        │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  AuthProvider (Context)                              │ │
│  │  - User session management                           │ │
│  │  - Sign in/up/out handlers                          │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌────────────┬─────────────┬──────────┬────────────────┐ │
│  │   Login    │  Register   │Navigation│  ProductList   │ │
│  │(Auth Form) │(Auth Form)  │  (Nav)   │  (Grid View)   │ │
│  └────────────┴─────────────┴──────────┴────────────────┘ │
│                                                             │
│  ┌─────────────────┬──────────────────────────────────────┐ │
│  │ ProductDetail   │          Cart                        │ │
│  │ (Single View)   │    (Cart Management)                 │ │
│  └─────────────────┴──────────────────────────────────────┘ │
└───────────────────────┬─────────────────────────────────────┘
                        │
                        │ Supabase JS Client
                        │ (REST API / Real-time)
                        │
┌───────────────────────▼─────────────────────────────────────┐
│            Supabase Backend (Cloud)                         │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  Authentication Service                              │ │
│  │  - Email/Password auth                               │ │
│  │  - Session management                                │ │
│  │  - JWT tokens                                        │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  PostgreSQL Database with RLS                        │ │
│  │  ┌────────────┐  ┌────────────┐                     │ │
│  │  │  products  │  │ cart_items │                     │ │
│  │  │  (public)  │  │  (private) │                     │ │
│  │  └────────────┘  └────────────┘                     │ │
│  │  - Row Level Security policies                       │ │
│  │  - Foreign key constraints                           │ │
│  └──────────────────────────────────────────────────────┘ │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐ │
│  │  Edge Function: seed-products                        │ │
│  │  - Fetches products from FakeStoreAPI                │ │
│  │  - Seeds database on first run                       │ │
│  └──────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                        │
                        │ HTTP Fetch
                        │
┌───────────────────────▼─────────────────────────────────────┐
│        External API: FakeStoreAPI                           │
│        https://fakestoreapi.com/products                    │
└─────────────────────────────────────────────────────────────┘
```

## Data Flow

### 1. Authentication Flow
1. User opens application → `AuthProvider` checks session
2. If no session → Display `Login` or `Register` component
3. User submits credentials → `supabase.auth.signInWithPassword()` or `signUp()`
4. Supabase validates credentials and returns JWT token
5. Session stored in browser → User redirected to main app
6. `onAuthStateChange` listener updates user state across app

### 2. Product Browsing Flow
1. User authenticated → `ProductList` component mounts
2. Component calls `supabase.from('products').select('*')`
3. RLS policy allows public read access
4. Products fetched and displayed in responsive grid
5. User can filter by category (client-side filtering)
6. Click "View" → Navigate to `ProductDetail` component

### 3. Product Detail Flow
1. `ProductDetail` receives product ID
2. Fetches single product: `supabase.from('products').select('*').eq('id', productId)`
3. User adjusts quantity with +/- buttons
4. Click "Add to Cart" → Triggers `handleAddToCart()`

### 4. Add to Cart Flow
1. Check if item exists: `supabase.from('cart_items').select().eq('user_id').eq('product_id')`
2. If exists → Update quantity: `supabase.from('cart_items').update({quantity})`
3. If new → Insert item: `supabase.from('cart_items').insert({user_id, product_id, quantity})`
4. RLS policies ensure user can only modify their own cart
5. Cart badge updates via `cartUpdateTrigger` state

### 5. Cart Management Flow
1. User clicks cart icon → Navigate to `Cart` component
2. Fetch cart items: `supabase.from('cart_items').select('*, products(*)')`
3. RLS policy ensures only user's own items are returned
4. Display items with product details (JOIN via foreign key)
5. Update quantity → `supabase.from('cart_items').update()`
6. Remove item → `supabase.from('cart_items').delete()`
7. Calculate totals client-side

## API Endpoints

All API calls go through Supabase client library which handles authentication automatically.

### Products API

| Operation | Method | Endpoint | Parameters | Response | RLS |
|-----------|--------|----------|------------|----------|-----|
| List all products | GET | `from('products').select('*')` | None | Product[] | Public read |
| Get single product | GET | `from('products').select('*').eq('id', id)` | id: uuid | Product | Public read |
| Filter by category | GET | `from('products').select('*').eq('category', cat)` | category: string | Product[] | Public read |

### Cart API

| Operation | Method | Endpoint | Parameters | Response | RLS |
|-----------|--------|----------|------------|----------|-----|
| Get user cart | GET | `from('cart_items').select('*, products(*)')` | user_id (auto) | CartItem[] | User's own cart only |
| Add to cart | POST | `from('cart_items').insert()` | {user_id, product_id, quantity} | CartItem | User can only add to own cart |
| Update quantity | PATCH | `from('cart_items').update()` | {quantity} | CartItem | User can only update own items |
| Remove item | DELETE | `from('cart_items').delete()` | item_id | Success | User can only delete own items |

### Authentication API

| Operation | Method | Function | Parameters | Response |
|-----------|--------|----------|------------|----------|
| Sign Up | POST | `supabase.auth.signUp()` | {email, password} | {user, session} |
| Sign In | POST | `supabase.auth.signInWithPassword()` | {email, password} | {user, session} |
| Sign Out | POST | `supabase.auth.signOut()` | None | Success |
| Get Session | GET | `supabase.auth.getSession()` | None | {session} |

## Database Schema

### products Table

```sql
CREATE TABLE products (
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

-- RLS: Public read access
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view products" ON products FOR SELECT TO public USING (true);
```

### cart_items Table

```sql
CREATE TABLE cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(user_id, product_id)
);

-- RLS: Users can only access their own cart
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own cart items" ON cart_items FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Users can add items to own cart" ON cart_items FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own cart items" ON cart_items FOR UPDATE TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own cart items" ON cart_items FOR DELETE TO authenticated USING (auth.uid() = user_id);
```

## State Management

### Global State (Context API)

**AuthContext** (`src/contexts/AuthContext.tsx`)
- User session state
- Authentication methods (signIn, signUp, signOut)
- Loading state
- Subscription to auth changes via `onAuthStateChange`

### Local State

**App Component**
- `view`: Current page (products | productDetail | cart)
- `selectedProductId`: ID of product being viewed
- `showRegister`: Toggle between login/register forms
- `cartUpdateTrigger`: Counter to trigger cart refetch

**ProductList Component**
- `products`: Array of all products
- `loading`: Data fetching state
- `filter`: Current category filter
- `categories`: Unique categories from products

**ProductDetail Component**
- `product`: Single product data
- `loading`: Data fetching state
- `quantity`: Selected quantity
- `notification`: Success message

**Cart Component**
- `cartItems`: Array of cart items with product details
- `loading`: Data fetching state

**Navigation Component**
- `cartCount`: Total number of items in cart

## Security Features

### Row Level Security (RLS)

All database tables have RLS enabled with strict policies:

1. **Products**: Public read-only access
2. **Cart Items**: Users can only CRUD their own cart items
3. **Authentication**: Managed by Supabase auth service

### Authentication Security

- Passwords hashed by Supabase (bcrypt)
- JWT tokens for session management
- Automatic token refresh
- Secure HTTP-only cookies (optional)

### Client-Side Security

- All API calls authenticated with JWT
- RLS enforced at database level
- No sensitive data in client code
- Environment variables for API keys

## Deployment

### Frontend Deployment (Vercel)

1. Connect GitHub repository to Vercel
2. Configure environment variables:
   - `VITE_SUPABASE_URL`: Your Supabase project URL
   - `VITE_SUPABASE_ANON_KEY`: Your Supabase anonymous key
3. Build command: `npm run build`
4. Output directory: `dist`
5. Deploy → Automatic CI/CD on every push

### Backend (Supabase)

Already hosted and managed by Supabase:
- PostgreSQL database
- Authentication service
- Edge Functions
- Real-time subscriptions (optional)

### Database Migrations

Apply migrations via Supabase CLI or dashboard:
```bash
supabase migration new create_ecommerce_schema
# Edit migration file
supabase db push
```

## Performance Optimizations

1. **Images**: Using optimized images from external API
2. **Lazy Loading**: Components loaded on demand
3. **Memoization**: React state management minimizes re-renders
4. **Database Indexes**: Created on foreign keys and frequently queried columns
5. **CDN**: Vercel serves static assets via CDN
6. **Edge Functions**: Global deployment for low latency

## Future Enhancements

- Payment integration (Stripe)
- Order history
- Product search
- User reviews and ratings
- Wishlist functionality
- Email notifications
- Admin dashboard
- Inventory management
- Real-time stock updates
- Social authentication (Google, GitHub)
