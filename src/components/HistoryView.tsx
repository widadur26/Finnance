import { Download, Search, X } from 'lucide-react';
import { useMemo, useState } from 'react';
import type {
  Category,
  CurrencyCode,
  Transaction,
  TransactionType,
  Wallet,
} from '../types/finance';
import { exportTransactionsCSV, formatCurrency } from '../utils/format';
import { TransactionList } from './TransactionList';

interface HistoryViewProps {
  transactions: Transaction[];
  wallets: Wallet[];
  categoryMap: Record<string, Category>;
  walletMap: Record<string, Wallet>;
  currency: CurrencyCode;
  periodLabel: string;
  onSelectTransaction: (tx: Transaction) => void;
}

export function HistoryView({
  transactions,
  wallets,
  categoryMap,
  walletMap,
  currency,
  periodLabel,
  onSelectTransaction,
}: HistoryViewProps) {
  const [query, setQuery] = useState('');
  const [typeFilter, setTypeFilter] = useState<'all' | TransactionType>('all');
  const [walletFilter, setWalletFilter] = useState<string>('all');

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return transactions.filter((tx) => {
      if (typeFilter !== 'all' && tx.type !== typeFilter) return false;
      if (
        walletFilter !== 'all' &&
        tx.walletId !== walletFilter &&
        tx.toWalletId !== walletFilter
      ) {
        return false;
      }
      if (!q) return true;
      const catName = (categoryMap[tx.categoryId]?.name || '').toLowerCase();
      const walletName = (walletMap[tx.walletId]?.name || '').toLowerCase();
      const note = (tx.note || '').toLowerCase();
      return catName.includes(q) || walletName.includes(q) || note.includes(q);
    });
  }, [transactions, query, typeFilter, walletFilter, categoryMap, walletMap]);

  const totals = useMemo(() => {
    let income = 0;
    let expense = 0;
    for (const tx of filtered) {
      if (tx.type === 'income') income += tx.amount;
      if (tx.type === 'expense') expense += tx.amount;
    }
    return { income, expense, net: income - expense };
  }, [filtered]);

  return (
    <div className="space-y-5 animate-fade-in">
      {/* Search + Export header */}
      <div className="bg-white dark:bg-[#161a22] rounded-2xl p-4 sm:p-5 border border-[#E5E7EB] dark:border-[#262b36] space-y-3.5">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div>
            <h2 className="text-lg font-bold text-[#111827] dark:text-white tracking-tight">
              Riwayat Transaksi
            </h2>
            <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5 tabular-nums">
              {periodLabel} · {filtered.length} catatan
            </p>
          </div>
          <button
            type="button"
            onClick={() =>
              exportTransactionsCSV(
                filtered,
                (id) => categoryMap[id]?.name || 'Lainnya',
                (id) => walletMap[id]?.name || 'Akun'
              )
            }
            disabled={filtered.length === 0}
            className="inline-flex items-center justify-center gap-2 px-4 py-2 rounded-xl bg-[#F3F4F6] dark:bg-[#232834] hover:bg-[#E5E7EB] dark:hover:bg-[#2d3342] text-[#111827] dark:text-slate-100 text-xs font-semibold transition-colors disabled:opacity-40 whitespace-nowrap shrink-0 self-start sm:self-auto"
          >
            <Download className="w-3.5 h-3.5" />
            <span>Ekspor CSV</span>
          </button>
        </div>

        {/* Search & wallet dropdown */}
        <div className="flex flex-col sm:flex-row gap-2.5">
          <div className="relative flex-1">
            <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none" />
            <input
              type="text"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Cari catatan, kategori, atau akun..."
              className="w-full h-11 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] pl-10 pr-9 text-sm text-[#111827] dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
            />
            {query && (
              <button
                type="button"
                onClick={() => setQuery('')}
                aria-label="Hapus pencarian"
                className="w-8 h-8 rounded-full flex items-center justify-center text-slate-400 hover:text-slate-700 absolute right-1.5 top-1/2 -translate-y-1/2"
              >
                <X className="w-4 h-4" />
              </button>
            )}
          </div>

          <select
            aria-label="Filter akun"
            value={walletFilter}
            onChange={(e) => setWalletFilter(e.target.value)}
            className="h-11 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3.5 text-sm font-medium text-[#111827] dark:text-white focus:outline-none focus:ring-2 focus:ring-[#007AFF] sm:w-44"
          >
            <option value="all">Semua Akun</option>
            {wallets.map((w) => (
              <option key={w.id} value={w.id}>
                {w.name}
              </option>
            ))}
          </select>
        </div>

        {/* Type filter tabs */}
        <div className="flex items-center gap-1 p-1 rounded-xl bg-[#F3F4F6] dark:bg-[#0f1218] overflow-x-auto no-scrollbar">
          {(
            [
              { id: 'all', label: 'Semua' },
              { id: 'expense', label: 'Pengeluaran' },
              { id: 'income', label: 'Pemasukan' },
              { id: 'transfer', label: 'Transfer' },
            ] as const
          ).map((tab) => (
            <button
              key={tab.id}
              type="button"
              onClick={() => setTypeFilter(tab.id)}
              className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold transition-colors whitespace-nowrap shrink-0 flex-1 ${
                typeFilter === tab.id
                  ? 'bg-white dark:bg-[#232834] text-[#111827] dark:text-white border border-[#E5E7EB]/80 dark:border-[#2e3545]'
                  : 'text-slate-500 dark:text-slate-400 hover:text-[#111827] dark:hover:text-white'
              }`}
            >
              {tab.label}
            </button>
          ))}
        </div>

        {/* Inline summary strip */}
        <div className="grid grid-cols-3 gap-3 pt-2 border-t border-[#F1F5F9] dark:border-[#262b36] text-xs">
          <div>
            <div className="text-slate-500 dark:text-slate-400">Masuk</div>
            <div className="font-bold text-[#16A34A] dark:text-emerald-400 tabular-nums mt-0.5 truncate">
              +{formatCurrency(totals.income, currency, true)}
            </div>
          </div>
          <div>
            <div className="text-slate-500 dark:text-slate-400">Keluar</div>
            <div className="font-bold text-[#DC2626] dark:text-red-400 tabular-nums mt-0.5 truncate">
              -{formatCurrency(totals.expense, currency, true)}
            </div>
          </div>
          <div>
            <div className="text-slate-500 dark:text-slate-400">Selisih</div>
            <div className="font-bold text-[#111827] dark:text-white tabular-nums mt-0.5 truncate">
              {totals.net >= 0 ? '+' : ''}
              {formatCurrency(totals.net, currency, true)}
            </div>
          </div>
        </div>
      </div>

      {/* Grouped list */}
      <TransactionList
        transactions={filtered}
        categoryMap={categoryMap}
        walletMap={walletMap}
        currency={currency}
        onSelect={onSelectTransaction}
        emptyMessage="Tidak ada transaksi yang cocok dengan pencarian atau filter."
      />
    </div>
  );
}
