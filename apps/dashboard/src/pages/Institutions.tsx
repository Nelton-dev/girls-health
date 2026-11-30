import { institutions } from '../data/demo'
import { MapPin, ShieldAlert } from 'lucide-react'

export default function Institutions() {
  return (
    <div className="space-y-6">
      <header>
        <h1 className="text-2xl font-bold text-ink">Instituições</h1>
        <p className="text-sm text-ink-muted">Acompanhamento das escolas — estatísticas anónimas</p>
      </header>

      <div className="grid grid-cols-3 gap-4">
        {institutions.slice(0, 3).map((i) => (
          <div key={i.nome} className="rounded-3xl bg-surface p-5 shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)]">
            <div className="flex items-start justify-between">
              <span className="rounded-full bg-secondary/25 px-3 py-1 text-xs font-bold text-ink">
                {i.tipo}
              </span>
              <span className="text-2xl font-bold text-primary-strong">
                {i.utilizadoras >= 10 ? i.utilizadoras : '—'}
              </span>
            </div>
            <h2 className="mt-3 text-sm font-bold text-ink">{i.nome}</h2>
            <p className="mt-1 flex items-center gap-1 text-xs text-ink-muted">
              <MapPin size={12} /> {i.provincia}
            </p>
            <p className="mt-2 text-xs text-ink-muted">
              Temas: {i.temas ?? <span className="text-primary-strong">suprimido (k&lt;10)</span>}
            </p>
          </div>
        ))}
      </div>

      <div className="overflow-hidden rounded-3xl bg-surface shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)]">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-ink/5 text-left text-xs font-semibold text-ink-muted">
              <th className="p-4">Instituição</th>
              <th className="p-4">Tipo</th>
              <th className="p-4">Província</th>
              <th className="p-4 text-right">Utilizadoras</th>
              <th className="p-4">Temas frequentes</th>
            </tr>
          </thead>
          <tbody>
            {institutions.map((i) => (
              <tr key={i.nome} className="border-b border-ink/5 last:border-0 hover:bg-canvas">
                <td className="p-4 font-semibold text-ink">{i.nome}</td>
                <td className="p-4 text-ink-muted">{i.tipo}</td>
                <td className="p-4 text-ink-muted">{i.provincia}</td>
                <td className="p-4 text-right font-bold text-ink">
                  {i.utilizadoras >= 10 ? i.utilizadoras : '—'}
                </td>
                <td className="p-4 text-ink-muted">
                  {i.temas ?? <span className="text-primary-strong">suprimido</span>}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <div className="flex items-start gap-3 rounded-3xl bg-primary/25 p-5">
        <ShieldAlert size={18} className="mt-0.5 shrink-0 text-primary-strong" />
        <p className="text-xs leading-relaxed text-ink">
          <strong>Protecção de grupos pequenos:</strong> grupos com menos de 10 utilizadoras
          aparecem suprimidos (—) para impedir identificação indirecta (ADR-006).
          Este dashboard não tem, e nunca terá, acesso a registos individuais
          de ciclo, diário ou sintomas (ADR-007).
        </p>
      </div>
    </div>
  )
}
