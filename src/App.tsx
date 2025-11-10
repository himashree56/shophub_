import { useState } from 'react';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import { Login } from './components/Login';
import { Register } from './components/Register';
import { Navigation } from './components/Navigation';
import { ProductList } from './components/ProductList';
import { ProductDetail } from './components/ProductDetail';
import { Cart } from './components/Cart';
import { supabase, type Product } from './lib/supabase';

type View = 'products' | 'productDetail' | 'cart';

function AppContent() {
  const { user, loading } = useAuth();
  const [view, setView] = useState<View>('products');
  const [selectedProductId, setSelectedProductId] = useState<string | null>(null);
  const [showRegister, setShowRegister] = useState(false);
  const [cartUpdateTrigger, setCartUpdateTrigger] = useState(0);

  const handleViewProduct = (id: string) => {
    setSelectedProductId(id);
    setView('productDetail');
  };

  const handleAddToCart = async (product: Product, quantity: number = 1) => {
    if (!user) return;

    try {
      const { data: existingItem } = await supabase
        .from('cart_items')
        .select('*')
        .eq('user_id', user.id)
        .eq('product_id', product.id)
        .maybeSingle();

      if (existingItem) {
        const { error } = await supabase
          .from('cart_items')
          .update({
            quantity: existingItem.quantity + quantity,
            updated_at: new Date().toISOString(),
          })
          .eq('id', existingItem.id);

        if (error) throw error;
      } else {
        const { error } = await supabase.from('cart_items').insert({
          user_id: user.id,
          product_id: product.id,
          quantity,
        });

        if (error) throw error;
      }

      setCartUpdateTrigger((prev) => prev + 1);
    } catch (error) {
      console.error('Error adding to cart:', error);
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-100 flex items-center justify-center">
        <div className="animate-spin rounded-full h-16 w-16 border-t-2 border-b-2 border-blue-600"></div>
      </div>
    );
  }

  if (!user) {
    return showRegister ? (
      <Register onToggleMode={() => setShowRegister(false)} />
    ) : (
      <Login onToggleMode={() => setShowRegister(true)} />
    );
  }

  return (
    <div className="min-h-screen bg-gray-100">
      <Navigation onViewCart={() => setView('cart')} cartUpdateTrigger={cartUpdateTrigger} />

      {view === 'products' && (
        <ProductList
          onViewProduct={handleViewProduct}
          onAddToCart={(product) => handleAddToCart(product, 1)}
        />
      )}

      {view === 'productDetail' && selectedProductId && (
        <ProductDetail
          productId={selectedProductId}
          onBack={() => setView('products')}
          onAddToCart={handleAddToCart}
        />
      )}

      {view === 'cart' && (
        <Cart onBack={() => setView('products')} cartUpdateTrigger={cartUpdateTrigger} />
      )}
    </div>
  );
}

function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}

export default App;
