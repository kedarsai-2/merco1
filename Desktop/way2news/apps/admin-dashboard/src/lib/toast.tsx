import { createContext, useContext, useState, useCallback, useEffect } from 'react'
import { X, CheckCircle2, AlertCircle, Info, AlertTriangle } from 'lucide-react'
import { clsx } from 'clsx'

type ToastType = 'success' | 'error' | 'info' | 'warning'

type Toast = {
  id: string
  type: ToastType
  message: string
  duration?: number
}

type ToastContextValue = {
  toast: (message: string, type?: ToastType, duration?: number) => void
  success: (message: string) => void
  error: (message: string) => void
  info: (message: string) => void
  warning: (message: string) => void
}

const ToastContext = createContext<ToastContextValue | null>(null)

let toastId = 0

const icons = {
  success: CheckCircle2,
  error: AlertCircle,
  info: Info,
  warning: AlertTriangle,
}

const styles: Record<ToastType, string> = {
  success: 'border-emerald-200 bg-emerald-50 text-emerald-800',
  error: 'border-red-200 bg-red-50 text-red-800',
  info: 'border-blue-200 bg-blue-50 text-blue-800',
  warning: 'border-amber-200 bg-amber-50 text-amber-800',
}

const iconStyles: Record<ToastType, string> = {
  success: 'text-emerald-600',
  error: 'text-red-600',
  info: 'text-blue-600',
  warning: 'text-amber-600',
}

/**
 * ToastProvider — mount once at the root of the app.
 * Provides a toast() function for global user feedback.
 *
 * @example
 * <ToastProvider>
 *   <App />
 * </ToastProvider>
 */
export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [toasts, setToasts] = useState<Toast[]>([])

  const remove = useCallback((id: string) => {
    setToasts((prev) => prev.filter((t) => t.id !== id))
  }, [])

  const add = useCallback((message: string, type: ToastType = 'info', duration = 4000) => {
    const id = `toast-${++toastId}`
    setToasts((prev) => [...prev, { id, message, type, duration }])
    if (duration > 0) {
      setTimeout(() => remove(id), duration)
    }
    return id
  }, [remove])

  return (
    <ToastContext.Provider value={{ toast: add, success: (m) => add(m, 'success'), error: (m) => add(m, 'error'), info: (m) => add(m, 'info'), warning: (m) => add(m, 'warning') }}>
      {children}
      <ToastContainer toasts={toasts} remove={remove} />
    </ToastContext.Provider>
  )
}

export function useToast(): ToastContextValue {
  const ctx = useContext(ToastContext)
  if (!ctx) throw new Error('useToast must be used within a ToastProvider')
  return ctx
}

function ToastContainer({ toasts, remove }: { toasts: Toast[]; remove: (id: string) => void }) {
  useEffect(() => {
    if (toasts.length === 0) return
    const last = toasts[toasts.length - 1]
    const announce = () => {
      const el = document.getElementById(`toast-${last.id}`)
      el?.setAttribute('aria-live', 'polite')
    }
    const timer = setTimeout(announce, 50)
    return () => clearTimeout(timer)
  }, [toasts])

  if (toasts.length === 0) return null

  return (
    <div
      className="fixed bottom-4 right-4 z-[100] flex flex-col gap-2"
      aria-live="polite"
      aria-atomic="true"
    >
      {toasts.map((toast) => (
        <div
          key={toast.id}
          id={`toast-${toast.id}`}
          role="alert"
          aria-live="assertive"
          className={clsx(
            'flex w-80 items-start gap-3 rounded-xl border p-4 shadow-lg',
            'animate-toast-in',
            styles[toast.type],
          )}
        >
          {(() => {
            const Icon = icons[toast.type]
            return <Icon size={18} className={clsx('mt-0.5 shrink-0', iconStyles[toast.type])} />
          })()}
          <p className="flex-1 text-sm font-semibold">{toast.message}</p>
          <button
            onClick={() => remove(toast.id)}
            aria-label="Dismiss notification"
            className="-mr-1 -mt-1 shrink-0 rounded-lg p-1 transition hover:bg-black/5"
          >
            <X size={14} />
          </button>
        </div>
      ))}
      <style>{`
        @keyframes toast-in {
          from { opacity: 0; transform: translateY(8px) scale(0.96); }
          to   { opacity: 1; transform: translateY(0) scale(1); }
        }
        .animate-toast-in {
          animation: toast-in 200ms ease-out;
        }
      `}</style>
    </div>
  )
}
