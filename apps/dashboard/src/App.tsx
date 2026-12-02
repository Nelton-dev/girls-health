import { NavLink, Route, Routes, useLocation } from 'react-router-dom'
import { AnimatePresence, motion } from 'motion/react'
import {
  BarChart3,
  BookOpen,
  Building2,
  LayoutDashboard,
} from 'lucide-react'
import Overview from './pages/Overview'
import Reports from './pages/Reports'
import Content from './pages/Content'
import Institutions from './pages/Institutions'
import { isDemo } from './data/demo'

const nav = [
  { to: '/', label: 'Visão geral', short: 'Visão', icon: LayoutDashboard },
  { to: '/relatorios', label: 'Relatórios', short: 'Relatórios', icon: BarChart3 },
  { to: '/conteudos', label: 'Conteúdos', short: 'Conteúdos', icon: BookOpen },
  { to: '/instituicoes', label: 'Instituições', short: 'Escolas', icon: Building2 },
]

function Brand({ variant = 'full' }: { variant?: 'full' | 'compact' }) {
  if (variant === 'compact') {
    return (
      <div className="flex items-center gap-2.5">
        <img
          src="/brand/girls-health-app-icon-approved-1024.png"
          alt="Girls Health"
          className="h-10 w-10"
        />
        <div>
          <p className="text-xs font-semibold text-primary-strong">Girls Health</p>
          <p className="text-sm font-bold text-ink">Dashboard</p>
        </div>
      </div>
    )
  }

  return (
    <div>
      <img
        src="/brand/girls-health-logo-approved.png"
        alt="Girls Health — Cuida de ti. Vive melhor."
        className="w-[180px] max-w-full"
      />
      <p className="mt-1 text-[10px] font-bold uppercase tracking-wider text-ink-muted">
        Dashboard institucional
      </p>
    </div>
  )
}

export default function App() {
  const location = useLocation()
  return (
    <div className="min-h-screen">
      {/* Sidebar — desktop */}
      <aside className="fixed inset-y-0 left-0 hidden w-60 flex-col border-r border-ink/5 bg-surface p-5 lg:flex">
        <div className="mb-8">
          <Brand />
        </div>
        <nav className="space-y-1">
          {nav.map(({ to, label, icon: Icon }) => (
            <NavLink
              key={to}
              to={to}
              end={to === '/'}
              className={({ isActive }) =>
                `flex items-center gap-3 rounded-full px-4 py-2.5 text-sm font-semibold transition-colors ${
                  isActive
                    ? 'bg-primary/30 text-ink'
                    : 'text-ink-muted hover:bg-surface-soft hover:text-ink'
                }`
              }
            >
              <Icon size={18} />
              {label}
            </NavLink>
          ))}
        </nav>
        <p className="mt-auto rounded-2xl bg-accent/30 p-3 text-xs font-medium text-ink">
          {isDemo ? 'Dados de demonstração — em produção, agregados anónimos (k=10).' : ''}
        </p>
      </aside>

      {/* Header — mobile */}
      <header className="sticky top-0 z-30 flex items-center justify-between border-b border-ink/5 bg-canvas/90 px-4 py-3 backdrop-blur lg:hidden">
        <Brand variant="compact" />
        {isDemo && (
          <span className="rounded-full bg-accent/40 px-2.5 py-1 text-[10px] font-bold text-ink">
            Demo
          </span>
        )}
      </header>

      <main className="min-w-0 px-4 pb-28 pt-4 sm:px-6 lg:ml-60 lg:p-8">
        <AnimatePresence mode="wait">
          <motion.div
            key={location.pathname}
            initial={{ opacity: 0, y: 8 }}
            animate={{ opacity: 1, y: 0 }}
            exit={{ opacity: 0, y: -8 }}
            transition={{ duration: 0.2 }}
          >
            <Routes location={location}>
              <Route path="/" element={<Overview />} />
              <Route path="/relatorios" element={<Reports />} />
              <Route path="/conteudos" element={<Content />} />
              <Route path="/instituicoes" element={<Institutions />} />
            </Routes>
          </motion.div>
        </AnimatePresence>
      </main>

      {/* Bottom navigation — mobile */}
      <nav className="fixed inset-x-0 bottom-0 z-30 grid grid-cols-4 border-t border-ink/5 bg-surface/95 pb-[env(safe-area-inset-bottom)] backdrop-blur lg:hidden">
        {nav.map(({ to, short, icon: Icon }) => (
          <NavLink
            key={to}
            to={to}
            end={to === '/'}
            className={({ isActive }) =>
              `flex flex-col items-center gap-1 px-1 pb-2 pt-2.5 text-[10px] font-semibold transition-colors ${
                isActive ? 'text-primary-strong' : 'text-ink-muted'
              }`
            }
          >
            {({ isActive }) => (
              <>
                <span
                  className={`flex h-8 w-12 items-center justify-center rounded-full transition-colors ${
                    isActive ? 'bg-primary/30' : ''
                  }`}
                >
                  <Icon size={18} />
                </span>
                {short}
              </>
            )}
          </NavLink>
        ))}
      </nav>
    </div>
  )
}
