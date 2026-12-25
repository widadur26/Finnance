export type TransactionType = 'expense' | 'income' | 'transfer';

export type PeriodMode = 'day' | 'week' | 'month' | 'year' | 'all';

export type CurrencyCode = 'IDR' | 'USD' | 'EUR' | 'SGD';

export type AppTab = 'overview' | 'history' | 'stats' | 'wallets' | 'flutter';

export type IconKey =
  | 'utensils'
  | 'car'
  | 'shopping-bag'
  | 'home'
  | 'zap'
  | 'heart-pulse'
  | 'gamepad-2'
  | 'coffee'
  | 'graduation-cap'
  | 'plane'
  | 'smartphone'
  | 'repeat'
  | 'briefcase'
  | 'trending-up'
  | 'gift'
  | 'wallet'
  | 'landmark'
  | 'credit-card'
  | 'banknote'
  | 'coins'
  | 'wifi'
  | 'store'
  | 'package'
  | 'more-horizontal';

export interface Category {
  id: string;
  name: string;
  type: 'expense' | 'income';
  icon: IconKey;
  color: string;
}

export interface Wallet {
  id: string;
  name: string;
  subtitle: string;
  initialBalance: number;
  icon: IconKey;
  color: string;
}

export interface Transaction {
  id: string;
  type: TransactionType;
  amount: number;
  categoryId: string;
  walletId: string;
  toWalletId?: string;
  note: string;
  date: string; // YYYY-MM-DD
  time: string; // HH:MM
  createdAt: number;
}

export interface FinanceSettings {
  currency: CurrencyCode;
  monthlyBudgetTotal: number;
  categoryBudgets: Record<string, number>;
  darkMode: boolean;
}
