import { create } from "zustand";
import { User } from "@/types/auth";
import { authService } from "@/services/auth";

interface AuthState {
  user: User | null;
  token: string | null;
  isAuthenticated: boolean;
  login: (token: string, user: User) => void;
  logout: () => void;
  initializeAuth: () => void;
}

export const useAuthStore = create<AuthState>((set) => ({
  user: null,
  token: null,
  isAuthenticated: false,

  login: (token: string, user: User) => {
    localStorage.setItem("token", token);
    localStorage.setItem("user", JSON.stringify(user));
    set({ token, user, isAuthenticated: true });
  },

  logout: () => {
    authService.logout();
    set({ token: null, user: null, isAuthenticated: false });
  },

  initializeAuth: () => {
    const token = authService.getToken();
    const user = authService.getCurrentUser();

    if (token && user) {
      set({ token, user, isAuthenticated: true });
    }
  },
}));
