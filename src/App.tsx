/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import {
  ArrowDownLeft,
  ArrowRightLeft,
  ChevronLeft,
  ChevronRight,
  Code2,
  List,
  PieChart,
  Plus,
  Target,
  Wallet as WalletIcon,
} from 'lucide-react';
import { useMemo, useState } from 'react';
import { CashflowBarChart } from './components/CashflowBarChart';
import { FlutterCodeView } from './components/FlutterCodeView';
import { HistoryView } from './components/HistoryView';
import { MonthlyAnalysisView } from './components/MonthlyAnalysisView';
import { CategoryIcon } from './components/IconBadge';
import { MonefyDonutWheel } from './components/MonefyDonutWheel';
import { TransactionList } from './components/TransactionList';
import { TransactionModal } from './components/TransactionModal';
import { WalletsBudgetsView } from './components/WalletsBudgetsView';
import { useFinanceStore } from './hooks/useFinanceStore';
import type {
  AppTab,
  PeriodMode,
  Transaction,
  TransactionType,
} from './types/finance';
import {
  filterTransactionsByPeriod,
  formatCurrency,
  getPeriodRange,
  shiftPeriodAnchor,
} from './utils/format';

const NAV_ITEMS: Array<{
  id: AppTab;
  label: string;
  mobileLabel: string;
  icon: typeof PieChart;
}> = [
  { id: 'overview', label: 'Ringkasan', mobileLabel: 'Ringkasan', icon: PieChart },
  { id: 'history', label: 'Riwayat', mobileLabel: 'Riwayat', icon: List },
  { id: 'stats', label: 'Statistik', mobileLabel: 'Statistik', icon: PieChart },
  { id: 'wallets', label: 'Akun & Kategori', mobileLabel: 'Kelola', icon: WalletIcon },
  { id: 'flutter', label: 'Kode Flutter', mobileLabel: 'Flutter', icon: Code2 },
];

const PERIOD_MODES: Array<{ id: PeriodMode; label: string }> = [
  { id: 'day', label: 'Hari' },
  { id: 'week', label: 'Minggu' },
  { id: 'month', label: 'Bulan' },
  { id: 'year', label: 'Tahun' },
  { id: 'all', label: 'Semua' },
];

export default function App() {
  const store = useFinanceStore();
  const [activeTab, setActiveTab] = useState<AppTab>('overview');
  const [periodMode, setPeriodMode] = useState<PeriodMode>('month');
  const [anchorDate, setAnchorDate] = useState<Date>(() => new Date());
  const [chartMode, setChartMode] = useState<'expense' | 'income'>('expense');

  // Transaction modal state
  const [modalOpen, setModalOpen] = useState(false);
  const [modalType, setModalType] = useState<TransactionType>('expense');
  const [modalCategoryId, setModalCategoryId] = useState<string | undefined>(undefined);
  const [editingTx, setEditingTx] = useState<Transaction | null>(null);

  const periodRange = useMemo(
    () => getPeriodRange(periodMode, anchorDate),
    [periodMode, anchorDate]
  );

  const periodTransactions = useMemo(
    () => filterTransactionsByPeriod(store.transactions, periodMode, anchorDate),
    [store.transactions, periodMode, anchorDate]
  );

  const currentMonthExpensesByCategory = useMemo(() => {
    const monthlyTx = filterTransactionsByPeriod(store.transactions, 'month', new Date());
    const map: Record<string, number> = {};
    for (const tx of monthlyTx) {
      if (tx.type === 'expense') {
        map[tx.categoryId] = (map[tx.categoryId] || 0) + tx.amount;
      }
    }
    return map;
  }, [store.transactions]);

  const { totalIncome, totalExpense, expenseByCategory, incomeByCategory } = useMemo(() => {
    let inc = 0;
    let exp = 0;
    const expMap: Record<string, number> = {};
    const incMap: Record<string, number> = {};
    for (const tx of periodTransactions) {
      if (tx.type === 'income') {
        inc += tx.amount;
        incMap[tx.categoryId] = (incMap[tx.categoryId] || 0) + tx.amount;
      } else if (tx.type === 'expense') {
        exp += tx.amount;
        expMap[tx.categoryId] = (expMap[tx.categoryId] || 0) + tx.amount;
      }
    }
    return {
      totalIncome: inc,
      totalExpense: exp,
      expenseByCategory: expMap,
      incomeByCategory: incMap,
    };
  }, [periodTransactions]);

  const activeCategoryTotals = chartMode === 'expense' ? expenseByCategory : incomeByCategory;
  const activeTotal = chartMode === 'expense' ? totalExpense : totalIncome;

  const topCategories = useMemo(() => {
    return store.categories
      .filter((c) => c.type === chartMode && (activeCategoryTotals[c.id] || 0) > 0)
      .sort(
        (a, b) => (activeCategoryTotals[b.id] || 0) - (activeCategoryTotals[a.id] || 0)
      )
      .slice(0, 5);
  }, [store.categories, chartMode, activeCategoryTotals]);

  const periodNet = totalIncome - totalExpense;

  const openQuickAdd = (type: TransactionType, categoryId?: string) => {
    setEditingTx(null);
    setModalType(type);
    setModalCategoryId(categoryId);
    setModalOpen(true);
  };

  const openEditTx = (tx: Transaction) => {
    setEditingTx(tx);
    setModalType(tx.type);
    setModalCategoryId(tx.categoryId);
    setModalOpen(true);
  };

  const handleSaveTx = (
    tx: Omit<Transaction, 'id' | 'createdAt'>,
    existingId?: string
  ) => {
    if (existingId) {
      store.updateTransaction(existingId, tx);
    } else {
      store.addTransaction(tx);
    }
  };

  return (
    <div className="min-h-screen flex flex-col bg-[#F4F7FB] text-[#111827]">
      {/* Top Bar Contract: Brand — Nav Links — Primary Action */}
      <header className="sticky top-0 z-30 bg-white/95 dark:bg-[#0f1218]/95 backdrop-blur-md border-b border-[#E5E7EB] dark:border-[#222734] pt-safe">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 h-13 md:h-16 flex items-center justify-between gap-8">
          <button
            type="button"
            onClick={() => setActiveTab('overview')}
            className="flex flex-col items-start leading-tight text-[#111827] whitespace-nowrap shrink-0"
          >
            <span className="text-base md:text-lg font-bold tracking-tight">Dompetku</span>
            <span className="mt-0.5 text-[11px] font-medium text-slate-500">Halo, Randy</span>
          </button>

          <nav
            aria-label="Navigasi utama"
            className="hidden md:flex items-center gap-7 text-sm font-medium"
          >
            {NAV_ITEMS.map((item) => {
              const active = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => setActiveTab(item.id)}
                  className={`py-1 whitespace-nowrap shrink-0 transition-colors border-b-2 ${
                    active
                      ? 'text-[#007AFF] border-[#007AFF] font-semibold'
                      : 'text-slate-500 dark:text-slate-400 border-transparent hover:text-[#111827] dark:hover:text-white'
                  }`}
                >
                  {item.label}
                </button>
              );
            })}
          </nav>

          <div className="flex items-center shrink-0">
            <button
              type="button"
              onClick={() => openQuickAdd('expense')}
              className="inline-flex items-center gap-1.5 px-3.5 md:px-4 h-9 md:h-10 rounded-xl bg-[#007AFF] hover:bg-[#0066D6] text-white text-xs md:text-sm font-semibold active:scale-[0.98] transition-all whitespace-nowrap shrink-0"
            >
              <Plus className="w-4 h-4" strokeWidth={2.5} />
              <span>Catat</span>
            </button>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="flex-1 w-full max-w-7xl mx-auto px-4 sm:px-6 pt-5 pb-24 md:pb-12">
        {activeTab === 'history' && (
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-5">
            <div className="flex items-center gap-1">
              <button
                type="button"
                disabled={periodMode === 'all'}
                onClick={() => setAnchorDate((d) => shiftPeriodAnchor(periodMode, d, -1))}
                aria-label="Periode sebelumnya"
                className="w-9 h-9 rounded-xl bg-white dark:bg-[#161a22] border border-[#E5E7EB] dark:border-[#262b36] flex items-center justify-center text-slate-700 dark:text-slate-200 hover:bg-[#F3F4F6] dark:hover:bg-[#1e232e] disabled:opacity-35 transition-colors"
              >
                <ChevronLeft className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => setAnchorDate(new Date())}
                title="Kembali ke hari ini"
                className="px-3.5 h-9 rounded-xl bg-white dark:bg-[#161a22] border border-[#E5E7EB] dark:border-[#262b36] text-sm font-semibold text-[#111827] dark:text-white whitespace-nowrap min-w-[144px] text-center hover:bg-[#F3F4F6] dark:hover:bg-[#1e232e] transition-colors"
              >
                {periodRange.label}
              </button>
              <button
                type="button"
                disabled={periodMode === 'all'}
                onClick={() => setAnchorDate((d) => shiftPeriodAnchor(periodMode, d, 1))}
                aria-label="Periode berikutnya"
                className="w-9 h-9 rounded-xl bg-white dark:bg-[#161a22] border border-[#E5E7EB] dark:border-[#262b36] flex items-center justify-center text-slate-700 dark:text-slate-200 hover:bg-[#F3F4F6] dark:hover:bg-[#1e232e] disabled:opacity-35 transition-colors"
              >
                <ChevronRight className="w-4 h-4" />
              </button>
            </div>

            <div className="flex items-center gap-1 p-1 rounded-xl bg-[#ECEEF2] dark:bg-[#161a22] overflow-x-auto no-scrollbar self-start sm:self-auto">
              {PERIOD_MODES.map((m) => (
                <button
                  key={m.id}
                  type="button"
                  onClick={() => setPeriodMode(m.id)}
                  className={`px-3 py-1.5 rounded-lg text-xs font-semibold transition-colors whitespace-nowrap shrink-0 ${
                    periodMode === m.id
                      ? 'bg-white dark:bg-[#262c3a] text-[#111827] dark:text-white border border-[#E5E7EB]/70 dark:border-[#323a4d]'
                      : 'text-slate-600 dark:text-slate-400 hover:text-[#111827] dark:hover:text-white'
                  }`}
                >
                  {m.label}
                </button>
              ))}
            </div>
          </div>
        )}

        {/* OVERVIEW / DASHBOARD */}
        {activeTab === 'overview' && (
          <div className="space-y-6 animate-fade-in">
            <section className="rounded-[20px] bg-[#0F74D6] px-5 py-5 text-white shadow-sm">
              <div className="flex items-start justify-between gap-4">
                <div>
                  <p className="text-[13px] font-medium text-blue-100">Total Saldo</p>
                  <p className="mt-1 text-[28px] leading-none font-bold tracking-tight tabular-nums">
                    {formatCurrency(store.totalNetWorth, store.settings.currency)}
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => setActiveTab('wallets')}
                  className="h-9 w-9 rounded-full bg-white/15 flex items-center justify-center"
                  aria-label="Kelola akun"
                >
                  <WalletIcon className="w-4 h-4" />
                </button>
              </div>

              <div className="mt-5">
                <div className="flex items-center justify-between text-[11px] text-blue-100">
                  <span>Anggaran bulan ini</span>
                  <span>{Math.max(0, Math.round((1 - totalExpense / Math.max(store.settings.monthlyBudgetTotal, 1)) * 100))}% tersisa</span>
                </div>
                <div className="mt-2 h-1.5 rounded-full bg-white/30 overflow-hidden">
                  <div
                    className="h-full rounded-full bg-white"
                    style={{ width: `${Math.min(100, Math.max(4, (totalExpense / Math.max(store.settings.monthlyBudgetTotal, 1)) * 100))}%` }}
                  />
                </div>
              </div>
            </section>

            <section className="rounded-[18px] border border-[#E5EAF1] bg-white p-2 shadow-sm">
              <div className="grid grid-cols-4">
                {[
                  { label: 'Pemasukan', icon: ArrowDownLeft, type: 'income' as const },
                  { label: 'Pengeluaran', icon: ArrowDownLeft, type: 'expense' as const },
                  { label: 'Transfer', icon: ArrowRightLeft, type: 'transfer' as const },
                  { label: 'Target', icon: Target, type: 'expense' as const },
                ].map((action) => (
                  <button
                    key={action.label}
                    type="button"
                    onClick={() => action.label === 'Target' ? setActiveTab('wallets') : openQuickAdd(action.type)}
                    className="flex min-h-[78px] flex-col items-center justify-center gap-2 rounded-xl text-[11px] font-semibold text-[#4B5563] transition-colors hover:bg-[#F4F7FB]"
                  >
                    <span className="flex h-10 w-10 items-center justify-center rounded-full bg-[#EDF5FF] text-[#007AFF]">
                      <action.icon className={`h-[18px] w-[18px] ${action.label === 'Pengeluaran' ? '-scale-x-100' : ''}`} />
                    </span>
                    {action.label}
                  </button>
                ))}
              </div>
            </section>

            <div className="mx-auto grid w-full max-w-[620px] gap-5 items-start lg:max-w-none lg:grid-cols-[1.05fr_0.95fr]">
              {/* Left: Category Donut Diagram + Quick Entry */}
              <div className="space-y-6">
                <MonefyDonutWheel
                  categories={store.categories}
                  totalsByCategory={activeCategoryTotals}
                  totalExpense={totalExpense}
                  totalIncome={totalIncome}
                  currency={store.settings.currency}
                  mode={chartMode}
                  onModeChange={setChartMode}
                  onQuickAdd={openQuickAdd}
                />

                {/* Flat Income vs Expense Bar Chart + Condition Summary */}
                <CashflowBarChart
                  transactions={periodTransactions}
                  periodMode={periodMode}
                  totalIncome={totalIncome}
                  totalExpense={totalExpense}
                  currency={store.settings.currency}
                />
              </div>

              {/* Right: Top Categories & Recent Transactions */}
              <div className="space-y-6">
                <section className="bg-white dark:bg-[#161a22] rounded-2xl p-5 border border-[#E5E7EB] dark:border-[#262b36]">
                  <div className="flex items-center justify-between mb-3.5">
                    <h2 className="text-sm font-semibold text-[#111827] dark:text-white">
                      {chartMode === 'expense'
                        ? 'Pengeluaran Berdasarkan Kategori'
                        : 'Pemasukan Berdasarkan Kategori'}
                    </h2>
                    <span className="text-xs text-slate-500 dark:text-slate-400 tabular-nums">
                      {topCategories.length} kategori
                    </span>
                  </div>

                  {topCategories.length === 0 ? (
                    <p className="py-4 text-sm text-slate-500 dark:text-slate-400 text-center">
                      Belum ada catatan {chartMode === 'expense' ? 'pengeluaran' : 'pemasukan'} di periode ini.
                    </p>
                  ) : (
                    <div className="space-y-3">
                      {topCategories.map((cat) => {
                        const amount = activeCategoryTotals[cat.id] || 0;
                        const pct = activeTotal > 0 ? Math.round((amount / activeTotal) * 100) : 0;
                        return (
                          <button
                            key={cat.id}
                            type="button"
                            onClick={() => openQuickAdd(chartMode, cat.id)}
                            className="w-full text-left group"
                          >
                            <div className="flex items-center justify-between gap-3 mb-1.5">
                              <div className="flex items-center gap-2.5 min-w-0">
                                <span
                                  className="w-7 h-7 rounded-full flex items-center justify-center shrink-0"
                                  style={{
                                    backgroundColor: `${cat.color}14`,
                                    color: cat.color,
                                  }}
                                >
                                  <CategoryIcon name={cat.icon} className="w-3.5 h-3.5" />
                                </span>
                                <span className="text-sm font-medium text-[#111827] dark:text-slate-200 truncate">
                                  {cat.name}
                                </span>
                                <span className="text-xs text-slate-400 tabular-nums">
                                  {pct}%
                                </span>
                              </div>
                              <span className="text-sm font-semibold text-[#111827] dark:text-white tabular-nums shrink-0">
                                {formatCurrency(amount, store.settings.currency)}
                              </span>
                            </div>
                            <div className="h-1.5 w-full rounded-full bg-[#F1F5F9] dark:bg-[#232834] overflow-hidden">
                              <div
                                className="h-full rounded-full transition-all duration-300"
                                style={{
                                  width: `${Math.max(3, pct)}%`,
                                  backgroundColor: cat.color,
                                }}
                              />
                            </div>
                          </button>
                        );
                      })}
                    </div>
                  )}
                </section>

                <section>
                  <div className="flex items-center justify-between px-1 mb-2.5">
                    <h2 className="text-sm font-semibold text-[#111827] dark:text-white">
                      Transaksi Terbaru
                    </h2>
                    {periodTransactions.length > 0 && (
                      <button
                        type="button"
                        onClick={() => setActiveTab('history')}
                        className="text-xs font-semibold text-[#007AFF] hover:underline whitespace-nowrap"
                      >
                        Lihat semua
                      </button>
                    )}
                  </div>
                  <TransactionList
                    transactions={periodTransactions}
                    categoryMap={store.categoryMap}
                    walletMap={store.walletMap}
                    currency={store.settings.currency}
                    onSelect={openEditTx}
                    limit={6}
                  />
                </section>
              </div>
            </div>
          </div>
        )}

        {/* HISTORY VIEW */}
        {activeTab === 'history' && (
          <HistoryView
            transactions={periodTransactions}
            wallets={store.wallets}
            categoryMap={store.categoryMap}
            walletMap={store.walletMap}
            currency={store.settings.currency}
            periodLabel={periodRange.label}
            onSelectTransaction={openEditTx}
          />
        )}

        {/* WALLETS, CATEGORIES, BUDGETS & SETTINGS */}
        {activeTab === 'wallets' && (
          <WalletsBudgetsView
            wallets={store.wallets}
            walletBalances={store.walletBalances}
            totalNetWorth={store.totalNetWorth}
            categories={store.categories}
            monthExpenseByCategory={currentMonthExpensesByCategory}
            settings={store.settings}
            onAddWallet={store.addWallet}
            onDeleteWallet={store.deleteWallet}
            onAddCategory={store.addCategory}
            onUpdateCategory={store.updateCategory}
            onDeleteCategory={store.deleteCategory}
            onUpdateSettings={store.updateSettings}
            onUpdateCategoryBudget={store.updateCategoryBudget}
            onResetData={store.resetStarterData}
            onClearTransactions={store.clearAllTransactions}
          />
        )}

        {/* MONTHLY ANALYSIS */}
        {activeTab === 'stats' && (
          <MonthlyAnalysisView
            transactions={periodTransactions}
            categories={store.categories}
            currency={store.settings.currency}
            periodLabel={periodRange.label}
            onPrevious={() => setAnchorDate((d) => shiftPeriodAnchor(periodMode, d, -1))}
            onNext={() => setAnchorDate((d) => shiftPeriodAnchor(periodMode, d, 1))}
          />
        )}

        {/* FLUTTER / DART SOURCE CODE VIEW */}
        {activeTab === 'flutter' && <FlutterCodeView />}
      </main>

      {/* Fixed Bottom iOS Tab Bar (Mobile Only) */}
      <nav
        aria-label="Navigasi bawah"
        className="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white border-t border-[#E5E7EB] pb-safe"
      >
        <div className="grid grid-cols-5 h-16 items-center px-2">
          <button type="button" onClick={() => setActiveTab('overview')} className={`flex flex-col items-center justify-center min-h-[44px] ${activeTab === 'overview' ? 'text-[#007AFF]' : 'text-slate-500'}`}>
            <PieChart className="w-5 h-5" />
            <span className="mt-1 text-[10px] font-semibold">Ringkasan</span>
          </button>
          <button type="button" onClick={() => setActiveTab('history')} className={`flex flex-col items-center justify-center min-h-[44px] ${activeTab === 'history' ? 'text-[#007AFF]' : 'text-slate-500'}`}>
            <List className="w-5 h-5" />
            <span className="mt-1 text-[10px] font-semibold">Catat</span>
          </button>
          <button type="button" onClick={() => openQuickAdd('expense')} aria-label="Tambah transaksi" className="mx-auto flex h-12 w-12 -translate-y-3 items-center justify-center rounded-full bg-[#007AFF] text-white shadow-[0_6px_18px_rgba(0,122,255,0.24)]">
            <Plus className="h-6 w-6" strokeWidth={2.5} />
          </button>
          <button type="button" onClick={() => setActiveTab('stats')} className={`flex flex-col items-center justify-center min-h-[44px] ${activeTab === 'stats' ? 'text-[#007AFF]' : 'text-slate-500'}`}>
            <PieChart className="w-5 h-5" />
            <span className="mt-1 text-[10px] font-semibold">Statistik</span>
          </button>
          <button type="button" onClick={() => setActiveTab('wallets')} className={`flex flex-col items-center justify-center min-h-[44px] ${activeTab === 'wallets' ? 'text-[#007AFF]' : 'text-slate-500'}`}>
            <WalletIcon className="w-5 h-5" />
            <span className="mt-1 text-[10px] font-semibold">Akun</span>
          </button>
        </div>
      </nav>

      {/* Add / Edit Transaction Modal */}
      <TransactionModal
        isOpen={modalOpen}
        initialType={modalType}
        initialCategoryId={modalCategoryId}
        editingTransaction={editingTx}
        categories={store.categories}
        wallets={store.wallets}
        currency={store.settings.currency}
        onClose={() => setModalOpen(false)}
        onSave={handleSaveTx}
        onDelete={store.deleteTransaction}
      />
    </div>
  );
}
