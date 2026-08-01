import { createContext, useContext, useEffect, useState } from 'react'
import { env } from './env'
import { Moon, Sun } from 'lucide-react'

interface ThemeContextType {
  theme: 'light' | 'dark' | 'high-contrast'
  setTheme: (theme: 'light' | 'dark' | 'high-contrast') => void
  toggleTheme: () => void
}

const ThemeContext = createContext<ThemeContextType | null>(null)

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [theme, setTheme] = useState<'light' | 'dark' | 'high-contrast'>(() => {
    // Check system preference on mount
    if (!window.matchMedia) return 'light'
    if (!env.VITE_FEATURE_DARK_MODE) return 'light'

    const stored = localStorage.getItem('theme') as 'light' | 'dark' | 'high-contrast' | null
    if (stored) return stored

    if (window.matchMedia('(prefers-color-scheme: dark)').matches) return 'dark'
    return 'light'
  })

  const applyTheme = (theme: 'light' | 'dark' | 'high-contrast') => {
    const root = document.documentElement
    root.classList.remove('light', 'dark', 'high-contrast')
    root.classList.add(theme)
    localStorage.setItem('theme', theme)

    // Update meta theme-color for mobile browsers
    const meta = document.querySelector('meta[name="theme-color"]')
    if (meta) {
      meta.setAttribute('content', theme === 'dark' ? '#0f172a' : theme === 'high-contrast' ? '#000000' : '#ffffff')
    }
  }

  useEffect(() => {
    applyTheme(theme)

    // Listen for system changes
    const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)')
    const handleChange = () => {
      const stored = localStorage.getItem('theme')
      if (!stored && theme !== 'high-contrast') {
        setTheme(mediaQuery.matches ? 'dark' : 'light')
      }
    }
    mediaQuery.addEventListener('change', handleChange)
    return () => mediaQuery.removeEventListener('change', handleChange)
  }, [theme])

  const setThemeAndNotify = (newTheme: 'light' | 'dark' | 'high-contrast') => {
    setTheme(newTheme)
    // Send analytics event if enabled
    if (env.VITE_FEATURE_ANALYTICS) {
      console.log('[Analytics] Theme change:', newTheme)
    }
  }

  const toggleTheme = () => {
    if (theme === 'light') setThemeAndNotify('dark')
    else if (theme === 'dark') setThemeAndNotify('high-contrast')
    else setThemeAndNotify('light')
  }

  return (
    <ThemeContext.Provider value={{ theme, setTheme: setThemeAndNotify, toggleTheme }}>
      {children}
    </ThemeContext.Provider>
  )
}

export function useTheme(): ThemeContextType {
  const ctx = useContext(ThemeContext)
  if (!ctx) throw new Error('useTheme must be used within a ThemeProvider')
  return ctx
}

// Theme utility components
export function ThemeToggle() {
  const { theme, toggleTheme } = useTheme()

  return (
    <button
      onClick={toggleTheme}
      aria-label="Toggle theme"
      className="rounded-2xl border border-[#E4E2DC] bg-white p-3 text-[#6B6963] shadow-sm hover:bg-[#F7F6F3] hover:text-[#1A1A18]"
    >
      {theme === 'light' ? <Moon size={18} /> : <Sun size={18} />}
    </button>
  )
}
