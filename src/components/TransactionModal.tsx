import { ChevronLeft, Trash2 } from 'lucide-react';
import { useEffect, useMemo, useState } from 'react';
import type {
  Category,
  CurrencyCode,
  Transaction,
  TransactionType,
  Wallet,
} from '../types/finance';
import {
  CURRENCY_META,
  formatCurrency,
  getCurrentTimeHHMM,
  getTodayISO,
} from '../utils/format';
import { CategoryIcon } from './IconBadge';

interface TransactionModalProps {
  isOpen: boolean;
  initialType: TransactionType;
  initialCategoryId?: string;
  editingTransaction?: Transaction | null;
  categories: Category[];
  wallets: Wallet[];
  currency: CurrencyCode;
  onClose: () => void;
  onSave: (tx: Omit<Transaction, 'id' | 'createdAt'>, existingId?: string) => void;
  onDelete?: (id: string) => void;
}



export function TransactionModal({
  isOpen,
  initialType,
  initialCategoryId,
  editingTransaction,
  categories,
  wallets,
  currency,
  onClose,
  onSave,
  onDelete,
}: TransactionModalProps) {
  const [type, setType] = useState<TransactionType>(initialType);
  const [amountStr, setAmountStr] = useState<string>('0');
  const [categoryId, setCategoryId] = useState<string>('');
  const [walletId, setWalletId] = useState<string>(wallets[0]?.id || 'tunai');
  const [toWalletId, setToWalletId] = useState<string>(
    wallets[1]?.id || wallets[0]?.id || 'bca'
  );
  const [note, setNote] = useState<string>('');
  const [date, setDate] = useState<string>(getTodayISO());
  const [time, setTime] = useState<string>(getCurrentTimeHHMM());
  const [error, setError] = useState<string>('');
  const [confirmDelete, setConfirmDelete] = useState<boolean>(false);

  const availableCategories = useMemo(
    () => categories.filter((c) => c.type === (type === 'income' ? 'income' : 'expense')),
    [categories, type]
  );

  useEffect(() => {
    if (!isOpen) return;
    setError('');
    setConfirmDelete(false);
    if (editingTransaction) {
      setType(editingTransaction.type);
      setAmountStr(String(editingTransaction.amount));
      setCategoryId(editingTransaction.categoryId);
      setWalletId(editingTransaction.walletId);
      setToWalletId(
        editingTransaction.toWalletId ||
          wallets.find((w) => w.id !== editingTransaction.walletId)?.id ||
          wallets[0]?.id ||
          ''
      );
      setNote(editingTransaction.note || '');
      setDate(editingTransaction.date);
      setTime(editingTransaction.time || getCurrentTimeHHMM());
    } else {
      setType(initialType);
      setAmountStr('0');
      const filtered = categories.filter(
        (c) => c.type === (initialType === 'income' ? 'income' : 'expense')
      );
      const chosen =
        initialCategoryId && filtered.some((c) => c.id === initialCategoryId)
          ? initialCategoryId
          : filtered[0]?.id || '';
      setCategoryId(chosen);
      setWalletId(wallets[0]?.id || 'tunai');
      setToWalletId(wallets[1]?.id || wallets[0]?.id || 'bca');
      setNote('');
      setDate(getTodayISO());
      setTime(getCurrentTimeHHMM());
    }
  }, [isOpen, initialType, initialCategoryId, editingTransaction, categories, wallets]);

  const handleTypeChange = (nextType: TransactionType) => {
    setType(nextType);
    setError('');
    if (nextType !== 'transfer') {
      const nextList = categories.filter((c) => c.type === nextType);
      if (!nextList.some((c) => c.id === categoryId)) {
        setCategoryId(nextList[0]?.id || '');
      }
    }
  };

  const handleKeyPress = (key: string) => {
    setError('');
    if (key === 'del') {
      setAmountStr((prev) => (prev.length <= 1 ? '0' : prev.slice(0, -1)));
      return;
    }
    setAmountStr((prev) => {
      if (prev.length >= 11) return prev;
      if (prev === '0') return key === '000' || key === '0' ? '0' : key;
      return `${prev}${key}`;
    });
  };

  const parsedAmount = Number(amountStr) || 0;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (parsedAmount <= 0) {
      setError('Masukkan nominal lebih dari 0.');
      return;
    }
    if (type === 'transfer' && walletId === toWalletId) {
      setError('Pilih akun tujuan yang berbeda.');
      return;
    }
    onSave(
      {
        type,
        amount: parsedAmount,
        categoryId: type === 'transfer' ? 'transfer' : categoryId,
        walletId,
        toWalletId: type === 'transfer' ? toWalletId : undefined,
        note: note.trim(),
        date,
        time: time || getCurrentTimeHHMM(),
      },
      editingTransaction?.id
    );
    onClose();
  };

  if (!isOpen) return null;

  const accentBg = 'bg-[#10A89A] hover:bg-[#0B9186]';

  const quickPresets =
    currency === 'IDR' ? [25000, 50000, 100000, 250000] : [10, 25, 50, 100];

  return (
    <div
      className="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-slate-950/40 backdrop-blur-[2px] p-0 sm:p-4"
      role="dialog"
      aria-modal="true"
      aria-labelledby="tx-modal-title"
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <form
        onSubmit={handleSubmit}
        className="fixed inset-x-0 bottom-0 mx-auto h-[94vh] w-full max-w-[440px] overflow-y-auto no-scrollbar bg-white dark:bg-[#161a22] rounded-t-3xl sm:relative sm:inset-auto sm:bottom-auto sm:h-auto sm:max-h-[94vh] sm:rounded-2xl border border-[#E5E7EB] dark:border-[#262b36] animate-sheet-up flex flex-col"
      >
        {/* Mobile grab handle */}
        <div className="sm:hidden w-10 h-1 rounded-full bg-slate-300 dark:bg-slate-600 mx-auto mt-2.5" />

        {/* Header */}
        <div className="grid grid-cols-[40px_1fr_40px] items-center px-4 pt-3 pb-2">
          <button
            type="button"
            onClick={onClose}
            aria-label="Kembali"
            className="w-10 h-10 rounded-full flex items-center justify-center text-slate-700 hover:bg-[#F3F4F6] transition-colors"
          >
            <ChevronLeft className="w-5 h-5" />
          </button>
          <h2
            id="tx-modal-title"
            className="text-center text-base font-bold text-[#111827] dark:text-white"
          >
            {editingTransaction ? 'Ubah Transaksi' : 'Catat Transaksi'}
          </h2>
          {editingTransaction && onDelete && !confirmDelete ? (
            <button
              type="button"
              onClick={() => setConfirmDelete(true)}
              aria-label="Hapus transaksi"
              className="w-10 h-10 rounded-full flex items-center justify-center text-[#DC2626] hover:bg-[#DC2626]/10 transition-colors"
            >
              <Trash2 className="w-[18px] h-[18px]" />
            </button>
          ) : <span />}
        </div>

        {/* Inline Delete Confirmation Banner (iOS native-feeling, no window.confirm) */}
        {editingTransaction && onDelete && confirmDelete && (
          <div className="mx-5 mb-3 rounded-xl bg-[#FEF2F2] dark:bg-red-950/40 border border-[#FECACA] dark:border-red-900/60 p-3.5 flex items-center justify-between gap-3">
            <span className="text-xs font-medium text-[#991B1B] dark:text-red-200">
              Yakin ingin menghapus transaksi ini?
            </span>
            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={() => setConfirmDelete(false)}
                className="px-3 py-1.5 rounded-lg bg-white dark:bg-[#232834] border border-[#E5E7EB] dark:border-[#32394a] text-xs font-semibold text-slate-700 dark:text-slate-200"
              >
                Batal
              </button>
              <button
                type="button"
                onClick={() => {
                  onDelete(editingTransaction.id);
                  onClose();
                }}
                className="px-3 py-1.5 rounded-lg bg-[#007AFF] hover:bg-[#0066D6] text-white text-xs font-semibold"
              >
                Ya, Hapus
              </button>
            </div>
          </div>
        )}

        <div className="px-5 pb-5 space-y-3.5">
          {/* Type segmented control */}
          <div className="grid grid-cols-2 gap-1 p-1 rounded-xl bg-[#F3F4F6] dark:bg-[#0f1218]">
            {(
              [
                { id: 'expense', label: 'Pengeluaran' },
                { id: 'income', label: 'Pemasukan' },
              ] as const
            ).map((opt) => (
              <button
                key={opt.id}
                type="button"
                onClick={() => handleTypeChange(opt.id)}
                className={`py-2 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap ${
                  type === opt.id
                    ? 'bg-white dark:bg-[#232834] text-[#111827] dark:text-white border border-[#E5E7EB]/80 dark:border-[#2e3545]'
                    : 'text-slate-500 dark:text-slate-400 hover:text-[#111827] dark:hover:text-white'
                }`}
              >
                {opt.label}
              </button>
            ))}
          </div>

          {/* Amount readout */}
          <div className="rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] px-4 py-3 text-center border border-[#E5E7EB] dark:border-[#262b36]">
            <div className="text-[11px] font-medium text-slate-500 dark:text-slate-400">
              {CURRENCY_META[currency].label}
            </div>
            <div
              className="mt-0.5 text-3xl font-bold tracking-tight tabular-nums text-[#111827] dark:text-white"
            >
              {formatCurrency(parsedAmount, currency)}
            </div>
            <div className="mt-2 flex items-center justify-center gap-1.5 flex-wrap">
              {quickPresets.map((preset) => (
                <button
                  key={preset}
                  type="button"
                  onClick={() => {
                    setError('');
                    setAmountStr(String(preset));
                  }}
                  className="px-2.5 py-1 rounded-lg bg-white dark:bg-[#1c212c] border border-[#E5E7EB] dark:border-[#2c3342] text-[11px] font-semibold text-slate-600 dark:text-slate-300 hover:border-[#007AFF] hover:text-[#007AFF] tabular-nums transition-colors"
                >
                  {formatCurrency(preset, currency, true)}
                </button>
              ))}
            </div>
          </div>

          {/* Payment source */}
          {type !== 'transfer' && (
            <div>
              <span className="block text-[11px] font-medium text-slate-500 dark:text-slate-400 mb-1.5">
                Residu Pembayaran
              </span>
              <div className="flex flex-wrap gap-2">
                {wallets.slice(0, 4).map((wallet) => (
                  <button
                    key={wallet.id}
                    type="button"
                    onClick={() => setWalletId(wallet.id)}
                    className={`h-9 px-3 rounded-full border text-xs font-semibold transition-colors ${
                      walletId === wallet.id
                        ? 'border-[#007AFF] bg-[#EDF5FF] text-[#007AFF]'
                        : 'border-[#E5E7EB] bg-white text-slate-600'
                    }`}
                  >
                    {wallet.name}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Date & Time fields */}
          <div className="grid grid-cols-2 gap-2.5">
            <label className="block">
              <span className="block text-[11px] font-medium text-slate-500 dark:text-slate-400 mb-1">
                Tanggal
              </span>
              <input
                type="date"
                value={date}
                onChange={(e) => setDate(e.target.value)}
                className="w-full h-10 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3 text-sm font-medium text-[#111827] dark:text-white focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
              />
            </label>
            <label className="block">
              <span className="block text-[11px] font-medium text-slate-500 dark:text-slate-400 mb-1">
                Waktu
              </span>
              <input
                type="time"
                value={time}
                onChange={(e) => setTime(e.target.value)}
                className="w-full h-10 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3 text-sm font-medium text-[#111827] dark:text-white tabular-nums focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
              />
            </label>
          </div>

          {/* Category */}
          {type !== 'transfer' && (
            <label className="block">
              <span className="block text-[11px] font-medium text-slate-500 dark:text-slate-400 mb-1.5">
                Kategori
              </span>
              <select
                value={categoryId}
                onChange={(e) => setCategoryId(e.target.value)}
                className="w-full h-10 rounded-xl bg-white border border-[#E5E7EB] px-3 text-sm font-medium text-[#111827] focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
              >
                {availableCategories.map((cat) => (
                  <option key={cat.id} value={cat.id}>{cat.name}</option>
                ))}
              </select>
            </label>
          )}

          {/* Note input */}
          <input
            type="text"
            value={note}
            onChange={(e) => setNote(e.target.value)}
            placeholder="Catatan atau deskripsi (opsional)"
            maxLength={80}
            className="w-full h-10 rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] border border-[#E5E7EB] dark:border-[#262b36] px-3.5 text-sm text-[#111827] dark:text-white placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
          />

          {error && (
            <p className="text-xs font-medium text-[#DC2626] dark:text-red-400 text-center">
              {error}
            </p>
          )}

          <button
            type="submit"
            className={`w-full h-11 rounded-xl text-white font-semibold text-sm transition-colors active:scale-[0.99] pb-safe ${accentBg}`}
          >
            {editingTransaction ? 'Simpan Perubahan' : 'Simpan Transaksi'}
          </button>
        </div>
      </form>
    </div>
  );
}
