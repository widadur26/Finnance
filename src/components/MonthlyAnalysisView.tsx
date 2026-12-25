import { ChevronLeft, ChevronRight } from 'lucide-react';
import type { Category, CurrencyCode, Transaction } from '../types/finance';
import { formatCurrency } from '../utils/format';
import { CategoryIcon } from './IconBadge';

interface MonthlyAnalysisViewProps {
  transactions: Transaction[];
  categories: Category[];
  currency: CurrencyCode;
  periodLabel: string;
  onPrevious: () => void;
  onNext: () => void;
}

const PIE_COLORS = ['#007AFF', '#60A5FA', '#93C5FD', '#2563EB', '#38A7F0', '#1D4ED8'];

export function MonthlyAnalysisView({
  transactions,
  categories,
  currency,
  periodLabel,
  onPrevious,
  onNext,
}: MonthlyAnalysisViewProps) {
  const totals = new Map<string, number>();
  let total = 0;

  for (const tx of transactions) {
    if (tx.type !== 'expense') continue;
    totals.set(tx.categoryId, (totals.get(tx.categoryId) || 0) + tx.amount);
    total += tx.amount;
  }

  const rows = categories
    .filter((category) => category.type === 'expense')
    .map((category) => ({
      category,
      amount: totals.get(category.id) || 0,
      percent: total > 0 ? ((totals.get(category.id) || 0) / total) * 100 : 0,
    }))
    .filter((row) => row.amount > 0)
    .sort((a, b) => b.amount - a.amount)
    .slice(0, 5);

  const size = 220;
  const radius = 82;
  const circumference = 2 * Math.PI * radius;
  let offset = 0;

  return (
    <div className="mx-auto w-full max-w-[620px] space-y-4 pb-4 animate-fade-in">
      <header className="flex items-center gap-3 px-1 py-1">
        <button
          type="button"
          onClick={onPrevious}
          aria-label="Bulan sebelumnya"
          className="h-10 w-10 shrink-0 rounded-xl border border-[#E5EAF1] bg-white flex items-center justify-center text-slate-700"
        >
          <ChevronLeft className="h-5 w-5" />
        </button>
        <h1 className="text-base font-bold text-[#111827]">Analisis Bulanan</h1>
        <button
          type="button"
          onClick={onNext}
          aria-label="Bulan berikutnya"
          className="ml-auto h-10 w-10 shrink-0 rounded-xl border border-[#E5EAF1] bg-white flex items-center justify-center text-slate-700"
        >
          <ChevronRight className="h-5 w-5" />
        </button>
      </header>

      <section className="rounded-xl border border-[#E5EAF1] bg-white px-4 py-3 flex items-center justify-between">
        <span className="text-sm font-semibold text-[#111827]">{periodLabel}</span>
        <span className="text-xs text-slate-500">Bulanan</span>
      </section>

      <section className="rounded-2xl border border-[#E5EAF1] bg-white p-4">
        <p className="text-sm font-semibold text-[#111827]">Pengeluaran per kategori</p>
        <div className="mt-3 flex justify-center">
          <div className="relative h-[220px] w-[220px]">
            <svg viewBox={`0 0 ${size} ${size}`} className="h-full w-full -rotate-90" aria-label="Donut pengeluaran">
              <circle cx="110" cy="110" r={radius} fill="none" stroke="#EFF4FA" strokeWidth="42" />
              {rows.map((row, index) => {
                const length = (row.percent / 100) * circumference;
                const dashOffset = -offset;
                offset += length;
                return (
                  <circle
                    key={row.category.id}
                    cx="110"
                    cy="110"
                    r={radius}
                    fill="none"
                    stroke={PIE_COLORS[index % PIE_COLORS.length]}
                    strokeWidth="42"
                    strokeDasharray={`${length} ${circumference - length}`}
                    strokeDashoffset={dashOffset}
                  />
                );
              })}
            </svg>
            <div className="absolute inset-0 flex flex-col items-center justify-center text-center">
              <span className="text-xs text-slate-500">Total</span>
              <span className="mt-1 text-[18px] font-bold text-[#111827] tabular-nums">
                {formatCurrency(total, currency)}
              </span>
            </div>
          </div>
        </div>

        <div className="mt-2 space-y-2">
          {rows.map((row, index) => (
            <div key={row.category.id} className="flex items-center gap-3 rounded-xl border border-[#EDF1F6] px-3 py-3">
              <span
                className="h-9 w-9 shrink-0 rounded-full flex items-center justify-center"
                style={{ backgroundColor: `${PIE_COLORS[index % PIE_COLORS.length]}18`, color: PIE_COLORS[index % PIE_COLORS.length] }}
              >
                <CategoryIcon name={row.category.icon} className="h-4 w-4" />
              </span>
              <div className="min-w-0 flex-1">
                <div className="flex items-center justify-between gap-3">
                  <span className="text-sm font-semibold text-[#111827]">{row.category.name}</span>
                  <span className="text-sm font-bold text-[#111827] tabular-nums">{formatCurrency(row.amount, currency)}</span>
                </div>
                <div className="mt-2 h-1.5 rounded-full bg-[#EDF3FA] overflow-hidden">
                  <div
                    className="h-full rounded-full"
                    style={{ width: `${row.percent}%`, backgroundColor: PIE_COLORS[index % PIE_COLORS.length] }}
                  />
                </div>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
