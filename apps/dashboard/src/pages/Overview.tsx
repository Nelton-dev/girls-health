import { kpis, weeklyUsage, topTopics } from '../data/demo'
import { Area, AreaChart, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'

const tone: Record<string, string> = {
  primary: 'bg-primary/30',
  secondary: 'bg-secondary/25',
  tertiary: 'bg-tertiary/30',
  accent: 'bg-accent/40',
}

export default function Overview() {
  return (
    <div className="space-y-5 sm:space-y-6">
      <header>
        <h1 className="text-xl font-bold text-ink sm:text-2xl">Visão geral</h1>
        <p className="text-xs text-ink-muted sm:text-sm">
          Estatísticas agregadas e anónimas das instituições
        </p>
      </header>

      <div className="grid grid-cols-2 gap-3 sm:gap-4 xl:grid-cols-4">
        {kpis.map((k) => (
          <div key={k.label} className={`rounded-2xl p-4 sm:rounded-3xl sm:p-5 ${tone[k.tone]}`}>
            <p className="text-[11px] font-semibold leading-tight text-ink-muted sm:text-xs">
              {k.label}
            </p>
            <p className="mt-1.5 text-2xl font-bold text-ink sm:mt-2 sm:text-3xl">{k.value}</p>
            <p className="mt-1 text-[10px] font-semibold text-primary-strong sm:text-xs">
              {k.delta} esta semana
            </p>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-5">
        <section className="rounded-2xl bg-surface p-4 shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)] sm:rounded-3xl sm:p-5 lg:col-span-3">
          <h2 className="mb-4 text-sm font-bold text-ink">
            Uso semanal (visitas únicas arredondadas)
          </h2>
          <ResponsiveContainer width="100%" height={220}>
            <AreaChart data={weeklyUsage} margin={{ left: -16, right: 4 }}>
              <defs>
                <linearGradient id="g" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#E27396" stopOpacity={0.5} />
                  <stop offset="100%" stopColor="#E27396" stopOpacity={0.05} />
                </linearGradient>
              </defs>
              <XAxis
                dataKey="dia"
                tick={{ fontSize: 11, fill: '#6B5E78' }}
                axisLine={false}
                tickLine={false}
              />
              <YAxis
                tick={{ fontSize: 11, fill: '#6B5E78' }}
                axisLine={false}
                tickLine={false}
                width={36}
              />
              <Tooltip
                contentStyle={{ borderRadius: 16, border: '1px solid #F5A6C8', fontSize: 12 }}
                formatter={(v) => [`~${Math.round(Number(v) / 5) * 5}`, 'visitas']}
              />
              <Area
                type="monotone"
                dataKey="visitas"
                stroke="#E27396"
                strokeWidth={3}
                fill="url(#g)"
              />
            </AreaChart>
          </ResponsiveContainer>
        </section>

        <section className="rounded-2xl bg-surface p-4 shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)] sm:rounded-3xl sm:p-5 lg:col-span-2">
          <h2 className="mb-4 text-sm font-bold text-ink">Temas mais consultados</h2>
          <ul className="space-y-3">
            {topTopics.map((t) => (
              <li key={t.tema}>
                <div className="flex justify-between gap-3 text-xs font-semibold text-ink">
                  <span>{t.tema}</span>
                  <span className="shrink-0 text-ink-muted">{t.contagem ?? '—'}</span>
                </div>
                <div className="mt-1 h-2 overflow-hidden rounded-full bg-surface-soft">
                  <div
                    className="h-full rounded-full bg-secondary"
                    style={{ width: t.contagem ? `${(t.contagem / 340) * 100}%` : '0%' }}
                  />
                </div>
              </li>
            ))}
          </ul>
          <p className="mt-4 text-xs text-ink-muted">Valores &lt;10 suprimidos (k=10, ADR-006).</p>
        </section>
      </div>
    </div>
  )
}
