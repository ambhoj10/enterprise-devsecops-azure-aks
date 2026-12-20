import { useCallback, useEffect, useState } from 'react'
import type { ReactNode } from 'react'
import './App.css'

type HealthState = 'checking' | 'healthy' | 'unavailable'
type DatabaseState = 'checking' | 'connected' | 'unavailable'

const API_BASE = '/api'
const refreshIntervalMs = 30000

function StatusPill({ state, positive, label }: { state: string; positive?: boolean; label: string }) {
  return <span className={`pill ${positive ? 'pill--good' : state === 'checking' ? 'pill--checking' : 'pill--neutral'}`}><span className="pill__dot" />{label}</span>
}

function Icon({ name }: { name: 'grid' | 'pipeline' | 'shield' | 'server' | 'history' | 'activity' | 'refresh' }) {
  const paths: Record<typeof name, ReactNode> = {
    grid: <><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></>,
    pipeline: <><circle cx="5" cy="5" r="2"/><circle cx="19" cy="12" r="2"/><circle cx="5" cy="19" r="2"/><path d="M7 5h4a4 4 0 0 1 4 4v1M7 19h4a4 4 0 0 0 4-4v-1"/></>,
    shield: <><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z"/><path d="m9 12 2 2 4-4"/></>,
    server: <><rect x="3" y="3" width="18" height="8" rx="2"/><rect x="3" y="13" width="18" height="8" rx="2"/><path d="M7 7h.01M7 17h.01"/></>,
    history: <><path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5M12 7v5l3 2"/></>,
    activity: <><path d="M3 12h4l3-7 4 14 3-7h4"/></>,
    refresh: <><path d="M20 7v5h-5M4 17v-5h5"/><path d="M5.5 9a7 7 0 0 1 12-2l2.5 5M4 12l2.5 5a7 7 0 0 0 12-2"/></>,
  }
  return <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{paths[name]}</svg>
}

const navItems = [
  { id: 'overview', label: 'Overview', icon: 'grid' },
  { id: 'cicd', label: 'CI/CD Pipelines', icon: 'pipeline' },
  { id: 'security', label: 'Security', icon: 'shield' },
  { id: 'kubernetes', label: 'Kubernetes', icon: 'server' },
  { id: 'releases', label: 'Release History', icon: 'history' },
] as const

type Section = (typeof navItems)[number]['id']

async function requestJson(path: string): Promise<unknown> {
  const controller = new AbortController()
  const timer = window.setTimeout(() => controller.abort(), 5000)
  try {
    const response = await fetch(`${API_BASE}${path}`, { signal: controller.signal, cache: 'no-store' })
    if (!response.ok) throw new Error(`HTTP ${response.status}`)
    return await response.json()
  } finally {
    window.clearTimeout(timer)
  }
}

export default function App() {
  const [section, setSection] = useState<Section>('overview')
  const [health, setHealth] = useState<HealthState>('checking')
  const [database, setDatabase] = useState<DatabaseState>('checking')
  const [checkedAt, setCheckedAt] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  const refresh = useCallback(async () => {
    setBusy(true)
    const [apiResult, dbResult] = await Promise.allSettled([
      requestJson('/health'),
      requestJson('/ready'),
    ])
    setHealth(apiResult.status === 'fulfilled' &&
      typeof apiResult.value === 'object' && apiResult.value !== null &&
      'status' in apiResult.value && apiResult.value.status === 'healthy' ? 'healthy' : 'unavailable')
    setDatabase(dbResult.status === 'fulfilled' &&
      typeof dbResult.value === 'object' && dbResult.value !== null &&
      'database' in dbResult.value && dbResult.value.database === 'connected' ? 'connected' : 'unavailable')
    setCheckedAt(new Date().toLocaleTimeString())
    setBusy(false)
  }, [])

  useEffect(() => {
    const initialCheck = window.setTimeout(() => {
      void refresh()
    }, 0)

    const interval = window.setInterval(() => {
      void refresh()
    }, refreshIntervalMs)

    return () => {
      window.clearTimeout(initialCheck)
      window.clearInterval(interval)
    }
  }, [refresh])

  const selected = navItems.find((item) => item.id === section)!

  return <div className="shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand__mark">R<span>G</span></div><div><strong>ReleaseGuard</strong><small>DEVSECOPS PLATFORM</small></div></div>
      <div className="sidebar__label">WORKSPACE</div>
      <nav aria-label="Primary navigation">{navItems.map(item => <button type="button" key={item.id} className={`nav-item ${section === item.id ? 'nav-item--active' : ''}`} onClick={() => setSection(item.id)}><Icon name={item.icon}/>{item.label}</button>)}</nav>
      <div className="sidebar__footer"><div className="sidebar__footer-title"><span className="sidebar__indicator"/>Dev environment</div><small>Azure Kubernetes Service</small><small>Live cluster status not connected</small></div>
    </aside>
    <div className="workspace">
      <header className="topbar"><div className="breadcrumb">Workspace <span>/</span> <strong>{selected.label}</strong></div><div className="topbar__right"><span className="env-tag">ENV: DEV</span><span className="topbar__date">ReleaseGuard / Azure</span></div></header>
      <main className="content">
        <div className="page-heading"><div><div className="eyebrow">RELEASE OPERATIONS</div><h1>{section === 'overview' ? 'DevSecOps Overview' : selected.label}</h1><p>{section === 'overview' ? 'Application readiness and delivery signals across the Dev environment.' : 'Integration status and operational visibility for ReleaseGuard.'}</p></div><button className="refresh-button" onClick={() => void refresh()} type="button" disabled={busy}><Icon name="refresh"/>{busy ? 'Checking…' : 'Refresh health'}</button></div>
        {section === 'overview' ? <>
          <section className="summary-grid" aria-label="Platform status">
            <div className="metric"><div className="metric__label">API SERVICE <Icon name="activity"/></div><div className="metric__value">{health === 'healthy' ? 'Healthy' : health === 'checking' ? 'Checking' : 'Unavailable'}</div><StatusPill state={health} positive={health === 'healthy'} label={health === 'healthy' ? 'Live check passed' : health === 'checking' ? 'Checking endpoint' : 'Not reachable'}/></div>
            <div className="metric"><div className="metric__label">POSTGRESQL <Icon name="server"/></div><div className="metric__value">{database === 'connected' ? 'Connected' : database === 'checking' ? 'Checking' : 'Unavailable'}</div><StatusPill state={database} positive={database === 'connected'} label={database === 'connected' ? 'Readiness passed' : database === 'checking' ? 'Checking endpoint' : 'Not verified'}/></div>
            <div className="metric"><div className="metric__label">CI/CD PIPELINES <Icon name="pipeline"/></div><div className="metric__value">Not linked</div><StatusPill state="unavailable" label="Azure DevOps integration pending"/></div>
            <div className="metric"><div className="metric__label">SECURITY SCANS <Icon name="shield"/></div><div className="metric__value">Not linked</div><StatusPill state="unavailable" label="Scan data integration pending"/></div>
          </section>
          <div className="section-grid"><section className="panel"><div className="panel__heading"><div><h2>Application health</h2><p>Real-time checks via FastAPI endpoints</p></div><span className="live-label">LIVE API</span></div><div className="health-row"><div><strong>Backend service</strong><small>GET /api/health</small></div><StatusPill state={health} positive={health === 'healthy'} label={health === 'healthy' ? 'Healthy' : health === 'checking' ? 'Checking' : 'Unavailable'}/></div><div className="health-row"><div><strong>Database readiness</strong><small>GET /api/ready · PostgreSQL SELECT 1</small></div><StatusPill state={database} positive={database === 'connected'} label={database === 'connected' ? 'Connected' : database === 'checking' ? 'Checking' : 'Unavailable'}/></div><p className="footnote">{checkedAt ? `Last checked at ${checkedAt} · Auto-refresh every 30 seconds` : 'Checking application endpoints…'} · Unavailable means the endpoint could not be verified, not necessarily that AKS is unhealthy.</p></section>
            <section className="panel"><div className="panel__heading"><div><h2>Platform integrations</h2><p>Connected services and remaining integrations</p></div></div><div className="integration"><span className="integration__icon"><Icon name="pipeline"/></span><div><strong>Azure DevOps</strong><small>CI/CD pipeline metadata</small></div><StatusPill state="unavailable" label="Not connected"/></div><div className="integration"><span className="integration__icon"><Icon name="shield"/></span><div><strong>Trivy & quality gates</strong><small>Security findings and pass/fail signals</small></div><StatusPill state="unavailable" label="Not connected"/></div><div className="integration"><span className="integration__icon"><Icon name="server"/></span><div><strong>AKS workload telemetry</strong><small>Pods, restarts and resources</small></div><StatusPill state="unavailable" label="Not connected"/></div></section></div>
          <section className="panel path-panel"><div className="panel__heading"><div><h2>Release delivery architecture</h2><p>Designed CI/CD path for ReleaseGuard Dev</p></div><span className="design-tag">ARCHITECTURE · NOT LIVE STATUS</span></div><div className="delivery-path">{['GitHub', 'Azure DevOps CI', 'Azure Container Registry', 'Approved CD', 'AKS Dev'].map((step,index)=><div className="delivery-node" key={step}><span className="delivery-node__index">0{index+1}</span><strong>{step}</strong></div>)}</div></section>
        </> : <section className="panel empty-panel"><div className="empty-panel__icon"><Icon name={selected.icon}/></div><h2>{selected.label} integration pending</h2><p>{section === 'cicd' ? 'Build and deployment results will be shown when Azure DevOps run metadata is connected.' : section === 'security' ? 'Vulnerability findings and quality-gate results will appear once CI security outputs are connected.' : section === 'kubernetes' ? 'Pod health, rollout status and resource utilization need a backend integration with AKS monitoring.' : 'Release history will be populated from verified deployment records.'}</p><div className="empty-panel__note">No simulated data is displayed.</div></section>}
      </main>
    </div>
  </div>
}
