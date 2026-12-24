import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  DEFAULT_CATEGORIES,
  DEFAULT_SETTINGS,
  DEFAULT_WALLETS,
  createStarterTransactions,
} from '../data/defaults';
import type {
  Category,
  FinanceSettings,
  Transaction,
  Wallet,
} from '../types/finance';

const STORAGE_KEY = 'monefy_widdcally_v2';

interface PersistedData {
  transactions: Transaction[];
  wallets: Wallet[];
  categories: Category[];
  settings: FinanceSettings;
}

function loadInitialData(): PersistedData {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<PersistedData>;
      if (
        Array.isArray(parsed.transactions) &&
        Array.isArray(parsed.wallets) &&
        Array.isArray(parsed.categories) &&
        parsed.settings
      ) {
        return {
          transactions: parsed.transactions.map((tx) => ({
            ...tx,
            time: tx.time || '09:00',
          })),
          wallets: parsed.wallets.length > 0 ? parsed.wallets : DEFAULT_WALLETS,
          categories:
            parsed.categories.length > 0 ? parsed.categories : DEFAULT_CATEGORIES,
          settings: {
            ...DEFAULT_SETTINGS,
            ...parsed.settings,
            categoryBudgets: {
              ...DEFAULT_SETTINGS.categoryBudgets,
              ...(parsed.settings.categoryBudgets || {}),
            },
          },
        };
      }
    }
  } catch {
    // Fallback to defaults if storage is corrupt or unavailable
  }

  return {
    transactions: createStarterTransactions(),
    wallets: DEFAULT_WALLETS,
    categories: DEFAULT_CATEGORIES,
    settings: DEFAULT_SETTINGS,
  };
}

export function useFinanceStore() {
  const [data, setData] = useState<PersistedData>(loadInitialData);

  // Persist to localStorage
  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
    } catch {
      // Ignore quota errors
    }
  }, [data]);

  // Sync Tailwind v4 `.dark` class on <html>
  useEffect(() => {
    const root = document.documentElement;
    if (data.settings.darkMode) {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
    const metaTheme = document.querySelector('meta[name="theme-color"]');
    if (metaTheme) {
      metaTheme.setAttribute(
        'content',
        data.settings.darkMode ? '#0b0d11' : '#f5f6f8'
      );
    }
  }, [data.settings.darkMode]);

  const addTransaction = useCallback(
    (tx: Omit<Transaction, 'id' | 'createdAt'>) => {
      const next: Transaction = {
        ...tx,
        id: `tx-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
        createdAt: Date.now(),
      };
      setData((prev) => ({
        ...prev,
        transactions: [next, ...prev.transactions].sort(
          (a, b) => b.date.localeCompare(a.date) || b.createdAt - a.createdAt
        ),
      }));
    },
    []
  );

  const updateTransaction = useCallback(
    (id: string, patch: Partial<Omit<Transaction, 'id' | 'createdAt'>>) => {
      setData((prev) => ({
        ...prev,
        transactions: prev.transactions
          .map((tx) => (tx.id === id ? { ...tx, ...patch } : tx))
          .sort(
            (a, b) => b.date.localeCompare(a.date) || b.createdAt - a.createdAt
          ),
      }));
    },
    []
  );

  const deleteTransaction = useCallback((id: string) => {
    setData((prev) => ({
      ...prev,
      transactions: prev.transactions.filter((tx) => tx.id !== id),
    }));
  }, []);

  const addWallet = useCallback((wallet: Omit<Wallet, 'id'>) => {
    const id = `w-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`;
    setData((prev) => ({
      ...prev,
      wallets: [...prev.wallets, { ...wallet, id }],
    }));
  }, []);

  const deleteWallet = useCallback((id: string) => {
    setData((prev) => {
      if (prev.wallets.length <= 1) return prev;
      return {
        ...prev,
        wallets: prev.wallets.filter((w) => w.id !== id),
        transactions: prev.transactions.filter(
          (tx) => tx.walletId !== id && tx.toWalletId !== id
        ),
      };
    });
  }, []);

  const addCategory = useCallback((cat: Omit<Category, 'id'>) => {
    const id = `cat-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`;
    setData((prev) => ({
      ...prev,
      categories: [...prev.categories, { ...cat, id }],
    }));
  }, []);

  const updateCategory = useCallback(
    (id: string, patch: Partial<Omit<Category, 'id'>>) => {
      setData((prev) => ({
        ...prev,
        categories: prev.categories.map((c) =>
          c.id === id ? { ...c, ...patch } : c
        ),
      }));
    },
    []
  );

  const deleteCategory = useCallback((id: string) => {
    setData((prev) => {
      const target = prev.categories.find((c) => c.id === id);
      if (!target) return prev;
      const sameTypeRemaining = prev.categories.filter(
        (c) => c.type === target.type && c.id !== id
      );
      if (sameTypeRemaining.length === 0) return prev;
      const fallbackId = sameTypeRemaining[0].id;
      return {
        ...prev,
        categories: prev.categories.filter((c) => c.id !== id),
        transactions: prev.transactions.map((tx) =>
          tx.categoryId === id ? { ...tx, categoryId: fallbackId } : tx
        ),
      };
    });
  }, []);

  const updateSettings = useCallback((patch: Partial<FinanceSettings>) => {
    setData((prev) => ({
      ...prev,
      settings: { ...prev.settings, ...patch },
    }));
  }, []);

  const updateCategoryBudget = useCallback((categoryId: string, limit: number) => {
    setData((prev) => ({
      ...prev,
      settings: {
        ...prev.settings,
        categoryBudgets: {
          ...prev.settings.categoryBudgets,
          [categoryId]: Math.max(0, limit),
        },
      },
    }));
  }, []);

  const toggleDarkMode = useCallback(() => {
    setData((prev) => ({
      ...prev,
      settings: { ...prev.settings, darkMode: !prev.settings.darkMode },
    }));
  }, []);

  const resetStarterData = useCallback(() => {
    setData({
      transactions: createStarterTransactions(),
      wallets: DEFAULT_WALLETS,
      categories: DEFAULT_CATEGORIES,
      settings: {
        ...DEFAULT_SETTINGS,
        darkMode: data.settings.darkMode,
      },
    });
  }, [data.settings.darkMode]);

  const clearAllTransactions = useCallback(() => {
    setData((prev) => ({
      ...prev,
      transactions: [],
    }));
  }, []);

  // Derived wallet balances across all time
  const walletBalances = useMemo(() => {
    const map: Record<string, number> = {};
    for (const w of data.wallets) {
      map[w.id] = w.initialBalance;
    }
    for (const tx of data.transactions) {
      if (tx.type === 'income') {
        map[tx.walletId] = (map[tx.walletId] ?? 0) + tx.amount;
      } else if (tx.type === 'expense') {
        map[tx.walletId] = (map[tx.walletId] ?? 0) - tx.amount;
      } else if (tx.type === 'transfer') {
        map[tx.walletId] = (map[tx.walletId] ?? 0) - tx.amount;
        if (tx.toWalletId) {
          map[tx.toWalletId] = (map[tx.toWalletId] ?? 0) + tx.amount;
        }
      }
    }
    return map;
  }, [data.wallets, data.transactions]);

  const totalNetWorth = useMemo(() => {
    return Object.values(walletBalances).reduce((sum, v) => sum + v, 0);
  }, [walletBalances]);

  const categoryMap = useMemo(() => {
    const map: Record<string, Category> = {};
    for (const c of data.categories) map[c.id] = c;
    return map;
  }, [data.categories]);

  const walletMap = useMemo(() => {
    const map: Record<string, Wallet> = {};
    for (const w of data.wallets) map[w.id] = w;
    return map;
  }, [data.wallets]);

  return {
    transactions: data.transactions,
    wallets: data.wallets,
    categories: data.categories,
    settings: data.settings,
    walletBalances,
    totalNetWorth,
    categoryMap,
    walletMap,
    addTransaction,
    updateTransaction,
    deleteTransaction,
    addWallet,
    deleteWallet,
    addCategory,
    updateCategory,
    deleteCategory,
    updateSettings,
    updateCategoryBudget,
    toggleDarkMode,
    resetStarterData,
    clearAllTransactions,
  };
}
