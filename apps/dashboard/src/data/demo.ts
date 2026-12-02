// DADOS DE DEMONSTRAÇÃO — não são dados reais.
// Em produção, tudo aqui vem de RPCs agregadas com k=10 (ADR-006/ADR-007).
export const isDemo = true

export const kpis = [
  { label: 'Utilizadoras activas', value: '1.284', delta: '+12%', tone: 'primary' },
  { label: 'Registos de ciclo (agregado)', value: '9.470', delta: '+8%', tone: 'secondary' },
  { label: 'Conteúdos publicados', value: '37', delta: '+3', tone: 'tertiary' },
  { label: 'Escolas activas', value: '6', delta: '+1', tone: 'accent' },
] as const

// Uso semanal agregado (visitas únicas arredondadas — nunca valores exactos)
export const weeklyUsage = [
  { dia: 'Seg', visitas: 210 },
  { dia: 'Ter', visitas: 245 },
  { dia: 'Qua', visitas: 230 },
  { dia: 'Qui', visitas: 260 },
  { dia: 'Sex', visitas: 285 },
  { dia: 'Sáb', visitas: 150 },
  { dia: 'Dom', visitas: 120 },
]

// Temas mais consultados (contagens >= 10; abaixo disso: suprimido — ADR-006)
export const topTopics = [
  { tema: 'Saúde menstrual', contagem: 340 },
  { tema: 'Nutrição', contagem: 210 },
  { tema: 'Higiene íntima', contagem: 180 },
  { tema: 'Anemia', contagem: 150 },
  { tema: 'Saúde mental', contagem: 95 },
  { tema: 'Puberdade', contagem: null }, // < k=10 → suprimido
]

export const institutions = [
  { nome: 'Escola Secundária de Nametil', tipo: 'Escola', provincia: 'Nampula', utilizadoras: 412, temas: 'Menstrual, Nutrição' },
  { nome: 'Escola Secundária de Monapo', tipo: 'Escola', provincia: 'Nampula', utilizadoras: 356, temas: 'Menstrual, Higiene' },
  { nome: 'Escola Secundária de Mogovolas', tipo: 'Escola', provincia: 'Nampula', utilizadoras: 289, temas: 'Nutrição, Anemia' },
  { nome: 'Escola Secundária de Chibuto', tipo: 'Escola', provincia: 'Gaza', utilizadoras: 268, temas: 'Higiene, Anemia' },
  { nome: 'Escola Secundária de Maxixe', tipo: 'Escola', provincia: 'Inhambane', utilizadoras: 190, temas: 'Menstrual, IST' },
  { nome: 'Instituto Politécnico de Namaacha', tipo: 'Instituto', provincia: 'Maputo', utilizadoras: 154, temas: 'Nutrição, Mental' },
  { nome: 'Centro Juvenil de Xai-Xai', tipo: 'Centro Juvenil', provincia: 'Gaza', utilizadoras: 8, temas: null }, // k<10 → suprimido
]

export type ContentStatus = 'draft' | 'in_review' | 'approved' | 'published'

export const contents: {
  titulo: string
  categoria: string
  estado: ContentStatus
  revisado: string | null
  minutos: number
}[] = [
  { titulo: 'Conhece o teu ciclo menstrual', categoria: 'Biologia & Corpo', estado: 'published', revisado: 'Dra. C. Mabjaia (Enf.)', minutos: 3 },
  { titulo: 'Alimentação e saúde no período', categoria: 'Nutrição', estado: 'published', revisado: 'Dr. J. Nhaca (Méd.)', minutos: 4 },
  { titulo: 'Higiene menstrual segura', categoria: 'Cuidado Pessoal', estado: 'published', revisado: 'Enf. R. Tembe', minutos: 5 },
  { titulo: 'Reconhecer sinais de alerta', categoria: 'Primeiros Socorros', estado: 'in_review', revisado: null, minutos: 4 },
  { titulo: 'Anemia: prevenir com alimentação', categoria: 'Anemia', estado: 'in_review', revisado: null, minutos: 6 },
  { titulo: 'Consentimento e privacidade', categoria: 'Direitos', estado: 'draft', revisado: null, minutos: 3 },
]

export const statusLabel: Record<ContentStatus, string> = {
  draft: 'Rascunho',
  in_review: 'Em revisão',
  approved: 'Aprovado',
  published: 'Publicado',
}
