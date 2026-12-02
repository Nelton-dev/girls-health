import { weeklyUsage, topTopics } from '../data/demo'
import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts'

export default function Reports() {
  return (
    <div className="space-y-5 sm:space-y-6">
      <header>
        <h1 className="text-xl font-bold text-ink sm:text-2xl">Relatórios</h1>
        <p className="text-xs text-ink-muted sm:text-sm">
          Agregados por escola e período — sem dados individuais
        </p>
      </header>

      <div className="grid grid-cols-1 gap-4 lg:grid-cols-2">
        <section className="rounded-2xl bg-surface p-4 shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)] sm:rounded-3xl sm:p-5">
          <h2 className="mb-4 text-sm font-bold text-ink">Distribuição semanal</h2>
          <ResponsiveContainer width="100%" height={240}>
            <BarChart data={weeklyUsage} margin={{ left: -16, right: 4 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="#FFF0F6" />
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
                cursor={{ fill: '#FFF0F6' }}
                contentStyle={{ borderRadius: 16, border: '1px solid #F5A6C8', fontSize: 12 }}
                formatter={(v) => [`~${Math.round(Number(v) / 5) * 5}`, 'visitas']}
              />
              <Bar dataKey="visitas" fill="#A78BFA" radius={[8, 8, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </section>

        <section className="rounded-2xl bg-surface p-4 shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)] sm:rounded-3xl sm:p-5">
          <h2 className="mb-4 text-sm font-bold text-ink">Interesse por tema</h2>
          <ResponsiveContainer width="100%" height={240}>
            <BarChart
              data={topTopics.filter((t) => t.contagem !== null)}
              layout="vertical"
              margin={{ left: 0, right: 8 }}
            >
              <CartesianGrid strokeDasharray="3 3" stroke="#FFF0F6" />
              <XAxis
                type="number"
                tick={{ fontSize: 11, fill: '#6B5E78' }}
                axisLine={false}
                tickLine={false}
              />
              <YAxis
                type="category"
                dataKey="tema"
                tick={{ fontSize: 10, fill: '#6B5E78' }}
                axisLine={false}
                tickLine={false}
                width={92}
              />
              <Tooltip
                cursor={{ fill: '#FFF0F6' }}
                contentStyle={{ borderRadius: 16, border: '1px solid #80D8C3', fontSize: 12 }}
              />
              <Bar dataKey="contagem" radius={[0, 8, 8, 0]}>
                {topTopics
                  .filter((t) => t.contagem !== null)
                  .map((_, i) => (
                    <Cell key={i} fill={i % 2 ? '#80D8C3' : '#E27396'} />
                  ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
          <p className="mt-2 text-xs text-ink-muted">Puberdade suprimido (&lt;10).</p>
        </section>
      </div>

      <section className="rounded-2xl bg-accent/20 p-4 sm:rounded-3xl sm:p-5">
        <h2 className="text-sm font-bold text-ink">Nota metodológica</h2>
        <p className="mt-1 text-xs leading-relaxed text-ink-muted">
          Todos os valores são agregados, arredondados e sujeitos ao limiar k=10. Nenhuma consulta
          permite identificar uma utilizadora individual (ADR-006-anonimizacao.md). Exportações
          herdam as mesmas supressões.
        </p>
      </section>
    </div>
  )
}
