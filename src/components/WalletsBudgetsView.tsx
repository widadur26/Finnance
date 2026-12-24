import { Moon, Plus, RotateCcw, Sun, Trash2 } from 'lucide-react';
import { useState } from 'react';
import type {
  Category,
  CurrencyCode,
  FinanceSettings,
  IconKey,
  Wallet,
} from '../types/finance';
import { CURRENCY_META, formatCurrency } from '../utils/format';
import { CategoryManager } from './CategoryManager';
import { CategoryIcon } from './IconBadge';

interface WalletsBudgetsViewProps {
  wallets: Wallet[];
  walletBalances: Record<string, number>;
  totalNetWorth: number;
  categories: Category[];
  monthExpenseByCategory: Record<string, number>;
  settings: FinanceSettings;
  onAddWallet: (wallet: Omit<Wallet, 'id'>) => void;
  onDeleteWallet: (id: string) => void;
  onAddCategory: (cat: Omit<Category, 'id'>) => void;
  onUpdateCategory: (id: string, patch: Partial<Omit<Category, 'id'>>) => void;
  onDeleteCategory: (id: string) => void;
  onUpdateSettings: (patch: Partial<FinanceSettings>) => void;
  onUpdateCategoryBudget: (categoryId: string, limit: number) => void;
  onResetData: () => void;
  onClearTransactions: () => void;
}

const WALLET_ICON_OPTIONS: Array<{ key: IconKey; label: string; color: string }> = [
  { key: 'banknote', label: 'Tunai', color: '#16A34A' },
  { key: 'landmark', label: 'Bank', color: '#007AFF' },
  { key: 'wallet', label: 'Digital', color: '#007AFF' },
  { key: 'credit-card', label: 'Kartu', color: '#334155' },
];

export function WalletsBudgetsView({
  wallets,
  walletBalances,
  totalNetWorth,
  categories,
  monthExpenseByCategory,
  settings,
  onAddWallet,
  onDeleteWallet,
  onAddCategory,
  onUpdateCategory,
  onDeleteCategory,
  onUpdateSettings,
  onUpdateCategoryBudget,
  onResetData,
  onClearTransactions,
}: WalletsBudgetsViewProps) {
  const [showAddWallet, setShowAddWallet] = useState(false);
  const [wName, setWName] = useState('');
  const [wSubtitle, setWSubtitle] = useState('Akun tambahan');
  const [wInitial, setWInitial] = useState('0');
  const [wIcon, setWIcon] = useState<IconKey>('wallet');
  const [confirmClear, setConfirmClear] = useState(false);
  const [confirmDeleteWalletId, setConfirmDeleteWalletId] = useState<string | null>(null);

  const expenseCategories = categories.filter((c) => c.type === 'expense');

  const handleCreateWallet = (e: React.FormEvent) => {
    e.preventDefault();
    if (!wName.trim()) return;
    const preset =
      WALLET_ICON_OPTIONS.find((opt) => opt.key === wIcon) || WALLET_ICON_OPTIONS[0];
    onAddWallet({
      name: wName.trim(),
      subtitle: wSubtitle.trim() || 'Akun',
      initialBalance: Number(wInitial) || 0,
      icon: preset.key,
      color: preset.color,
    });
    setWName('');
    setWSubtitle('Akun tambahan');
    setWInitial('0');
    setShowAddWallet(false);
  };

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="grid lg:grid-cols-2 gap-6 items-start">
        {/* Left column: Wallets & Settings */}
        <section className="space-y-5">
          <div className="bg-white dark:bg-[#161a22] rounded-2xl p-5 border border-[#E5E7EB] dark:border-[#262b36]">
            <div className="flex items-start justify-between gap-4">
              <div>
                <div className="text-xs font-medium text-slate-500 dark:text-slate-400">
                  Total Saldo Keseluruhan
                </div>
                <div className="mt-1 text-2xl sm:text-3xl font-bold tracking-tight text-[#111827] dark:text-white tabular-nums">
                  {formatCurrency(totalNetWorth, settings.currency)}
                </div>
                <div className="mt-1 text-xs text-slate-500 dark:text-slate-400 tabular-nums">
                  {wallets.length} akun aktif
                </div>
              </div>
              <button
                type="button"
                onClick={() => setShowAddWallet((v) => !v)}
                className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-[#007AFF] hover:bg-[#0066D6] text-white text-xs font-semibold transition-colors whitespace-nowrap shrink-0"
              >
                <Plus className="w-3.5 h-3.5" />
                <span>Tambah Akun</span>
              </button>
            </div>

            {showAddWallet && (
              <form
                onSubmit={handleCreateWallet}
                className="mt-4 pt-4 border-t border-[#E5E7EB] dark:border-[#262b36] space-y-3"
              >
                <div className="grid sm:grid-cols-2 gap-2.5">
                  <input
                    type="text"
                    required
                    value={wName}
                    onChange={(e) => setWName(e.target.value)}
                    placeholder="Nama akun (mis. OVO, BNI)"
                    className="h-10 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3 text-sm text-[#111827] dark:text-white focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
                  />
                  <input
                    type="number"
                    value={wInitial}
                    onChange={(e) => setWInitial(e.target.value)}
                    placeholder="Saldo awal"
                    className="h-10 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3 text-sm text-[#111827] dark:text-white tabular-nums focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
                  />
                </div>
                <div className="flex items-center gap-2 flex-wrap">
                  {WALLET_ICON_OPTIONS.map((opt) => (
                    <button
                      key={opt.key}
                      type="button"
                      onClick={() => setWIcon(opt.key)}
                      className={`px-3 py-1.5 rounded-lg text-xs font-semibold flex items-center gap-1.5 border transition-colors ${
                        wIcon === opt.key
                          ? 'bg-[#007AFF] text-white border-[#007AFF]'
                          : 'bg-white dark:bg-[#0f1218] text-slate-600 dark:text-slate-300 border-[#E5E7EB] dark:border-[#262b36]'
                      }`}
                    >
                      <CategoryIcon name={opt.key} className="w-3.5 h-3.5" />
                      <span>{opt.label}</span>
                    </button>
                  ))}
                  <button
                    type="submit"
                    className="ml-auto px-4 py-1.5 rounded-lg bg-[#007AFF] text-white text-xs font-semibold hover:bg-[#0066D6]"
                  >
                    Simpan
                  </button>
                </div>
              </form>
            )}

            <div className="mt-4 divide-y divide-[#F1F5F9] dark:divide-[#262b36]">
              {wallets.map((wallet) => {
                const balance = walletBalances[wallet.id] ?? wallet.initialBalance;
                const confirming = confirmDeleteWalletId === wallet.id;
                return (
                  <div
                    key={wallet.id}
                    className="flex items-center gap-3 py-3.5 first:pt-2 last:pb-0"
                  >
                    <span
                      className="w-10 h-10 rounded-full flex items-center justify-center shrink-0"
                      style={{
                        backgroundColor: `${wallet.color}14`,
                        color: wallet.color,
                      }}
                    >
                      <CategoryIcon name={wallet.icon} className="w-5 h-5" />
                    </span>
                    <div className="min-w-0 flex-1">
                      <div className="text-sm font-semibold text-[#111827] dark:text-white truncate">
                        {wallet.name}
                      </div>
                      <div className="text-xs text-slate-500 dark:text-slate-400 truncate">
                        {wallet.subtitle}
                      </div>
                    </div>
                    {!confirming ? (
                      <>
                        <div className="text-sm font-bold text-[#111827] dark:text-white tabular-nums shrink-0">
                          {formatCurrency(balance, settings.currency)}
                        </div>
                        {wallets.length > 1 && (
                          <button
                            type="button"
                            onClick={() => setConfirmDeleteWalletId(wallet.id)}
                            aria-label={`Hapus akun ${wallet.name}`}
                            className="w-9 h-9 rounded-lg flex items-center justify-center text-slate-400 hover:text-[#DC2626] hover:bg-[#DC2626]/10 transition-colors shrink-0"
                          >
                            <Trash2 className="w-4 h-4" />
                          </button>
                        )}
                      </>
                    ) : (
                      <div className="flex items-center gap-1.5 shrink-0">
                        <button
                          type="button"
                          onClick={() => {
                            onDeleteWallet(wallet.id);
                            setConfirmDeleteWalletId(null);
                          }}
                          className="px-2.5 py-1.5 rounded-lg bg-[#DC2626] text-white text-xs font-semibold"
                        >
                          Hapus
                        </button>
                        <button
                          type="button"
                          onClick={() => setConfirmDeleteWalletId(null)}
                          className="px-2.5 py-1.5 rounded-lg bg-[#F3F4F6] dark:bg-[#232834] text-slate-700 dark:text-slate-200 text-xs font-semibold"
                        >
                          Batal
                        </button>
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          {/* Monthly category budgets */}
          <div className="bg-white dark:bg-[#161a22] rounded-2xl p-5 border border-[#E5E7EB] dark:border-[#262b36] space-y-4">
            <div>
              <h3 className="text-base font-semibold text-[#111827] dark:text-white tracking-tight">
                Anggaran Bulanan
              </h3>
              <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
                Batas pengeluaran per kategori pada bulan berjalan.
              </p>
            </div>

            <div className="divide-y divide-[#F1F5F9] dark:divide-[#262b36]">
              {expenseCategories.slice(0, 8).map((cat) => {
                const spent = monthExpenseByCategory[cat.id] || 0;
                const limit = settings.categoryBudgets[cat.id] || 0;
                const ratio = limit > 0 ? Math.min(1, spent / limit) : 0;
                const over = limit > 0 && spent > limit;

                return (
                  <div key={cat.id} className="py-3 first:pt-1 last:pb-0 space-y-2">
                    <div className="flex items-center justify-between gap-3">
                      <div className="flex items-center gap-2.5 min-w-0">
                        <span
                          className="w-8 h-8 rounded-full flex items-center justify-center shrink-0"
                          style={{
                            backgroundColor: `${cat.color}14`,
                            color: cat.color,
                          }}
                        >
                          <CategoryIcon name={cat.icon} className="w-4 h-4" />
                        </span>
                        <div className="min-w-0">
                          <div className="text-sm font-medium text-[#111827] dark:text-white truncate">
                            {cat.name}
                          </div>
                          <div className="text-[11px] text-slate-500 dark:text-slate-400 tabular-nums">
                            {formatCurrency(spent, settings.currency, true)}
                            {limit > 0
                              ? ` / ${formatCurrency(limit, settings.currency, true)}`
                              : ' · Tanpa batas'}
                            {over && (
                              <span className="ml-1.5 text-[#DC2626] dark:text-red-400 font-semibold">
                                Melebihi
                              </span>
                            )}
                          </div>
                        </div>
                      </div>

                      <input
                        type="number"
                        min={0}
                        step={50000}
                        aria-label={`Batas anggaran ${cat.name}`}
                        value={limit || ''}
                        placeholder="0"
                        onChange={(e) =>
                          onUpdateCategoryBudget(cat.id, Number(e.target.value) || 0)
                        }
                        className="w-28 h-9 rounded-lg bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-2.5 text-right text-xs font-semibold text-[#111827] dark:text-white tabular-nums focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
                      />
                    </div>

                    {limit > 0 && (
                      <div className="h-1.5 w-full rounded-full bg-[#F1F5F9] dark:bg-[#232834] overflow-hidden">
                        <div
                          className="h-full rounded-full transition-all duration-300"
                          style={{
                            width: `${Math.max(4, ratio * 100)}%`,
                            backgroundColor: over ? '#DC2626' : '#007AFF',
                          }}
                        />
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          {/* Preferences */}
          <div className="bg-white dark:bg-[#161a22] rounded-2xl p-5 border border-[#E5E7EB] dark:border-[#262b36] space-y-4">
            <h3 className="text-sm font-semibold text-[#111827] dark:text-white">
              Pengaturan
            </h3>

            <div className="flex items-center justify-between gap-4">
              <div>
                <div className="text-sm font-medium text-[#111827] dark:text-slate-200">
                  Mata Uang
                </div>
                <div className="text-xs text-slate-500 dark:text-slate-400">
                  Default: Rupiah (IDR)
                </div>
              </div>
              <select
                value={settings.currency}
                onChange={(e) =>
                  onUpdateSettings({ currency: e.target.value as CurrencyCode })
                }
                aria-label="Pilih mata uang"
                className="h-10 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3 text-sm font-medium text-[#111827] dark:text-white focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
              >
                {(Object.keys(CURRENCY_META) as CurrencyCode[]).map((code) => (
                  <option key={code} value={code}>
                    {CURRENCY_META[code].label}
                  </option>
                ))}
              </select>
            </div>

            <div className="flex items-center justify-between gap-4 pt-3 border-t border-[#F1F5F9] dark:border-[#262b36]">
              <div>
                <div className="text-sm font-medium text-[#111827] dark:text-slate-200">
                  Tema Tampilan
                </div>
                <div className="text-xs text-slate-500 dark:text-slate-400">
                  {settings.darkMode ? 'Mode gelap aktif' : 'Mode terang (putih)'}
                </div>
              </div>
              <button
                type="button"
                onClick={() => onUpdateSettings({ darkMode: !settings.darkMode })}
                className="inline-flex items-center gap-2 px-3.5 py-2 rounded-xl bg-[#F3F4F6] dark:bg-[#232834] text-[#111827] dark:text-slate-100 text-xs font-semibold hover:bg-[#E5E7EB] dark:hover:bg-[#2d3342] transition-colors"
              >
                {settings.darkMode ? (
                  <>
                    <Sun className="w-4 h-4 text-amber-400" />
                    <span>Terang</span>
                  </>
                ) : (
                  <>
                    <Moon className="w-4 h-4 text-slate-600" />
                    <span>Gelap</span>
                  </>
                )}
              </button>
            </div>

            <div className="pt-3 border-t border-[#F1F5F9] dark:border-[#262b36] flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={onResetData}
                className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-[#F3F4F6] dark:bg-[#232834] text-slate-700 dark:text-slate-200 text-xs font-semibold hover:bg-[#E5E7EB] dark:hover:bg-[#2d3342] transition-colors"
              >
                <RotateCcw className="w-3.5 h-3.5" />
                <span>Muat Ulang Data Contoh</span>
              </button>
              {!confirmClear ? (
                <button
                  type="button"
                  onClick={() => setConfirmClear(true)}
                  className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl text-[#DC2626] dark:text-red-400 hover:bg-[#DC2626]/10 text-xs font-semibold transition-colors"
                >
                  <Trash2 className="w-3.5 h-3.5" />
                  <span>Kosongkan Transaksi</span>
                </button>
              ) : (
                <div className="inline-flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => {
                      onClearTransactions();
                      setConfirmClear(false);
                    }}
                    className="px-3 py-1.5 rounded-lg bg-[#DC2626] text-white text-xs font-semibold"
                  >
                    Ya, Kosongkan
                  </button>
                  <button
                    type="button"
                    onClick={() => setConfirmClear(false)}
                    className="px-3 py-1.5 rounded-lg bg-[#F3F4F6] dark:bg-[#232834] text-slate-700 dark:text-slate-200 text-xs font-semibold"
                  >
                    Batal
                  </button>
                </div>
              )}
            </div>
          </div>
        </section>

        {/* Right column: Full Category CRUD Manager */}
        <CategoryManager
          categories={categories}
          onAddCategory={onAddCategory}
          onUpdateCategory={onUpdateCategory}
          onDeleteCategory={onDeleteCategory}
        />
      </div>
    </div>
  );
}
