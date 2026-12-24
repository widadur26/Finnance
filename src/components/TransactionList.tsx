import { useMemo } from 'react';
import type { Category, CurrencyCode, Transaction, Wallet } from '../types/finance';
import { formatCurrency, formatDateHeader } from '../utils/format';
import { CategoryIcon } from './IconBadge';

interface TransactionListProps {
  transactions: Transaction[];
  categoryMap: Record<string, Category>;
  walletMap: Record<string, Wallet>;
  currency: CurrencyCode;
  onSelect: (tx: Transaction) => void;
  emptyMessage?: string;
  limit?: number;
}

export function TransactionList({
  transactions,
  categoryMap,
  walletMap,
  currency,
  onSelect,
  emptyMessage = 'Belum ada transaksi pada periode ini.',
  limit,
}: TransactionListProps) {
  const sliced = useMemo(
    () => (limit ? transactions.slice(0, limit) : transactions),
    [transactions, limit]
  );

  const groups = useMemo(() => {
    const map = new Map<string, Transaction[]>();
    for (const tx of sliced) {
      const list = map.get(tx.date) || [];
      list.push(tx);
      map.set(tx.date, list);
    }
    return Array.from(map.entries()).sort((a, b) => b[0].localeCompare(a[0]));
  }, [sliced]);

  if (sliced.length === 0) {
    return (
      <div className="py-10 text-center text-sm text-slate-500 dark:text-slate-400">
        {emptyMessage}
      </div>
    );
  }

  return (
    <div className="space-y-4">
      {groups.map(([date, items]) => {
        const dayNet = items.reduce((sum, tx) => {
          if (tx.type === 'income') return sum + tx.amount;
          if (tx.type === 'expense') return sum - tx.amount;
          return sum;
        }, 0);

        return (
          <div key={date}>
            <div className="flex items-center justify-between px-1 mb-1.5 text-xs text-slate-500 dark:text-slate-400">
              <span className="font-semibold text-slate-700 dark:text-slate-300">
                {formatDateHeader(date)}
              </span>
              {dayNet !== 0 && (
                <span className="tabular-nums font-medium">
                  {dayNet > 0 ? '+' : ''}
                  {formatCurrency(dayNet, currency)}
                </span>
              )}
            </div>

            <div className="bg-white dark:bg-[#161a22] rounded-2xl border border-[#E5E7EB] dark:border-[#262b36] overflow-hidden divide-y divide-[#F1F5F9] dark:divide-[#262b36]">
              {items.map((tx) => {
                const cat = categoryMap[tx.categoryId];
                const wallet = walletMap[tx.walletId];
                const toWallet = tx.toWalletId ? walletMap[tx.toWalletId] : undefined;
                const isTransfer = tx.type === 'transfer';
                const iconColor = isTransfer
                  ? '#007AFF'
                  : tx.type === 'income'
                  ? '#16A34A'
                  : cat?.color || '#DC2626';
                const title = tx.note
                  ? tx.note
                  : isTransfer
                  ? `Transfer ke ${toWallet?.name || 'Akun'}`
                  : cat?.name || 'Transaksi';

                return (
                  <button
                    key={tx.id}
                    type="button"
                    onClick={() => onSelect(tx)}
                    className="w-full flex items-center gap-3 px-4 py-3 text-left hover:bg-[#F8F9FB] dark:hover:bg-[#1d222d] active:bg-[#F1F5F9] dark:active:bg-[#232834] transition-colors min-h-[58px]"
                  >
                    <span
                      className="w-10 h-10 rounded-full flex items-center justify-center shrink-0"
                      style={{
                        backgroundColor: `${iconColor}14`,
                        color: iconColor,
                      }}
                    >
                      <CategoryIcon
                        name={isTransfer ? 'transfer' : cat?.icon || 'coins'}
                        className="w-[18px] h-[18px]"
                      />
                    </span>

                    <div className="min-w-0 flex-1">
                      <div className="text-sm font-semibold text-[#111827] dark:text-white truncate">
                        {title}
                      </div>
                      <div className="text-xs text-slate-500 dark:text-slate-400 truncate mt-0.5 tabular-nums">
                        {isTransfer ? (
                          <>
                            <span>{wallet?.name || 'Akun'}</span>
                            <span className="mx-1.5" aria-hidden="true">
                              →
                            </span>
                            <span>{toWallet?.name || 'Tujuan'}</span>
                          </>
                        ) : (
                          <>
                            <span>{cat?.name || 'Lainnya'}</span>
                            <span className="mx-1.5" aria-hidden="true">
                              ·
                            </span>
                            <span>{wallet?.name || 'Akun'}</span>
                          </>
                        )}
                        {tx.time && (
                          <>
                            <span className="mx-1.5" aria-hidden="true">
                              ·
                            </span>
                            <span>{tx.time}</span>
                          </>
                        )}
                      </div>
                    </div>

                    <div
                      className={`text-sm font-semibold tabular-nums whitespace-nowrap shrink-0 ${
                        tx.type === 'expense'
                          ? 'text-[#DC2626] dark:text-red-400'
                          : tx.type === 'income'
                          ? 'text-[#16A34A] dark:text-emerald-400'
                          : 'text-[#007AFF]'
                      }`}
                    >
                      {tx.type === 'expense' ? '-' : tx.type === 'income' ? '+' : ''}
                      {formatCurrency(tx.amount, currency)}
                    </div>
                  </button>
                );
              })}
            </div>
          </div>
        );
      })}
    </div>
  );
}
