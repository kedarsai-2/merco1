import { QueryClient, QueryClientProvider, useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { zodResolver } from '@hookform/resolvers/zod'
import clsx from 'clsx'
import { motion } from 'framer-motion'
import {
  AlertTriangle,
  CalendarClock,
  CheckCircle2,
  Clock3,
  Edit3,
  FileSearch,
  Flame,
  FolderOpen,
  ImageIcon,
  Megaphone,
  MessageSquareWarning,
  Newspaper,
  PenLine,
  Radio,
  RefreshCw,
  Star,
  UserRoundCog,
  XCircle,
} from 'lucide-react'
import { BrowserRouter, Navigate, NavLink, Route, Routes, useLocation, useNavigate, useParams } from 'react-router-dom'
import { useForm } from 'react-hook-form'
import { z } from 'zod'
import { Area, AreaChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import { api } from './lib/api'
import { DEMO_DATA_WARNING, getApiErrorMessage } from './lib/api-errors'
import { deriveEditorData, priorityRank, type Priority, type Story, type StoryStatus } from './lib/editorData'
import { ErrorBoundary, NetworkError } from './lib/error-boundary'
import { ToastProvider, useToast } from './lib/toast'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 45_000,
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
})

type MediaType = 'image' | 'video' | 'audio'

type MediaAsset = {
  id: string
  name: string
  type: MediaType
  district: string
  reporter: string
  uploadedAt: string
  status: 'ready' | 'processing' | 'rejected'
}

type Reporter = {
  id: string
  name: string
  district: string
  language: string
  activeAssignments: number
  rating: number
  status: 'available' | 'assigned' | 'offline'
}

type ModerationItem = {
  id: string
  target: string
  reason: string
  severity: Priority
  createdAt: string
}

type EditorData = {
  stories: Story[]
  media: MediaAsset[]
  reporters: Reporter[]
  moderation: ModerationItem[]
  performance: Array<{ day: string; reviewed: number; approved: number; rejected: number }>
  loadWarning?: string
}

const seedData: EditorData = {
  stories: [
    {
      id: 'st-001',
      title: 'Cabinet clears ₹2,400 crore irrigation package',
      summary: 'Special package targets canal repair and drip-irrigation support in drought-hit districts.',
      content:
        'The state cabinet cleared a ₹2,400 crore special irrigation package aimed at districts that received deficient rainfall. Officials said the first phase will restore canal networks and provide drip-irrigation subsidies to small farmers.',
      category: 'Politics',
      language: 'Telugu',
      district: 'Guntur',
      reporter: 'Ananya Rao',
      status: 'pending',
      priority: 'high',
      submittedAt: '2026-07-07 18:10',
      score: 91,
      flags: ['Needs official attribution'],
      mediaIds: ['m1', 'm2'],
      featured: true,
      breaking: true,
      views: 0,
    },
    {
      id: 'st-002',
      title: 'Heatwave readiness mapped ward-by-ward',
      summary: 'Cooling centers and hydration units are being activated in high-risk urban wards.',
      content:
        'Health officials mapped ward-level cooling centers ahead of an expected heatwave. Schools and employers were advised to adjust outdoor schedules during peak afternoon hours.',
      category: 'Health',
      language: 'Tamil',
      district: 'Chennai',
      reporter: 'Meera Iyer',
      status: 'in_review',
      priority: 'medium',
      submittedAt: '2026-07-07 16:25',
      score: 87,
      flags: [],
      mediaIds: ['m3'],
      featured: false,
      breaking: false,
      views: 0,
    },
    {
      id: 'st-003',
      title: 'Ranji quarter-final goes to final day after unbeaten 186',
      summary: 'A marathon innings kept the hosts alive on a turning track.',
      content:
        'The home side reached a competitive position after a patient unbeaten 186. The final day is expected to test both spin and lower-order resistance.',
      category: 'Sports',
      language: 'Telugu',
      district: 'Hyderabad',
      reporter: 'Suresh Kumar',
      status: 'scheduled',
      priority: 'low',
      submittedAt: '2026-07-06 21:40',
      scheduledAt: '2026-07-08 07:00',
      score: 94,
      flags: [],
      mediaIds: [],
      featured: false,
      breaking: false,
      views: 168000,
    },
    {
      id: 'st-004',
      title: 'Wholesale vegetable prices ease for third week',
      summary: 'Tomato and onion arrivals improved at major mandis.',
      content:
        'Wholesale vegetable prices softened as supply improved across major mandis. Traders attributed the correction to better transport links and moderate demand.',
      category: 'Business',
      language: 'Marathi',
      district: 'Nashik',
      reporter: 'Rahul Patil',
      status: 'changes_requested',
      priority: 'medium',
      submittedAt: '2026-07-07 13:05',
      score: 74,
      flags: ['Missing source names', 'Needs price table'],
      mediaIds: ['m4'],
      featured: false,
      breaking: false,
      views: 0,
    },
  ],
  media: [
    { id: 'm1', name: 'canal-site-wide.jpg', type: 'image', district: 'Guntur', reporter: 'Ananya Rao', uploadedAt: '2026-07-07 17:50', status: 'ready' },
    { id: 'm2', name: 'farmer-interview.mp4', type: 'video', district: 'Guntur', reporter: 'Ananya Rao', uploadedAt: '2026-07-07 17:42', status: 'processing' },
    { id: 'm3', name: 'cooling-center.jpg', type: 'image', district: 'Chennai', reporter: 'Meera Iyer', uploadedAt: '2026-07-07 15:33', status: 'ready' },
    { id: 'm4', name: 'mandi-price-board.jpg', type: 'image', district: 'Nashik', reporter: 'Rahul Patil', uploadedAt: '2026-07-07 12:48', status: 'ready' },
  ],
  reporters: [
    { id: 'r1', name: 'Ananya Rao', district: 'Guntur', language: 'Telugu', activeAssignments: 2, rating: 4.8, status: 'assigned' },
    { id: 'r2', name: 'Meera Iyer', district: 'Chennai', language: 'Tamil', activeAssignments: 1, rating: 4.7, status: 'available' },
    { id: 'r3', name: 'Suresh Kumar', district: 'Hyderabad', language: 'Telugu', activeAssignments: 1, rating: 4.6, status: 'available' },
    { id: 'r4', name: 'Rahul Patil', district: 'Nashik', language: 'Marathi', activeAssignments: 3, rating: 4.2, status: 'offline' },
  ],
  moderation: [
    { id: 'mod-1', target: 'Comment on st-001', reason: 'Political abuse', severity: 'high', createdAt: '2026-07-07 18:22' },
    { id: 'mod-2', target: 'User report on st-004', reason: 'Misleading price claim', severity: 'medium', createdAt: '2026-07-07 15:05' },
    { id: 'mod-3', target: 'Image m2', reason: 'Face blur requested', severity: 'low', createdAt: '2026-07-07 12:42' },
  ],
  performance: [
    { day: 'Mon', reviewed: 88, approved: 73, rejected: 4 },
    { day: 'Tue', reviewed: 96, approved: 81, rejected: 5 },
    { day: 'Wed', reviewed: 105, approved: 89, rejected: 6 },
    { day: 'Thu', reviewed: 116, approved: 99, rejected: 8 },
    { day: 'Fri', reviewed: 128, approved: 108, rejected: 7 },
    { day: 'Sat', reviewed: 92, approved: 78, rejected: 3 },
    { day: 'Sun', reviewed: 101, approved: 86, rejected: 4 },
  ],
}

async function fetchEditorData(): Promise<EditorData> {
  try {
    // Fetch published articles (for published view) and pending_review articles separately
    const [publishedResult, pendingResult, categoriesResult] = await Promise.allSettled([
      api.get('/articles', { params: { limit: '50', status: 'published' } }),
      api.get('/articles', { params: { limit: '50', status: 'pending_review' } }),
      api.get('/categories'),
    ])
    // Merge pending_review into published for editor views
    const publishedArticles = publishedResult.status === 'fulfilled' ? publishedResult.value.data : null
    const pendingArticles = pendingResult.status === 'fulfilled' ? pendingResult.value.data : null
    const mergedArticles = publishedArticles && pendingArticles
      ? { articles: [...(publishedArticles.articles ?? publishedArticles), ...(pendingArticles.articles ?? [])] }
      : publishedArticles ?? pendingArticles ?? { articles: [] }
    const articlesResult: PromiseSettledResult<{ data: unknown }> = {
      status: 'fulfilled',
      value: { data: mergedArticles }
    }
    return deriveEditorData(seedData, articlesResult, categoriesResult)
  } catch {
    return { ...seedData, loadWarning: DEMO_DATA_WARNING }
  }
}

function useEditorData() {
  return useQuery({ queryKey: ['editor-data'], queryFn: fetchEditorData })
}

function App() {
  return (
    <ErrorBoundary>
      <ToastProvider>
        <QueryClientProvider client={queryClient}>
          <BrowserRouter>
            <EditorShell />
          </BrowserRouter>
        </QueryClientProvider>
      </ToastProvider>
    </ErrorBoundary>
  )
}

const nav = [
  { to: '/pending', label: 'Pending Stories', icon: Clock3 },
  { to: '/review', label: 'Review Queue', icon: FileSearch },
  { to: '/editor', label: 'Story Editor', icon: PenLine },
  { to: '/media', label: 'Media Library', icon: FolderOpen },
  { to: '/scheduling', label: 'Scheduling', icon: CalendarClock },
  { to: '/featured', label: 'Featured Stories', icon: Star },
  { to: '/breaking', label: 'Breaking News', icon: Flame },
  { to: '/reporters', label: 'Reporter Management', icon: UserRoundCog },
  { to: '/moderation', label: 'Moderation', icon: MessageSquareWarning },
] as const

function EditorShell() {
  const queryClient = useQueryClient()
  const { data = seedData } = useEditorData()
  const location = useLocation()
  const title = nav.find((item) => location.pathname.startsWith(item.to))?.label ?? 'Pending Stories'

  return (
    <div className="min-h-screen text-[#1A1A18]">
      <div className="grid min-h-screen lg:grid-cols-[280px_1fr]">
        <aside className="hidden border-r border-[#E4E2DC] bg-white/85 backdrop-blur lg:block">
          <div className="flex h-20 items-center gap-3 border-b border-[#E4E2DC] px-6">
            <div className="flex size-11 items-center justify-center rounded-2xl bg-[#2472C8] text-white">
              <Newspaper size={24} />
            </div>
            <div>
              <p className="text-lg font-black tracking-tight">Way2News</p>
              <p className="text-xs font-semibold uppercase tracking-[0.2em] text-[#6B6963]">Editor CMS</p>
            </div>
          </div>
          <nav className="space-y-1 p-4">
            {nav.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                className={({ isActive }) =>
                  clsx(
                    'flex items-center gap-3 rounded-2xl px-4 py-3 text-sm font-semibold transition',
                    isActive ? 'bg-blue-50 text-[#2472C8]' : 'text-[#6B6963] hover:bg-[#F7F6F3] hover:text-[#1A1A18]',
                  )
                }
              >
                <item.icon size={18} />
                {item.label}
              </NavLink>
            ))}
          </nav>
        </aside>
        <main className="min-w-0">
          <header className="sticky top-0 z-20 border-b border-[#E4E2DC] bg-[#F7F6F3]/90 px-4 py-4 backdrop-blur md:px-8">
            <p className="text-xs font-bold uppercase tracking-[0.2em] text-[#2472C8]">Editorial Control Room</p>
            <div className="mt-1 flex flex-wrap items-center justify-between gap-3">
              <h1 className="text-2xl font-black tracking-tight md:text-3xl">{title}</h1>
              <div className="flex items-center gap-2">
                <button className="rounded-2xl border border-[#E4E2DC] bg-white px-4 py-3 text-sm font-bold text-[#6B6963] shadow-sm">
                  Telugu Desk
                </button>
                <button className="rounded-2xl bg-[#2472C8] px-4 py-3 text-sm font-black text-white shadow-sm">
                  Publish Center
                </button>
              </div>
            </div>
          </header>
          <motion.div key={location.pathname} initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} className="p-4 md:p-8">
            {data.loadWarning ? (
              <div className="mb-6">
                <NetworkError
                  message={data.loadWarning}
                  onRetry={() => queryClient.invalidateQueries({ queryKey: ['editor-data'] })}
                />
              </div>
            ) : null}
            <Routes>
              <Route index element={<Navigate to="/pending" replace />} />
              <Route path="/pending" element={<PendingStoriesPage />} />
              <Route path="/review" element={<ReviewQueuePage />} />
              <Route path="/editor" element={<StoryEditorPage />} />
              <Route path="/editor/:storyId" element={<StoryEditorPage />} />
              <Route path="/media" element={<MediaLibraryPage />} />
              <Route path="/scheduling" element={<SchedulingPage />} />
              <Route path="/featured" element={<FeaturedStoriesPage />} />
              <Route path="/breaking" element={<BreakingNewsPage />} />
              <Route path="/reporters" element={<ReporterManagementPage />} />
              <Route path="/moderation" element={<ModerationPage />} />
            </Routes>
          </motion.div>
        </main>
      </div>
    </div>
  )
}

function PendingStoriesPage() {
  const { data = seedData } = useEditorData()
  const pending = data.stories.filter((story) => story.status === 'pending' || story.status === 'changes_requested')
  return (
    <div className="space-y-6">
      <DashboardStrip data={data} />
      <div className="grid gap-4 xl:grid-cols-2">
        {pending.map((story) => (
          <StoryCard key={story.id} story={story} />
        ))}
      </div>
    </div>
  )
}

function ReviewQueuePage() {
  const { data = seedData } = useEditorData()
  const queue = [...data.stories].sort((a, b) => priorityRank(b.priority) - priorityRank(a.priority))
  return (
    <Panel title="Prioritized Review Queue" action={`${queue.length} items`}>
      <DataTable
        columns={['Story', 'Reporter', 'Priority', 'Quality', 'Status', 'Action']}
        rows={queue.map((story) => [
          story.title,
          story.reporter,
          <PriorityBadge key={story.id} priority={story.priority} />,
          `${story.score}/100`,
          <StatusBadge key={`${story.id}-status`} status={story.status} />,
          <ReviewActions key={`${story.id}-actions`} story={story} />,
        ])}
      />
    </Panel>
  )
}

function StoryEditorPage() {
  const { storyId } = useParams()
  const { data = seedData } = useEditorData()
  const story = data.stories.find((item) => item.id === storyId) ?? data.stories[0]
  const client = useQueryClient()
  const navigate = useNavigate()
  const toast = useToast()
  const form = useForm<StoryFormValues>({
    resolver: zodResolver(storySchema),
    defaultValues: {
      title: story.title,
      summary: story.summary,
      content: story.content,
      category: story.category,
      language: story.language,
      district: story.district,
    },
  })
  const save = useMutation({
    mutationFn: async (values: StoryFormValues) => {
      await api.patch(`/articles/${story.id}`, {
        title: values.title,
        excerpt: values.summary,
        content: values.content,
        categoryId: values.category,
        regionId: values.district,
      })
      return values
    },
    onSuccess: (values) => {
      toast.success('Story saved')
      client.setQueryData<EditorData>(['editor-data'], (current = seedData) => ({
        ...current,
        stories: current.stories.map((item) => (item.id === story.id ? { ...item, ...values } : item)),
      }))
    },
    onError: (error) => {
      toast.error(getApiErrorMessage(error, "Couldn't save story changes. Try again."))
    },
  })

  return (
    <form
      className="grid gap-6 xl:grid-cols-[1fr_360px]"
      onSubmit={form.handleSubmit((values) => save.mutate(values))}
    >
      <Panel title="Story Editor" action={story.id}>
        <div className="grid gap-4">
          <Field label="Headline" error={form.formState.errors.title?.message}>
            <input className="field text-xl font-black" {...form.register('title')} />
          </Field>
          <Field label="Summary" error={form.formState.errors.summary?.message}>
            <textarea className="field min-h-24" {...form.register('summary')} />
          </Field>
          <div className="grid gap-4 md:grid-cols-3">
            <Field label="Category">
              <select className="field" {...form.register('category')}>
                {['Politics', 'Sports', 'Business', 'Technology', 'Health'].map((item) => (
                  <option key={item}>{item}</option>
                ))}
              </select>
            </Field>
            <Field label="Language">
              <select className="field" {...form.register('language')}>
                {['English', 'Hindi', 'Telugu', 'Tamil', 'Marathi', 'Kannada'].map((item) => (
                  <option key={item}>{item}</option>
                ))}
              </select>
            </Field>
            <Field label="District">
              <input className="field" {...form.register('district')} />
            </Field>
          </div>
          <Field label="Article Body" error={form.formState.errors.content?.message}>
            <textarea className="field min-h-[28rem] leading-7" {...form.register('content')} />
          </Field>
          <div className="flex flex-wrap gap-3">
            <button className="btn-primary" type="submit">{save.isPending ? 'Saving...' : 'Save Changes'}</button>
            <button className="btn-secondary" type="button" onClick={() => navigate('/review')}>Back to Review</button>
          </div>
        </div>
      </Panel>
      <aside className="space-y-6">
        <Panel title="Quality Checks">
          <ScoreRing score={story.score} />
          <div className="mt-4 space-y-2">
            {(story.flags.length ? story.flags : ['No major issues detected']).map((flag) => (
              <div key={flag} className="rounded-2xl bg-[#F7F6F3] p-3 text-sm font-semibold text-[#6B6963]">{flag}</div>
            ))}
          </div>
        </Panel>
        <Panel title="Attached Media">
          <div className="space-y-3">
            {data.media.filter((asset) => story.mediaIds.includes(asset.id)).map((asset) => (
              <MediaRow key={asset.id} asset={asset} />
            ))}
          </div>
        </Panel>
      </aside>
    </form>
  )
}

function MediaLibraryPage() {
  const { data = seedData } = useEditorData()
  return (
    <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
      {data.media.map((asset) => (
        <div key={asset.id} className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
          <div className="mb-4 flex h-40 items-center justify-center rounded-2xl bg-[#F7F6F3] text-[#2472C8]">
            {asset.type === 'image' ? <ImageIcon size={44} /> : asset.type === 'video' ? <Radio size={44} /> : <Megaphone size={44} />}
          </div>
          <MediaRow asset={asset} />
        </div>
      ))}
    </div>
  )
}

function SchedulingPage() {
  const { data = seedData } = useEditorData()
  const scheduled = data.stories.filter((story) => story.status === 'scheduled')
  return (
    <Panel title="Publishing Schedule" action="Timezone IST">
      <DataTable
        columns={['Story', 'Language', 'District', 'Scheduled For', 'Reporter']}
        rows={scheduled.map((story) => [
          story.title,
          story.language,
          story.district,
          story.scheduledAt ?? 'Not set',
          story.reporter,
        ])}
      />
    </Panel>
  )
}

function FeaturedStoriesPage() {
  const { data = seedData } = useEditorData()
  return (
    <div className="grid gap-4 xl:grid-cols-2">
      {data.stories.filter((story) => story.featured).map((story) => (
        <StoryCard key={story.id} story={story} />
      ))}
    </div>
  )
}

function BreakingNewsPage() {
  const { data = seedData } = useEditorData()
  const breaking = data.stories.filter((story) => story.breaking)
  return (
    <div className="space-y-6">
      <div className="rounded-3xl border border-[#F2C2BA] bg-[#F9EBE9] p-5">
        <div className="flex items-center gap-3">
          <Flame className="text-[#C0392B]" />
          <div>
            <p className="text-lg font-black text-[#C0392B]">Breaking News Control</p>
            <p className="text-sm font-semibold text-[#7B241C]">Use sparingly. Alerts are throttled per language and district.</p>
          </div>
        </div>
      </div>
      {breaking.map((story) => (
        <StoryCard key={story.id} story={story} />
      ))}
    </div>
  )
}

function ReporterManagementPage() {
  const { data = seedData } = useEditorData()
  return (
    <Panel title="Reporter Management">
      <DataTable
        columns={['Reporter', 'District', 'Language', 'Assignments', 'Rating', 'Status']}
        rows={data.reporters.map((reporter) => [
          reporter.name,
          reporter.district,
          reporter.language,
          reporter.activeAssignments.toString(),
          reporter.rating.toFixed(1),
          <ReporterStatus key={reporter.id} status={reporter.status} />,
        ])}
      />
    </Panel>
  )
}

function ModerationPage() {
  const { data = seedData } = useEditorData()
  return (
    <Panel title="Moderation Queue" action={`${data.moderation.length} reports`}>
      <DataTable
        columns={['Target', 'Reason', 'Severity', 'Created', 'Decision']}
        rows={data.moderation.map((item) => [
          item.target,
          item.reason,
          <PriorityBadge key={item.id} priority={item.severity} />,
          item.createdAt,
          <div key={`${item.id}-decision`} className="flex gap-2">
            <button className="mini-green">Clear</button>
            <button className="mini-red">Remove</button>
          </div>,
        ])}
      />
    </Panel>
  )
}

function DashboardStrip({ data }: { data: EditorData }) {
  const pending = data.stories.filter((story) => story.status === 'pending').length
  const flagged = data.stories.filter((story) => story.flags.length > 0).length
  const breaking = data.stories.filter((story) => story.breaking).length
  return (
    <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
      <Metric icon={Clock3} label="Pending" value={pending.toString()} />
      <Metric icon={AlertTriangle} label="Flagged" value={flagged.toString()} />
      <Metric icon={Flame} label="Breaking" value={breaking.toString()} />
      <Metric icon={CheckCircle2} label="Reviewed Today" value={data.performance.at(-1)?.reviewed.toString() ?? '0'} />
      <Panel title="Desk Throughput" action="7 days">
        <div className="h-72">
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart data={data.performance}>
              <CartesianGrid strokeDasharray="3 3" stroke="#E4E2DC" />
              <XAxis dataKey="day" />
              <YAxis />
              <Tooltip />
              <Area dataKey="reviewed" stroke="#2472C8" fill="#E8F0FA" strokeWidth={3} />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </Panel>
    </div>
  )
}

function StoryCard({ story }: { story: Story }) {
  const navigate = useNavigate()
  return (
    <article className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
      <div className="mb-4 flex flex-wrap items-center gap-2">
        <StatusBadge status={story.status} />
        <PriorityBadge priority={story.priority} />
        {story.breaking ? <span className="badge-red"><Flame size={12} /> Breaking</span> : null}
        {story.featured ? <span className="badge-blue"><Star size={12} /> Featured</span> : null}
      </div>
      <h2 className="text-xl font-black leading-tight tracking-tight">{story.title}</h2>
      <p className="mt-2 line-clamp-2 text-sm leading-6 text-[#6B6963]">{story.summary}</p>
      <div className="mt-4 flex flex-wrap gap-2 text-xs font-bold text-[#6B6963]">
        <span>{story.category}</span>
        <span>•</span>
        <span>{story.language}</span>
        <span>•</span>
        <span>{story.district}</span>
        <span>•</span>
        <span>{story.reporter}</span>
      </div>
      <div className="mt-5 flex flex-wrap gap-2">
        <button className="btn-secondary" onClick={() => navigate(`/editor/${story.id}`)}><Edit3 size={16} /> Edit</button>
        <ReviewActions story={story} />
      </div>
    </article>
  )
}

function ReviewActions({ story }: { story: Story }) {
  const client = useQueryClient()
  const toast = useToast()
  const update = async (status: StoryStatus) => {
    try {
      if (status === 'approved') {
        await api.post(`/articles/${story.id}/publish`)
      } else {
        await api.patch(`/articles/${story.id}`, {
          status: status === 'changes_requested' ? 'archived' : 'draft',
        })
      }
      client.setQueryData<EditorData>(['editor-data'], (current = seedData) => ({
        ...current,
        stories: current.stories.map((item) => (item.id === story.id ? { ...item, status } : item)),
      }))
      toast.success(status === 'approved' ? 'Story published' : 'Story status updated')
    } catch (error) {
      toast.error(getApiErrorMessage(error, "Couldn't update story status. Try again."))
    }
  }
  return (
    <div className="flex flex-wrap gap-2">
      <button className="mini-green" onClick={() => update('approved')}><CheckCircle2 size={14} /> Approve</button>
      <button className="mini-amber" onClick={() => update('changes_requested')}><RefreshCw size={14} /> Changes</button>
      <button className="mini-red" onClick={() => update('in_review')}><XCircle size={14} /> Hold</button>
    </div>
  )
}

function Metric({ icon: Icon, label, value }: { icon: React.ComponentType<{ size?: number }>; label: string; value: string }) {
  return (
    <div className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
      <Icon size={24} />
      <p className="mt-5 text-sm font-semibold text-[#6B6963]">{label}</p>
      <p className="text-3xl font-black tracking-tight">{value}</p>
    </div>
  )
}

function Panel({ title, action, children }: { title: string; action?: string; children: React.ReactNode }) {
  return (
    <section className="rounded-3xl border border-[#E4E2DC] bg-white p-5 shadow-sm">
      <div className="mb-5 flex items-center justify-between gap-3">
        <h2 className="text-lg font-black">{title}</h2>
        {action ? <span className="rounded-full bg-[#F7F6F3] px-3 py-1 text-xs font-bold text-[#6B6963]">{action}</span> : null}
      </div>
      {children}
    </section>
  )
}

function DataTable({ columns, rows }: { columns: string[]; rows: React.ReactNode[][] }) {
  return (
    <div className="overflow-hidden rounded-3xl border border-[#E4E2DC] bg-white">
      <div className="overflow-x-auto">
        <table className="w-full min-w-[760px] text-left text-sm">
          <thead className="bg-[#F7F6F3] text-xs font-black uppercase tracking-[0.14em] text-[#6B6963]">
            <tr>{columns.map((column) => <th key={column} className="px-5 py-4">{column}</th>)}</tr>
          </thead>
          <tbody className="divide-y divide-[#E4E2DC]">
            {rows.map((row, rowIndex) => (
              <tr key={rowIndex} className="hover:bg-[#F7F6F3]/70">
                {row.map((cell, cellIndex) => <td key={cellIndex} className="px-5 py-4 font-medium">{cell}</td>)}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}

function StatusBadge({ status }: { status: StoryStatus }) {
  const styles: Record<StoryStatus, string> = {
    pending: 'bg-amber-50 text-amber-700',
    in_review: 'bg-blue-50 text-blue-700',
    approved: 'bg-emerald-50 text-emerald-700',
    changes_requested: 'bg-red-50 text-red-700',
    scheduled: 'bg-violet-50 text-violet-700',
    published: 'bg-stone-100 text-stone-700',
  }
  return <span className={clsx('rounded-full px-3 py-1 text-xs font-black capitalize', styles[status])}>{status.replace('_', ' ')}</span>
}

function PriorityBadge({ priority }: { priority: Priority }) {
  const styles = {
    high: 'bg-red-50 text-red-700',
    medium: 'bg-amber-50 text-amber-700',
    low: 'bg-stone-100 text-stone-600',
  }
  return <span className={clsx('rounded-full px-3 py-1 text-xs font-black capitalize', styles[priority])}>{priority}</span>
}

function ReporterStatus({ status }: { status: Reporter['status'] }) {
  const styles = {
    available: 'bg-emerald-50 text-emerald-700',
    assigned: 'bg-amber-50 text-amber-700',
    offline: 'bg-stone-100 text-stone-600',
  }
  return <span className={clsx('rounded-full px-3 py-1 text-xs font-black capitalize', styles[status])}>{status}</span>
}

function MediaRow({ asset }: { asset: MediaAsset }) {
  return (
    <div className="flex items-center gap-3">
      <div className="flex size-11 items-center justify-center rounded-2xl bg-blue-50 text-[#2472C8]">
        {asset.type === 'image' ? <ImageIcon size={20} /> : <Radio size={20} />}
      </div>
      <div className="min-w-0 flex-1">
        <p className="truncate font-bold">{asset.name}</p>
        <p className="text-xs font-semibold text-[#6B6963]">{asset.reporter} • {asset.district}</p>
      </div>
      <span className="rounded-full bg-[#F7F6F3] px-3 py-1 text-xs font-black text-[#6B6963]">{asset.status}</span>
    </div>
  )
}

function Field({ label, error, children }: { label: string; error?: string; children: React.ReactNode }) {
  return (
    <label className="space-y-2">
      <span className="text-sm font-bold text-[#6B6963]">{label}</span>
      {children}
      {error ? <span className="text-xs font-bold text-[#C0392B]">{error}</span> : null}
    </label>
  )
}

function ScoreRing({ score }: { score: number }) {
  return (
    <div className="flex items-center gap-4">
      <div className="grid size-20 place-items-center rounded-full border-8 border-blue-100 text-xl font-black text-[#2472C8]">{score}</div>
      <div>
        <p className="font-black">Quality score</p>
        <p className="text-sm text-[#6B6963]">Grammar, attribution, clarity, and policy checks.</p>
      </div>
    </div>
  )
}

const storySchema = z.object({
  title: z.string().min(12, 'Headline must be at least 12 characters'),
  summary: z.string().min(20, 'Summary must be at least 20 characters'),
  content: z.string().min(80, 'Story body must be at least 80 characters'),
  category: z.string().min(2),
  language: z.string().min(2),
  district: z.string().min(2),
})

type StoryFormValues = z.infer<typeof storySchema>

export default App
