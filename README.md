# ShopHub - Modern E-Commerce Platform

A production-ready e-commerce platform built with React, TypeScript, and Supabase. Features complete authentication, product browsing, shopping cart management, and secure database operations.

## Features

### Core Functionality
- **User Authentication**: Email/password sign up and login with session management
- **Product Catalog**: Browse 20+ products from multiple categories
- **Product Details**: View detailed product information with high-quality images
- **Shopping Cart**: Add items, update quantities, remove items, and view totals
- **Category Filtering**: Filter products by category for easy browsing
- **Responsive Design**: Works seamlessly on mobile, tablet, and desktop
- **Real-time Updates**: Cart badge updates instantly when items are added

### Security Features
- Row Level Security (RLS) on all database tables
- Secure authentication with JWT tokens
- Users can only access their own cart data
- Password validation and error handling

### UI/UX Highlights
- Beautiful gradient designs for auth pages
- Smooth animations and transitions
- Loading states for better user experience
- Success notifications for cart actions
- Empty state handling for cart
- Low stock indicators on products
- Sticky navigation with cart badge

## Tech Stack

- **Frontend**: React 18, TypeScript, Vite
- **Styling**: Tailwind CSS
- **Icons**: Lucide React
- **Backend**: Supabase (PostgreSQL, Auth, Edge Functions)
- **Deployment**: Vercel (frontend), Supabase (backend)

## Quick Start

### Prerequisites

- Node.js 18+ installed
- Supabase account (automatically configured)

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd <project-directory>
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Environment Setup**

   Environment variables are already configured in `.env`:
   ```
   VITE_SUPABASE_URL=<your-supabase-url>
   VITE_SUPABASE_ANON_KEY=<your-anon-key>
   ```

4. **Database Setup**

   The database is already set up with:
   - Products table (seeded with 20 products)
   - Cart items table
   - Row Level Security policies
   - Authentication enabled

5. **Start development server**
   ```bash
   npm run dev
   ```

6. **Open in browser**

   Navigate to `http://localhost:5173`

## Usage

### Getting Started

1. **Create an account**
   - Click "Sign Up" on the login page
   - Enter your email and password (min 6 characters)
   - Confirm your password
   - Click "Sign Up"

2. **Browse products**
   - View all products on the home page
   - Use category filters to narrow down selection
   - Click "View" to see product details

3. **Add to cart**
   - Click "Add" button on product cards for quick add
   - Or view product details and select custom quantity
   - Watch the cart badge update in real-time

4. **Manage cart**
   - Click the cart icon in navigation
   - Update quantities with +/- buttons
   - Remove items with trash icon
   - View order summary with totals

5. **Sign out**
   - Click "Sign Out" in navigation when done

## Project Structure

```
├── src/
│   ├── components/          # React components
│   │   ├── Login.tsx       # Login form
│   │   ├── Register.tsx    # Registration form
│   │   ├── Navigation.tsx  # Top navigation bar
│   │   ├── ProductList.tsx # Product grid with filters
│   │   ├── ProductDetail.tsx # Single product view
│   │   └── Cart.tsx        # Shopping cart
│   ├── contexts/
│   │   └── AuthContext.tsx # Authentication context
│   ├── lib/
│   │   └── supabase.ts     # Supabase client & types
│   ├── App.tsx             # Main app component
│   ├── main.tsx            # App entry point
│   └── index.css           # Global styles
├── supabase/
│   └── functions/
│       └── seed-products/  # Edge function for seeding
├── ARCHITECTURE.md         # Technical documentation
├── PROMPTS_USED.md        # Development prompts log
└── README.md              # This file
```

## Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run preview` - Preview production build
- `npm run lint` - Run ESLint
- `npm run typecheck` - Run TypeScript type checking

## Database Schema

### Products Table
- `id`: UUID primary key
- `name`: Product name
- `description`: Product description
- `price`: Decimal price
- `image_url`: Product image URL
- `stock`: Available inventory
- `category`: Product category
- `created_at`, `updated_at`: Timestamps

### Cart Items Table
- `id`: UUID primary key
- `user_id`: Foreign key to auth.users
- `product_id`: Foreign key to products
- `quantity`: Item quantity
- `created_at`, `updated_at`: Timestamps

## API Documentation

See [ARCHITECTURE.md](./ARCHITECTURE.md) for complete API documentation including:
- Authentication endpoints
- Product queries
- Cart operations
- Database schema
- Security policies

## Deployment

### Deploy Frontend to Vercel

1. Push code to GitHub
2. Connect repository to Vercel
3. Add environment variables:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
4. Deploy automatically

### Backend (Supabase)

Backend is already deployed and managed by Supabase:
- Database hosted and backed up
- Authentication service active
- Edge functions deployed
- Automatic scaling

## Development Notes

- Products are fetched from FakeStoreAPI and seeded once
- Authentication uses Supabase's built-in auth system
- Cart data is stored per user with RLS enforcement
- All database operations are type-safe with TypeScript

## Troubleshooting

**Issue**: Can't log in after registration
- **Solution**: Check that you used a valid email format and password length (6+ chars)

**Issue**: Cart badge not updating
- **Solution**: Refresh the page or check network connection

**Issue**: Products not loading
- **Solution**: Ensure Supabase connection is active and database is seeded

**Issue**: Build fails
- **Solution**: Run `npm run typecheck` to identify type errors

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## License

MIT License - feel free to use this project for learning or commercial purposes.

## Acknowledgments

- Product data from [FakeStoreAPI](https://fakestoreapi.com)
- Icons from [Lucide React](https://lucide.dev)
- Database and auth by [Supabase](https://supabase.com)
- Built with [Vite](https://vitejs.dev) and [React](https://react.dev)

## Support

For issues or questions:
1. Check [ARCHITECTURE.md](./ARCHITECTURE.md) for technical details
2. Review [PROMPTS_USED.md](./PROMPTS_USED.md) for development process
3. Open an issue on GitHub

---

**Built with ❤️ in under 30 minutes**
