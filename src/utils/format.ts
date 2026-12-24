import type { CurrencyCode, PeriodMode, Transaction } from '../types/finance';

export const CURRENCY_META: Record<
  CurrencyCode,
  { symbol: string; locale: string; decimals: number; label: string }
> = {
  IDR: { symbol: 'Rp', locale: 'id-ID', decimals: 0, label: 'Rupiah (IDR)' },
  USD: { symbol: '$', locale: 'en-US', decimals: 2, label: 'US Dollar (USD)' },
  EUR: { symbol: '€', locale: 'de-DE', decimals: 2, label: 'Euro (EUR)' },
  SGD: { symbol: 'S$', locale: 'en-SG', decimals: 2, label: 'Singapore Dollar (SGD)' },
};

export function formatCurrency(
  amount: number,
  currency: CurrencyCode = 'IDR',
  compact = false
): string {
  const meta = CURRENCY_META[currency];
  const abs = Math.abs(amount);
  const sign = amount < 0 ? '-' : '';

  if (compact && currency === 'IDR') {
    if (abs >= 1_000_000_000) {
      return `${sign}Rp ${(abs / 1_000_000_000).toFixed(1).replace(/\.0$/, '')}M`;
    }
    if (abs >= 1_000_000) {
      return `${sign}Rp ${(abs / 1_000_000).toFixed(1).replace(/\.0$/, '')}jt`;
    }
    if (abs >= 1_000) {
      return `${sign}Rp ${Math.round(abs / 1_000)}rb`;
    }
  }

  if (compact && currency !== 'IDR') {
    if (abs >= 1_000_000) {
      return `${sign}${meta.symbol}${(abs / 1_000_000).toFixed(1).replace(/\.0$/, '')}M`;
    }
    if (abs >= 1_000) {
      return `${sign}${meta.symbol}${(abs / 1_000).toFixed(1).replace(/\.0$/, '')}k`;
    }
  }

  const formatted = new Intl.NumberFormat(meta.locale, {
    minimumFractionDigits: meta.decimals,
    maximumFractionDigits: meta.decimals,
  }).format(abs);

  return currency === 'IDR' ? `${sign}Rp ${formatted}` : `${sign}${meta.symbol}${formatted}`;
}

export function getTodayISO(): string {
  const d = new Date();
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function parseISODate(iso: string): Date {
  const [y, m, d] = iso.split('-').map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

const MONTH_NAMES_ID = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const SHORT_MONTHS_ID = [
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

export function formatDateHeader(iso: string): string {
  const today = getTodayISO();
  const yDate = new Date();
  yDate.setDate(yDate.getDate() - 1);
  const yesterday = `${yDate.getFullYear()}-${String(yDate.getMonth() + 1).padStart(2, '0')}-${String(yDate.getDate()).padStart(2, '0')}`;

  if (iso === today) return 'Hari Ini';
  if (iso === yesterday) return 'Kemarin';

  const d = parseISODate(iso);
  return `${d.getDate()} ${MONTH_NAMES_ID[d.getMonth()]} ${d.getFullYear()}`;
}

export function formatShortDate(iso: string): string {
  const d = parseISODate(iso);
  return `${d.getDate()} ${SHORT_MONTHS_ID[d.getMonth()]}`;
}

export function getPeriodRange(
  mode: PeriodMode,
  anchor: Date
): { start: Date | null; end: Date | null; label: string } {
  const y = anchor.getFullYear();
  const m = anchor.getMonth();
  const day = anchor.getDate();

  if (mode === 'all') {
    return { start: null, end: null, label: 'Semua Waktu' };
  }

  if (mode === 'day') {
    const start = new Date(y, m, day, 0, 0, 0, 0);
    const end = new Date(y, m, day, 23, 59, 59, 999);
    const today = new Date();
    const isToday =
      start.getFullYear() === today.getFullYear() &&
      start.getMonth() === today.getMonth() &&
      start.getDate() === today.getDate();
    return {
      start,
      end,
      label: isToday
        ? `Hari Ini, ${day} ${SHORT_MONTHS_ID[m]}`
        : `${day} ${MONTH_NAMES_ID[m]} ${y}`,
    };
  }

  if (mode === 'week') {
    const weekday = anchor.getDay();
    const diffToMon = weekday === 0 ? -6 : 1 - weekday;
    const start = new Date(y, m, day + diffToMon, 0, 0, 0, 0);
    const end = new Date(start.getFullYear(), start.getMonth(), start.getDate() + 6, 23, 59, 59, 999);
    const label = `${start.getDate()} ${SHORT_MONTHS_ID[start.getMonth()]} – ${end.getDate()} ${SHORT_MONTHS_ID[end.getMonth()]}`;
    return { start, end, label };
  }

  if (mode === 'month') {
    const start = new Date(y, m, 1, 0, 0, 0, 0);
    const end = new Date(y, m + 1, 0, 23, 59, 59, 999);
    return { start, end, label: `${MONTH_NAMES_ID[m]} ${y}` };
  }

  // year
  const start = new Date(y, 0, 1, 0, 0, 0, 0);
  const end = new Date(y, 11, 31, 23, 59, 59, 999);
  return { start, end, label: `${y}` };
}

export function shiftPeriodAnchor(mode: PeriodMode, anchor: Date, delta: number): Date {
  const next = new Date(anchor);
  if (mode === 'day') next.setDate(next.getDate() + delta);
  else if (mode === 'week') next.setDate(next.getDate() + delta * 7);
  else if (mode === 'month') next.setMonth(next.getMonth() + delta);
  else if (mode === 'year') next.setFullYear(next.getFullYear() + delta);
  return next;
}

export function filterTransactionsByPeriod(
  transactions: Transaction[],
  mode: PeriodMode,
  anchor: Date
): Transaction[] {
  const { start, end } = getPeriodRange(mode, anchor);
  if (!start || !end) return transactions;
  return transactions.filter((tx) => {
    const d = parseISODate(tx.date);
    return d >= start && d <= end;
  });
}

export function getCurrentTimeHHMM(): string {
  const d = new Date();
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

export function exportTransactionsCSV(
  transactions: Transaction[],
  getCategoryName: (id: string) => string,
  getWalletName: (id: string) => string
): void {
  const header = [
    'Tanggal',
    'Waktu',
    'Tipe',
    'Kategori',
    'Dompet',
    'Tujuan Transfer',
    'Nominal',
    'Catatan',
  ];
  const rows = transactions.map((tx) => [
    tx.date,
    tx.time || '00:00',
    tx.type === 'expense' ? 'Pengeluaran' : tx.type === 'income' ? 'Pemasukan' : 'Transfer',
    tx.type === 'transfer' ? 'Transfer' : getCategoryName(tx.categoryId),
    getWalletName(tx.walletId),
    tx.toWalletId ? getWalletName(tx.toWalletId) : '',
    String(tx.amount),
    `"${(tx.note || '').replace(/"/g, '""')}"`,
  ]);
  const csv = [header.join(','), ...rows.map((r) => r.join(','))].join('\n');
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `monefy-widdcally-${getTodayISO()}.csv`;
  a.click();
  URL.revokeObjectURL(url);
}
