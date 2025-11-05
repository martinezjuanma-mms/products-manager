import React, { useEffect } from "react";
import { Routes, Route, Navigate } from "react-router-dom";
import { useAuthStore } from "@/store/auth";
import { ProtectedRoute } from "@/components/ProtectedRoute";
import { Layout } from "@/components/Layout";
import { LoginPage } from "@/pages/LoginPage";
// import { RegisterPage } from '@/pages/RegisterPage';
// import { ProductsPage } from '@/pages/ProductsPage';
// import { CategoriesPage } from '@/pages/CategoriesPage';

function App() {
  const initializeAuth = useAuthStore((state) => state.initializeAuth);

  useEffect(() => {
    initializeAuth();
  }, [initializeAuth]);

  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />
      {/* <Route path="/register" element={<RegisterPage />} /> */}
      <Route
        path="/products"
        element={
          <ProtectedRoute>
            <Layout>
              {/* <ProductsPage /> */}
              <div>Products Page - Coming Soon</div>
            </Layout>
          </ProtectedRoute>
        }
      />
      <Route
        path="/categories"
        element={
          <ProtectedRoute>
            <Layout>
              {/* <CategoriesPage /> */}
              <div>Categories Page - Coming Soon</div>
            </Layout>
          </ProtectedRoute>
        }
      />
      <Route path="/" element={<Navigate to="/products" replace />} />
    </Routes>
  );
}

export default App;
