import { Check, Pencil, Plus, Trash2, X } from 'lucide-react';
import { useState } from 'react';
import type { Category, IconKey } from '../types/finance';
import { CategoryIcon } from './IconBadge';

interface CategoryManagerProps {
  categories: Category[];
  onAddCategory: (cat: Omit<Category, 'id'>) => void;
  onUpdateCategory: (id: string, patch: Partial<Omit<Category, 'id'>>) => void;
  onDeleteCategory: (id: string) => void;
}

const ICON_CHOICES: IconKey[] = [
  'utensils',
  'car',
  'shopping-bag',
  'zap',
  'graduation-cap',
  'heart-pulse',
  'gamepad-2',
  'wifi',
  'home',
  'coffee',
  'plane',
  'briefcase',
  'store',
  'coins',
  'trending-up',
  'gift',
  'package',
  'more-horizontal',
];

const COLOR_CHOICES = [
  '#007AFF',
  '#16A34A',
  '#DC2626',
  '#334155',
  '#B45309',
  '#0F766E',
  '#64748B',
  '#2563EB',
];

export function CategoryManager({
  categories,
  onAddCategory,
  onUpdateCategory,
  onDeleteCategory,
}: CategoryManagerProps) {
  const [activeType, setActiveType] = useState<'expense' | 'income'>('expense');
  const [showForm, setShowForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [confirmDeleteId, setConfirmDeleteId] = useState<string | null>(null);

  const [name, setName] = useState('');
  const [icon, setIcon] = useState<IconKey>('package');
  const [color, setColor] = useState<string>('#007AFF');
  const [error, setError] = useState('');

  const filtered = categories.filter((c) => c.type === activeType);

  const resetForm = () => {
    setName('');
    setIcon(activeType === 'income' ? 'coins' : 'package');
    setColor(activeType === 'income' ? '#16A34A' : '#007AFF');
    setEditingId(null);
    setShowForm(false);
    setError('');
  };

  const startEdit = (cat: Category) => {
    setEditingId(cat.id);
    setName(cat.name);
    setIcon(cat.icon);
    setColor(cat.color);
    setShowForm(true);
    setConfirmDeleteId(null);
    setError('');
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = name.trim();
    if (!trimmed) {
      setError('Nama kategori wajib diisi.');
      return;
    }
    if (editingId) {
      onUpdateCategory(editingId, { name: trimmed, icon, color });
    } else {
      onAddCategory({ name: trimmed, type: activeType, icon, color });
    }
    resetForm();
  };

  return (
    <section className="bg-white dark:bg-[#161a22] rounded-2xl p-5 border border-[#E5E7EB] dark:border-[#262b36] space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h3 className="text-base font-semibold text-[#111827] dark:text-white tracking-tight">
            Kelola Kategori
          </h3>
          <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
            Tambah, ubah, atau hapus kategori sesuai kebutuhan.
          </p>
        </div>

        <button
          type="button"
          onClick={() => {
            if (showForm) {
              resetForm();
            } else {
              setEditingId(null);
              setName('');
              setIcon(activeType === 'income' ? 'coins' : 'package');
              setColor(activeType === 'income' ? '#16A34A' : '#007AFF');
              setShowForm(true);
              setConfirmDeleteId(null);
            }
          }}
          className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-[#007AFF] hover:bg-[#0066D6] text-white text-xs font-semibold transition-colors whitespace-nowrap shrink-0"
        >
          {showForm ? <X className="w-3.5 h-3.5" /> : <Plus className="w-3.5 h-3.5" />}
          <span>{showForm ? 'Tutup' : 'Kategori Baru'}</span>
        </button>
      </div>

      {/* Type Switch */}
      <div className="grid grid-cols-2 gap-1 p-1 rounded-xl bg-[#F3F4F6] dark:bg-[#0f1218]">
        {(
          [
            { id: 'expense', label: `Pengeluaran (${categories.filter((c) => c.type === 'expense').length})` },
            { id: 'income', label: `Pemasukan (${categories.filter((c) => c.type === 'income').length})` },
          ] as const
        ).map((tab) => (
          <button
            key={tab.id}
            type="button"
            onClick={() => {
              setActiveType(tab.id);
              resetForm();
              setConfirmDeleteId(null);
            }}
            className={`py-2 text-xs font-semibold rounded-lg transition-colors whitespace-nowrap ${
              activeType === tab.id
                ? 'bg-white dark:bg-[#232834] text-[#111827] dark:text-white border border-[#E5E7EB]/80 dark:border-[#2e3545]'
                : 'text-slate-500 dark:text-slate-400 hover:text-[#111827] dark:hover:text-white'
            }`}
          >
            {tab.label}
          </button>
        ))}
      </div>

      {/* Add / Edit Form */}
      {showForm && (
        <form
          onSubmit={handleSubmit}
          className="rounded-xl bg-[#F8F9FB] dark:bg-[#0f1218] p-4 border border-[#E5E7EB] dark:border-[#262b36] space-y-3"
        >
          <div className="text-xs font-semibold text-[#111827] dark:text-white">
            {editingId ? 'Ubah Kategori' : 'Tambah Kategori Baru'}
          </div>
          <input
            type="text"
            value={name}
            onChange={(e) => {
              setName(e.target.value);
              setError('');
            }}
            placeholder="Contoh: Donasi, Parkir, Bonus..."
            maxLength={28}
            className="w-full h-10 rounded-xl bg-white dark:bg-[#161a22] border border-[#E5E7EB] dark:border-[#262b36] px-3 text-sm text-[#111827] dark:text-white focus:outline-none focus:ring-2 focus:ring-[#007AFF]"
          />

          {/* Icon picker */}
          <div>
            <span className="block text-[11px] font-medium text-slate-500 dark:text-slate-400 mb-1.5">
              Ikon
            </span>
            <div className="flex flex-wrap gap-1.5">
              {ICON_CHOICES.map((k) => (
                <button
                  key={k}
                  type="button"
                  onClick={() => setIcon(k)}
                  aria-label={`Pilih ikon ${k}`}
                  className={`w-9 h-9 rounded-lg flex items-center justify-center border transition-colors ${
                    icon === k
                      ? 'bg-[#007AFF] text-white border-[#007AFF]'
                      : 'bg-white dark:bg-[#161a22] text-slate-600 dark:text-slate-300 border-[#E5E7EB] dark:border-[#262b36] hover:border-slate-400'
                  }`}
                >
                  <CategoryIcon name={k} className="w-4 h-4" />
                </button>
              ))}
            </div>
          </div>

          {/* Color picker */}
          <div>
            <span className="block text-[11px] font-medium text-slate-500 dark:text-slate-400 mb-1.5">
              Warna
            </span>
            <div className="flex flex-wrap gap-2">
              {COLOR_CHOICES.map((c) => (
                <button
                  key={c}
                  type="button"
                  onClick={() => setColor(c)}
                  aria-label={`Pilih warna ${c}`}
                  className="w-7 h-7 rounded-full flex items-center justify-center transition-transform active:scale-95"
                  style={{
                    backgroundColor: c,
                    boxShadow: color === c ? '0 0 0 2px #fff, 0 0 0 4px #007AFF' : 'none',
                  }}
                >
                  {color === c && <Check className="w-3.5 h-3.5 text-white" strokeWidth={2.8} />}
                </button>
              ))}
            </div>
          </div>

          {error && <p className="text-xs font-medium text-[#DC2626]">{error}</p>}

          <div className="flex items-center justify-end gap-2 pt-1">
            <button
              type="button"
              onClick={resetForm}
              className="px-3.5 py-2 rounded-lg text-xs font-semibold text-slate-600 dark:text-slate-300 hover:bg-slate-200/70 dark:hover:bg-[#232834]"
            >
              Batal
            </button>
            <button
              type="submit"
              className="px-4 py-2 rounded-lg bg-[#007AFF] hover:bg-[#0066D6] text-white text-xs font-semibold"
            >
              {editingId ? 'Simpan Perubahan' : 'Tambahkan'}
            </button>
          </div>
        </form>
      )}

      {/* List */}
      <div className="divide-y divide-[#F1F5F9] dark:divide-[#262b36]">
        {filtered.map((cat) => {
          const isConfirming = confirmDeleteId === cat.id;
          return (
            <div
              key={cat.id}
              className="flex items-center gap-3 py-2.5 first:pt-1 last:pb-0 min-h-[50px]"
            >
              <span
                className="w-9 h-9 rounded-full flex items-center justify-center shrink-0 border border-black/5"
                style={{
                  backgroundColor: `${cat.color}14`,
                  color: cat.color,
                }}
              >
                <CategoryIcon name={cat.icon} className="w-4 h-4" />
              </span>

              <span className="text-sm font-medium text-[#111827] dark:text-white truncate flex-1">
                {cat.name}
              </span>

              {isConfirming ? (
                <div className="flex items-center gap-1.5 shrink-0">
                  <button
                    type="button"
                    onClick={() => {
                      onDeleteCategory(cat.id);
                      setConfirmDeleteId(null);
                    }}
                    className="px-2.5 py-1.5 rounded-lg bg-[#DC2626] text-white text-xs font-semibold"
                  >
                    Hapus
                  </button>
                  <button
                    type="button"
                    onClick={() => setConfirmDeleteId(null)}
                    className="px-2.5 py-1.5 rounded-lg bg-[#F3F4F6] dark:bg-[#232834] text-slate-700 dark:text-slate-200 text-xs font-semibold"
                  >
                    Batal
                  </button>
                </div>
              ) : (
                <div className="flex items-center gap-1 shrink-0">
                  <button
                    type="button"
                    onClick={() => startEdit(cat)}
                    aria-label={`Ubah kategori ${cat.name}`}
                    className="w-9 h-9 rounded-lg flex items-center justify-center text-slate-400 hover:text-[#007AFF] hover:bg-[#007AFF]/10 transition-colors"
                  >
                    <Pencil className="w-4 h-4" />
                  </button>
                  {filtered.length > 1 && (
                    <button
                      type="button"
                      onClick={() => setConfirmDeleteId(cat.id)}
                      aria-label={`Hapus kategori ${cat.name}`}
                      className="w-9 h-9 rounded-lg flex items-center justify-center text-slate-400 hover:text-[#DC2626] hover:bg-[#DC2626]/10 transition-colors"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  )}
                </div>
              )}
            </div>
          );
        })}
      </div>
    </section>
  );
}
