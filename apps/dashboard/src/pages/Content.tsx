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

export default function Content() {
  return (
    <div className="space-y-6">
      <header>
        <h1 className="text-2xl font-bold text-ink">Gestão de conteúdos</h1>
        <p className="text-sm text-ink-muted">
          Biblioteca educativa — publicação exige revisão por profissional (ADR-008)
        </p>
      </header>

      <div className="overflow-hidden rounded-3xl bg-surface shadow-[0_8px_24px_-4px_rgba(48,38,58,0.06)]">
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
                    <span className={`inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-bold ${badge[c.estado]}`}>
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
        <code className="rounded bg-surface-soft px-1">reviewed_by IS NOT NULL</code> (ver ADR-008 §2).
      </p>
    </div>
  )
}
