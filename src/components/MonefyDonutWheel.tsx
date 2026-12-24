import { ArrowLeftRight, Minus, Plus } from 'lucide-react';
import { useMemo, useState } from 'react';
import type { Category, CurrencyCode, TransactionType } from '../types/finance';
import { formatCurrency } from '../utils/format';
import { CategoryIcon } from './IconBadge';

interface MonefyDonutWheelProps {
  categories: Category[];
  totalsByCategory: Record<string, number>;
  totalExpense: number;
  totalIncome: number;
  currency: CurrencyCode;
  mode: 'expense' | 'income';
  onModeChange: (mode: 'expense' | 'income') => void;
  onQuickAdd: (type: TransactionType, categoryId?: string) => void;
}

export function MonefyDonutWheel({
  categories,
  totalsByCategory,
  totalExpense,
  totalIncome,
  currency,
  mode,
  onModeChange,
  onQuickAdd,
}: MonefyDonutWheelProps) {
  const [hoveredId, setHoveredId] = useState<string | null>(null);

  const visibleCategories = useMemo(() => {
    const filtered = categories.filter((c) => c.type === mode);
    const sorted = [...filtered].sort(
      (a, b) => (totalsByCategory[b.id] || 0) - (totalsByCategory[a.id] || 0)
    );
    return sorted.slice(0, mode === 'expense' ? 10 : 6);
  }, [categories, mode, totalsByCategory]);

  const activeTotal = mode === 'expense' ? totalExpense : totalIncome;
  const netBalance = totalIncome - totalExpense;

  const size = 220;
  const strokeWidth = 20;
  const radius = (size - strokeWidth) / 2;
  const circumference = 2 * Math.PI * radius;

  const segments = useMemo(() => {
    if (activeTotal <= 0) return [];
    const list: Array<{
      id: string;
      color: string;
      dashArray: string;
      dashOffset: number;
      pct: number;
    }> = [];
    let cumulative = 0;
    const positiveCount = visibleCategories.filter(
      (c) => (totalsByCategory[c.id] || 0) > 0
    ).length;
    const gap = positiveCount > 1 ? 2 : 0;

    for (const cat of visibleCategories) {
      const value = totalsByCategory[cat.id] || 0;
      if (value <= 0) continue;
      const pct = value / activeTotal;
      const rawLength = pct * circumference;
      const length = Math.max(2, rawLength - gap);
      list.push({
        id: cat.id,
        color: cat.color,
        dashArray: `${length} ${circumference - length}`,
        dashOffset: -cumulative,
        pct: Math.round(pct * 100),
      });
      cumulative += rawLength;
    }
    return list;
  }, [visibleCategories, totalsByCategory, activeTotal, circumference]);

  const hoveredCategory = hoveredId
    ? visibleCategories.find((c) => c.id === hoveredId) ?? null
    : null;
  const hoveredValue = hoveredCategory ? totalsByCategory[hoveredCategory.id] || 0 : 0;
  const hoveredPct =
    hoveredCategory && activeTotal > 0 ? Math.round((hoveredValue / activeTotal) * 100) : 0;

  return (
    <div className="bg-white dark:bg-[#161a22] rounded-2xl p-5 sm:p-6 border border-[#E5E7EB] dark:border-[#262b36]">
      {/* Mode switch */}
      <div className="flex items-center justify-between gap-3 mb-4">
        <div
          role="tablist"
          aria-label="Diagram berdasarkan jenis"
          className="inline-flex items-center p-1 rounded-xl bg-[#F3F4F6] dark:bg-[#0f1218]"
        >
          <button
            role="tab"
            aria-selected={mode === 'expense'}
            onClick={() => onModeChange('expense')}
            className={`px-3.5 py-1.5 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap shrink-0 ${
              mode === 'expense'
                ? 'bg-white dark:bg-[#232834] text-[#DC2626] dark:text-red-400 border border-[#E5E7EB]/80 dark:border-[#2e3545]'
                : 'text-slate-600 dark:text-slate-400 hover:text-[#111827] dark:hover:text-white'
            }`}
          >
            Pengeluaran
          </button>
          <button
            role="tab"
            aria-selected={mode === 'income'}
            onClick={() => onModeChange('income')}
            className={`px-3.5 py-1.5 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap shrink-0 ${
              mode === 'income'
                ? 'bg-white dark:bg-[#232834] text-[#16A34A] dark:text-emerald-400 border border-[#E5E7EB]/80 dark:border-[#2e3545]'
                : 'text-slate-600 dark:text-slate-400 hover:text-[#111827] dark:hover:text-white'
            }`}
          >
            Pemasukan
          </button>
        </div>

        <span className="text-xs text-slate-500 dark:text-slate-400 whitespace-nowrap">
          Ketuk kategori untuk catat
        </span>
      </div>

      {/* Circular Donut + Surrounding Category Bubbles */}
      <div className="relative mx-auto w-full max-w-[390px] aspect-square my-2 select-none">
        <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
          <svg
            viewBox={`0 0 ${size} ${size}`}
            className="w-[56%] h-[56%] -rotate-90"
            aria-hidden="true"
          >
            <circle
              cx={size / 2}
              cy={size / 2}
              r={radius}
              fill="none"
              className="stroke-[#F1F5F9] dark:stroke-[#232834]"
              strokeWidth={strokeWidth}
            />
            {segments.map((seg) => {
              const isDimmed = hoveredId !== null && hoveredId !== seg.id;
              return (
                <circle
                  key={seg.id}
                  cx={size / 2}
                  cy={size / 2}
                  r={radius}
                  fill="none"
                  stroke={seg.color}
                  strokeWidth={hoveredId === seg.id ? strokeWidth + 3 : strokeWidth}
                  strokeDasharray={seg.dashArray}
                  strokeDashoffset={seg.dashOffset}
                  strokeLinecap="butt"
                  className="transition-all duration-200 ease-out"
                  style={{ opacity: isDimmed ? 0.22 : 1 }}
                />
              );
            })}
          </svg>
        </div>

        {/* Center Readout */}
        <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none px-16 text-center">
          <span className="text-xs font-medium text-slate-500 dark:text-slate-400 truncate max-w-full">
            {hoveredCategory
              ? hoveredCategory.name
              : mode === 'expense'
              ? 'Total Pengeluaran'
              : 'Total Pemasukan'}
          </span>
          <span
            className={`mt-0.5 text-lg sm:text-xl font-bold tracking-tight tabular-nums leading-tight ${
              hoveredCategory
                ? 'text-[#111827] dark:text-white'
                : mode === 'expense'
                ? 'text-[#DC2626] dark:text-red-400'
                : 'text-[#16A34A] dark:text-emerald-400'
            }`}
          >
            {formatCurrency(
              hoveredCategory ? hoveredValue : activeTotal,
              currency,
              currency === 'IDR' && (hoveredCategory ? hoveredValue : activeTotal) >= 10_000_000
            )}
          </span>
          <span className="mt-1 text-[11px] font-medium text-slate-500 dark:text-slate-400 tabular-nums">
            {hoveredCategory
              ? `${hoveredPct}% dari total`
              : `Selisih ${netBalance >= 0 ? '+' : ''}${formatCurrency(netBalance, currency, true)}`}
          </span>
        </div>

        {/* Surrounding Category Bubbles */}
        {visibleCategories.map((cat, idx) => {
          const total = visibleCategories.length;
          const angleDeg = -90 + (idx * 360) / total;
          const angleRad = (angleDeg * Math.PI) / 180;
          const ringRadiusPct = 42.5;
          const x = 50 + ringRadiusPct * Math.cos(angleRad);
          const y = 50 + ringRadiusPct * Math.sin(angleRad);
          const spent = totalsByCategory[cat.id] || 0;
          const pct = activeTotal > 0 ? Math.round((spent / activeTotal) * 100) : 0;
          const isHovered = hoveredId === cat.id;

          return (
            <button
              key={cat.id}
              type="button"
              onClick={() => onQuickAdd(mode, cat.id)}
              onMouseEnter={() => setHoveredId(cat.id)}
              onMouseLeave={() => setHoveredId(null)}
              onFocus={() => setHoveredId(cat.id)}
              onBlur={() => setHoveredId(null)}
              style={{
                left: `${x}%`,
                top: `${y}%`,
                transform: `translate(-50%, -50%) scale(${isHovered ? 1.07 : 1})`,
              }}
              aria-label={`Catat ${cat.name}, saat ini ${formatCurrency(spent, currency)}`}
              className="absolute flex flex-col items-center justify-center transition-transform duration-150 ease-out focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#007AFF] rounded-xl p-1 min-w-[44px] min-h-[44px]"
            >
              <span
                className="w-10 h-10 rounded-full flex items-center justify-center transition-colors border"
                style={{
                  backgroundColor: spent > 0 ? `${cat.color}12` : '#F8F9FB',
                  borderColor: isHovered ? cat.color : spent > 0 ? `${cat.color}30` : '#E5E7EB',
                  color: spent > 0 ? cat.color : '#64748B',
                }}
              >
                <CategoryIcon name={cat.icon} className="w-[18px] h-[18px]" />
              </span>
              <span className="mt-0.5 text-[10px] font-medium leading-none text-[#111827] dark:text-slate-300 max-w-[60px] truncate">
                {cat.name}
              </span>
              {spent > 0 && (
                <span
                  className="mt-0.5 text-[10px] font-semibold leading-none tabular-nums"
                  style={{ color: cat.color }}
                >
                  {pct}%
                </span>
              )}
            </button>
          );
        })}
      </div>

      {/* Primary Action Bar: Red Expense | Blue Transfer | Green Income */}
      <div className="mt-4 pt-4 border-t border-[#E5E7EB] dark:border-[#262b36] grid grid-cols-[1fr_auto_1fr] items-center gap-2.5">
        <button
          type="button"
          onClick={() => onQuickAdd('expense')}
          className="h-11 rounded-xl bg-white dark:bg-[#1c212c] border border-[#FECACA] dark:border-red-900/50 hover:bg-[#FEF2F2] dark:hover:bg-red-950/30 text-[#DC2626] dark:text-red-400 font-semibold text-sm flex items-center justify-center gap-2 active:scale-[0.98] transition-colors whitespace-nowrap"
        >
          <Minus className="w-4 h-4" strokeWidth={2.5} />
          <span>Pengeluaran</span>
        </button>

        <button
          type="button"
          onClick={() => onQuickAdd('transfer')}
          aria-label="Transfer antar akun"
          title="Transfer antar akun"
          className="w-11 h-11 rounded-xl bg-[#007AFF] hover:bg-[#0066D6] text-white flex items-center justify-center active:scale-[0.96] transition-colors shrink-0"
        >
          <ArrowLeftRight className="w-4 h-4" strokeWidth={2.2} />
        </button>

        <button
          type="button"
          onClick={() => onQuickAdd('income')}
          className="h-11 rounded-xl bg-white dark:bg-[#1c212c] border border-[#BBF7D0] dark:border-emerald-900/50 hover:bg-[#F0FDF4] dark:hover:bg-emerald-950/30 text-[#16A34A] dark:text-emerald-400 font-semibold text-sm flex items-center justify-center gap-2 active:scale-[0.98] transition-colors whitespace-nowrap"
        >
          <Plus className="w-4 h-4" strokeWidth={2.5} />
          <span>Pemasukan</span>
        </button>
      </div>
    </div>
  );
}
