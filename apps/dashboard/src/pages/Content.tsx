import { contents, statusLabel, type ContentStatus } from '../data/demo'
import { CheckCircle2, Clock, FilePen, FileText } from 'lucide-react'

const badge: Record<ContentStatus, string> = {
  draft: 'bg-ink/10 text-ink-muted',
  in_review: 'bg-accent/50 text-ink',
  approved: 'bg-tertiary/40 text-ink',
  published: 'bg-secondary/25 text-ink',
}

const icons: Record<ContentStatus, typeof FileText> = {
  draft: FileText,
  in_review: Clock,
  approved: FilePen,
  published: CheckCircle2,
}

type ContentItem = (typeof contents)[number]

function ContentCard({ c }: { c: ContentItem }) {
  const Icon = icons[c.estado]
  return (
    <div className="rounded-2xl bg-surface p-4 shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)]">
      <div className="flex items-start justify-between gap-3">
        <h2 className="text-sm font-bold leading-snug text-ink">{c.titulo}</h2>
        <span
          className={`inline-flex shrink-0 items-center gap-1 rounded-full px-2.5 py-1 text-[10px] font-bold ${badge[c.estado]}`}
        >
          <Icon size={11} />
          {statusLabel[c.estado]}
        </span>
      </div>
      <p className="mt-1 text-xs text-ink-muted">
        {c.categoria} · {c.minutos} min
      </p>
      <p className="mt-2 text-xs text-ink-muted">
        Revisão:{' '}
        {c.revisado ?? (
          <span className="text-primary-strong">obrigatória antes de publicar</span>
        )}
      </p>
    </div>
  )
}

export default function Content() {
  return (
    <div className="space-y-5 sm:space-y-6">
      <header>
        <h1 className="text-xl font-bold text-ink sm:text-2xl">Gestão de conteúdos</h1>
        <p className="text-xs text-ink-muted sm:text-sm">
          Biblioteca educativa — publicação exige revisão por profissional (ADR-008)
        </p>
      </header>

      {/* Mobile: cartões */}
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:hidden">
        {contents.map((c) => (
          <ContentCard key={c.titulo} c={c} />
        ))}
      </div>

      {/* Desktop: tabela */}
      <div className="hidden overflow-x-auto rounded-3xl bg-surface shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)] lg:block">
        <table className="w-full text-sm">
          <thead>
            <tr className="border-b border-ink/5 text-left text-xs font-semibold text-ink-muted">
              <th className="p-4">Conteúdo</th>
              <th className="p-4">Categoria</th>
              <th className="p-4">Estado</th>
              <th className="p-4">Revisão clínica</th>
              <th className="p-4 text-right">Leitura</th>
            </tr>
          </thead>
          <tbody>
            {contents.map((c) => {
              const Icon = icons[c.estado]
              return (
                <tr key={c.titulo} className="border-b border-ink/5 last:border-0 hover:bg-canvas">
                  <td className="p-4 font-semibold text-ink">{c.titulo}</td>
                  <td className="p-4 text-ink-muted">{c.categoria}</td>
                  <td className="p-4">
                    <span
                      className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-bold ${badge[c.estado]}`}
                    >
                      <Icon size={12} />
                      {statusLabel[c.estado]}
                    </span>
                  </td>
                  <td className="p-4 text-ink-muted">
                    {c.revisado ?? (
                      <span className="text-primary-strong">obrigatória antes de publicar</span>
                    )}
                  </td>
                  <td className="p-4 text-right text-ink-muted">{c.minutos} min</td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>

      <p className="text-xs text-ink-muted">
        Constraint: <code className="rounded bg-surface-soft px-1">status = 'published'</code> exige{' '}
        <code className="rounded bg-surface-soft px-1">reviewed_by IS NOT NULL</code> (ver ADR-008
        §2).
      </p>
    </div>
  )
}
