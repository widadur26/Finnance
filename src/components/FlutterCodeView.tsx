import { Check, Copy, Download, FileCode2 } from 'lucide-react';
import { useState } from 'react';
import { FLUTTER_FILES, type FlutterSourceFile } from '../data/flutterSource';

export function FlutterCodeView() {
  const [selectedPath, setSelectedPath] = useState<string>(FLUTTER_FILES[1].path);
  const [copiedPath, setCopiedPath] = useState<string | null>(null);

  const activeFile: FlutterSourceFile =
    FLUTTER_FILES.find((f) => f.path === selectedPath) || FLUTTER_FILES[0];

  const handleCopy = async (file: FlutterSourceFile) => {
    try {
      await navigator.clipboard.writeText(file.content);
      setCopiedPath(file.path);
      window.setTimeout(() => setCopiedPath(null), 1800);
    } catch {
      // Fallback ignored in restricted clipboard contexts
    }
  };

  const handleDownload = (file: FlutterSourceFile) => {
    const blob = new Blob([file.content], { type: 'text/plain;charset=utf-8' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = file.path.split('/').pop() || file.label;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-5 animate-fade-in">
      <div className="bg-white dark:bg-[#161a22] rounded-3xl p-5 border border-slate-200/70 dark:border-[#262b36]">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <div>
            <h2 className="text-lg font-bold text-slate-900 dark:text-white tracking-tight">
              Kode Sumber Flutter / Dart (iOS)
            </h2>
            <p className="text-sm text-slate-500 dark:text-slate-400 mt-1 max-w-2xl">
              Pratinjau di tab lain berjalan di web agar langsung bisa dicoba. Gunakan berkas Flutter/Dart di bawah untuk membangun aplikasi iOS asli di macOS dan Xcode.
            </p>
          </div>
          <div className="text-xs font-medium text-slate-500 dark:text-slate-400 whitespace-nowrap tabular-nums">
            {FLUTTER_FILES.length} berkas siap pakai
          </div>
        </div>
      </div>

      <div className="grid lg:grid-cols-[260px_1fr] gap-5 items-start">
        {/* File navigator */}
        <aside className="bg-white dark:bg-[#161a22] rounded-3xl p-3 border border-slate-200/70 dark:border-[#262b36]">
          <div className="px-2.5 pt-1 pb-2 text-xs font-semibold text-slate-500 dark:text-slate-400">
            Struktur Proyek
          </div>
          <div className="flex lg:flex-col gap-1 overflow-x-auto no-scrollbar">
            {FLUTTER_FILES.map((file) => {
              const active = file.path === activeFile.path;
              return (
                <button
                  key={file.path}
                  type="button"
                  onClick={() => setSelectedPath(file.path)}
                  className={`flex items-center gap-2.5 px-3 py-2.5 rounded-xl text-left text-xs font-medium transition-colors whitespace-nowrap shrink-0 lg:w-full ${
                    active
                      ? 'bg-slate-900 dark:bg-white text-white dark:text-slate-900'
                      : 'text-slate-700 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-[#232834]'
                  }`}
                >
                  <FileCode2 className="w-4 h-4 shrink-0 opacity-80" />
                  <span className="truncate">{file.label}</span>
                </button>
              );
            })}
          </div>
        </aside>

        {/* Code viewer */}
        <section className="bg-white dark:bg-[#161a22] rounded-3xl border border-slate-200/70 dark:border-[#262b36] overflow-hidden min-w-0">
          <div className="flex items-center justify-between gap-3 px-4 sm:px-5 py-3 border-b border-slate-100 dark:border-[#262b36]">
            <div className="text-xs font-mono font-medium text-slate-700 dark:text-slate-300 truncate">
              {activeFile.path}
            </div>
            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={() => handleCopy(activeFile)}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-slate-100 dark:bg-[#232834] hover:bg-slate-200/80 dark:hover:bg-[#2d3342] text-xs font-semibold text-slate-800 dark:text-slate-100 transition-colors whitespace-nowrap"
              >
                {copiedPath === activeFile.path ? (
                  <>
                    <Check className="w-3.5 h-3.5 text-emerald-600" />
                    <span>Disalin</span>
                  </>
                ) : (
                  <>
                    <Copy className="w-3.5 h-3.5" />
                    <span>Salin</span>
                  </>
                )}
              </button>
              <button
                type="button"
                onClick={() => handleDownload(activeFile)}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-[#0A84FF] hover:bg-blue-600 text-xs font-semibold text-white transition-colors whitespace-nowrap"
              >
                <Download className="w-3.5 h-3.5" />
                <span>Unduh</span>
              </button>
            </div>
          </div>

          <pre className="p-4 sm:p-5 overflow-x-auto text-[12px] sm:text-[13px] leading-relaxed font-mono text-slate-800 dark:text-slate-200 bg-slate-50/70 dark:bg-[#0f1218] max-h-[620px]">
            <code>{activeFile.content}</code>
          </pre>
        </section>
      </div>
    </div>
  );
}
