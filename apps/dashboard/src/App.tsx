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
  { to: '/', label: 'Visão geral', icon: LayoutDashboard },
  { to: '/relatorios', label: 'Relatórios', icon: BarChart3 },
  { to: '/conteudos', label: 'Conteúdos', icon: BookOpen },
  { to: '/instituicoes', label: 'Instituições', icon: Building2 },
]

export default function App() {
  const location = useLocation()
  return (
    <div className="flex min-h-screen">
      <aside className="fixed inset-y-0 left-0 w-60 border-r border-ink/5 bg-surface p-5">
        <div className="mb-8 flex items-center gap-2.5">
          <span className="flex h-9 w-9 items-center justify-center rounded-full bg-primary text-lg">
            💗
          </span>
          <div>
            <p className="text-xs font-semibold text-primary-strong">Girls Health</p>
            <p className="text-sm font-bold text-ink">Dashboard</p>
          </div>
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
        <p className="absolute bottom-5 left-5 right-5 rounded-2xl bg-accent/30 p-3 text-xs font-medium text-ink">
          {isDemo ? 'Dados de demonstração — em produção, agregados anónimos (k=10).' : ''}
        </p>
      </aside>

      <main className="ml-60 flex-1 p-8">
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
    </div>
  )
}
