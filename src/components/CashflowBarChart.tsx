import { useMemo } from 'react';
import type { CurrencyCode, PeriodMode, Transaction } from '../types/finance';
import { formatCurrency, parseISODate } from '../utils/format';

interface CashflowBarChartProps {
  transactions: Transaction[];
  periodMode: PeriodMode;
  totalIncome: number;
  totalExpense: number;
  currency: CurrencyCode;
}

interface BarBucket {
  key: string;
  label: string;
  income: number;
  expense: number;
}

const SHORT_MONTHS = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

export function CashflowBarChart({
  transactions,
  periodMode,
  totalIncome,
  totalExpense,
  currency,
}: CashflowBarChartProps) {
  const buckets = useMemo<BarBucket[]>(() => {
    if (transactions.length === 0) return [];

    if (periodMode === 'year' || periodMode === 'all') {
      const map = new Map<string, BarBucket>();
      for (const tx of transactions) {
        if (tx.type === 'transfer') continue;
        const d = parseISODate(tx.date);
        const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
        const label =
          periodMode === 'year'
            ? SHORT_MONTHS[d.getMonth()]
            : `${SHORT_MONTHS[d.getMonth()]} ${String(d.getFullYear()).slice(-2)}`;
        const curr = map.get(key) || { key, label, income: 0, expense: 0 };
        if (tx.type === 'income') curr.income += tx.amount;
        else curr.expense += tx.amount;
        map.set(key, curr);
      }
      return Array.from(map.values())
        .sort((a, b) => a.key.localeCompare(b.key))
        .slice(-6);
    }

    // For month / week / day: group into up to 6 chronological date points
    const map = new Map<string, BarBucket>();
    for (const tx of transactions) {
      if (tx.type === 'transfer') continue;
      const d = parseISODate(tx.date);
      const key = tx.date;
      const label = `${d.getDate()} ${SHORT_MONTHS[d.getMonth()]}`;
      const curr = map.get(key) || { key, label, income: 0, expense: 0 };
      if (tx.type === 'income') curr.income += tx.amount;
      else curr.expense += tx.amount;
      map.set(key, curr);
    }
    return Array.from(map.values())
      .sort((a, b) => a.key.localeCompare(b.key))
      .slice(-6);
  }, [transactions, periodMode]);

  const maxValue = useMemo(() => {
    let m = 0;
    for (const b of buckets) {
      if (b.income > m) m = b.income;
      if (b.expense > m) m = b.expense;
    }
    return m || 1;
  }, [buckets]);

  const net = totalIncome - totalExpense;
  const conditionText =
    totalIncome === 0 && totalExpense === 0
      ? 'Belum ada aktivitas pada periode ini.'
      : net > 0
      ? `Surplus ${formatCurrency(net, currency)} (${totalIncome > 0 ? Math.round((net / totalIncome) * 100) : 0}% tersimpan)`
      : net < 0
      ? `Defisit ${formatCurrency(Math.abs(net), currency)} — pengeluaran melebihi pemasukan`
      : 'Seimbang — pemasukan sama dengan pengeluaran';

  const conditionColor =
    net > 0
      ? 'text-[#007AFF] dark:text-[#66AFFF]' 
      : net < 0
      ? 'text-[#64748B] dark:text-slate-300'
      : 'text-slate-600 dark:text-slate-300';

  return (
    <section className="bg-white dark:bg-[#161a22] rounded-2xl p-5 border border-[#E5E7EB] dark:border-[#262b36]">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h2 className="text-sm font-semibold text-[#111827] dark:text-white">
            Grafik Pemasukan &amp; Pengeluaran
          </h2>
          <p className={`text-xs font-medium mt-1 tabular-nums ${conditionColor}`}>
            {conditionText}
          </p>
        </div>

        <div className="flex items-center gap-4 text-[11px] font-medium text-slate-600 dark:text-slate-400 shrink-0">
          <span className="inline-flex items-center gap-1.5">
            <span className="w-2.5 h-2.5 rounded-sm bg-[#007AFF]" aria-hidden="true" />
            Pemasukan
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="w-2.5 h-2.5 rounded-sm bg-[#93C5FD]" aria-hidden="true" />
            Pengeluaran
          </span>
        </div>
      </div>

      {buckets.length === 0 ? (
        <div className="mt-5 h-32 rounded-xl border border-dashed border-[#E5E7EB] dark:border-[#262b36] flex items-center justify-center text-xs text-slate-500 dark:text-slate-400">
          Catat transaksi untuk melihat grafik perbandingan.
        </div>
      ) : (
        <div className="mt-5 pt-2">
          <div className="grid grid-cols-6 gap-2 sm:gap-3 items-end h-36 border-b border-[#E5E7EB] dark:border-[#262b36] pb-1">
            {buckets.map((b) => {
              const incH = b.income > 0 ? Math.max(4, Math.round((b.income / maxValue) * 100)) : 0;
              const expH = b.expense > 0 ? Math.max(4, Math.round((b.expense / maxValue) * 100)) : 0;
              return (
                <div
                  key={b.key}
                  className="flex flex-col items-center justify-end h-full min-w-0"
                  title={`${b.label} — Masuk: ${formatCurrency(b.income, currency)} · Keluar: ${formatCurrency(b.expense, currency)}`}
                >
                  <div className="flex items-end justify-center gap-1 w-full h-full">
                    <div
                      className="w-2.5 sm:w-3.5 rounded-t bg-[#007AFF] transition-all duration-300"
                      style={{ height: `${incH}%` }}
                    />
                    <div
                      className="w-2.5 sm:w-3.5 rounded-t bg-[#93C5FD] transition-all duration-300"
                      style={{ height: `${expH}%` }}
                    />
                  </div>
                </div>
              );
            })}
          </div>
          <div className="grid grid-cols-6 gap-2 sm:gap-3 pt-2">
            {buckets.map((b) => (
              <div
                key={`lbl-${b.key}`}
                className="text-center text-[10px] sm:text-[11px] font-medium text-slate-500 dark:text-slate-400 truncate tabular-nums"
              >
                {b.label}
              </div>
            ))}
          </div>
        </div>
      )}
    </section>
  );
}
