import api from "./api";
import {
  Product,
  Category,
  CreateProductRequest,
  UpdateProductRequest,
  CreateCategoryRequest,
  UpdateCategoryRequest,
  ProductQueryParams,
  PaginatedResponse,
} from "@/types/product";

export const productService = {
  // Products
  async getProducts(
    params?: ProductQueryParams
  ): Promise<PaginatedResponse<Product>> {
    const response = await api.get<PaginatedResponse<Product>>("/products", {
      params,
    });
    return response.data;
  },

  async getProduct(id: string): Promise<Product> {
    const response = await api.get<Product>(`/products/${id}`);
    return response.data;
  },

  async createProduct(data: CreateProductRequest): Promise<Product> {
    const response = await api.post<Product>("/products", data);
    return response.data;
  },

  async updateProduct(
    id: string,
    data: UpdateProductRequest
  ): Promise<Product> {
    const response = await api.patch<Product>(`/products/${id}`, data);
    return response.data;
  },

  async deleteProduct(id: string): Promise<void> {
    await api.delete(`/products/${id}`);
  },

  async getProductsByCategory(categoryId: string): Promise<Product[]> {
    const response = await api.get<Product[]>(
      `/products/category/${categoryId}`
    );
    return response.data;
  },

  async updateStock(id: string, quantity: number): Promise<Product> {
    const response = await api.patch<Product>(`/products/${id}/stock`, {
      quantity,
    });
    return response.data;
  },

  // Categories
  async getCategories(): Promise<Category[]> {
    const response = await api.get<Category[]>("/categories");
    return response.data;
  },

  async getActiveCategories(): Promise<Category[]> {
    const response = await api.get<Category[]>("/categories/active");
    return response.data;
  },

  async getCategory(id: string): Promise<Category> {
    const response = await api.get<Category>(`/categories/${id}`);
    return response.data;
  },

  async createCategory(data: CreateCategoryRequest): Promise<Category> {
    const response = await api.post<Category>("/categories", data);
    return response.data;
  },

  async updateCategory(
    id: string,
    data: UpdateCategoryRequest
  ): Promise<Category> {
    const response = await api.patch<Category>(`/categories/${id}`, data);
    return response.data;
  },

  async deleteCategory(id: string): Promise<void> {
    await api.delete(`/categories/${id}`);
  },
};
