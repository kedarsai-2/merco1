import { Component, type ReactNode, type ErrorInfo } from 'react'
import { RefreshCw, AlertTriangle } from 'lucide-react'

interface Props {
  children: ReactNode
  fallback?: ReactNode
}

interface State {
  hasError: boolean
  error?: Error
}

/**
 * ErrorBoundary — catches React errors and renders a graceful fallback.
 */
export class ErrorBoundary extends Component<Props, State> {
  constructor(props: Props) {
    super(props)
    this.state = { hasError: false }
  }

  static getDerivedStateFromError(error: Error): State {
    return { hasError: true, error }
  }

  componentDidCatch(error: Error, info: ErrorInfo) {
    console.error('[ErrorBoundary]', error, info.componentStack)
  }

  reset = () => {
    this.setState({ hasError: false, error: undefined })
  }

  render() {
    if (this.state.hasError) {
      if (this.props.fallback) return this.props.fallback
      return <DefaultErrorFallback error={this.state.error} onReset={this.reset} />
    }
    return this.props.children
  }
}

function DefaultErrorFallback({ onReset }: { error?: Error; onReset: () => void }) {
  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-6 bg-[#F7F6F3] p-6">
      <div className="max-w-md space-y-6 text-center">
        <div className="mx-auto flex size-16 items-center justify-center rounded-full bg-red-50">
          <AlertTriangle className="size-8 text-red-600" />
        </div>
        <div>
          <h1 className="text-2xl font-black text-[#1A1A18]">Something went wrong</h1>
          <p className="mt-2 text-sm text-[#6B6963]">
            An unexpected error occurred. Please refresh the page or try again.
          </p>
        </div>
        <button
          onClick={onReset}
          className="inline-flex items-center gap-2 rounded-2xl bg-[#2472C8] px-6 py-3 font-black text-white shadow-sm transition hover:bg-[#1a5fa8]"
        >
          <RefreshCw size={16} />
          Try again
        </button>
      </div>
    </div>
  )
}

export function LoadingSkeleton({ className = '', lines = 1, height = 'h-4' }: { className?: string; lines?: number; height?: string }) {
  return (
    <div className={`space-y-2 ${className}`}>
      {Array.from({ length: lines }).map((_, i) => (
        <div key={i} className={`skeleton ${height} w-full rounded-xl`} style={{ animationDelay: `${i * 80}ms` }} />
      ))}
    </div>
  )
}

export function MetricSkeleton() {
  return (
    <div className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
      <div className="skeleton mb-4 size-10 w-10 rounded-2xl" />
      <LoadingSkeleton height="h-3" />
      <LoadingSkeleton height="h-8" className="mt-2" />
      <LoadingSkeleton height="h-2" className="mt-2 w-2/3" />
    </div>
  )
}

export function TableSkeleton({ rows = 5, cols = 4 }: { rows?: number; cols?: number }) {
  return (
    <div className="overflow-hidden rounded-3xl border border-[#E4E2DC] bg-white shadow-sm">
      <div className="bg-[#F7F6F3] px-5 py-4">
        <div className="flex gap-4">
          {Array.from({ length: cols }).map((_, i) => (
            <div key={i} className="skeleton h-3 w-20 rounded" />
          ))}
        </div>
      </div>
      <div className="divide-y divide-[#E4E2DC] px-5 py-4">
        {Array.from({ length: rows }).map((_, rowIndex) => (
          <div key={rowIndex} className="flex gap-4 py-3">
            {Array.from({ length: cols }).map((_, colIndex) => (
              <div key={colIndex} className="skeleton h-4 w-24 rounded" style={{ width: `${60 + Math.random() * 40}%` }} />
            ))}
          </div>
        ))}
      </div>
    </div>
  )
}

export function NetworkError({ message = 'Failed to load data', onRetry }: { message?: string; onRetry?: () => void }) {
  return (
    <div className="flex flex-col items-center justify-center gap-4 rounded-3xl border border-red-200 bg-red-50 p-8 text-center">
      <AlertTriangle className="size-8 text-red-500" />
      <div>
        <p className="font-bold text-red-700">{message}</p>
        <p className="mt-1 text-sm text-red-500">Please check your connection and try again.</p>
      </div>
      {onRetry && (
        <button
          onClick={onRetry}
          className="inline-flex items-center gap-2 rounded-xl bg-red-600 px-4 py-2 font-bold text-white hover:bg-red-700"
        >
          <RefreshCw size={14} />
          Retry
        </button>
      )}
    </div>
  )
}
