import { TrendingUp, DollarSign, Activity } from 'lucide-react';

export default function FinancialReports() {
  return (
    <div>
      <header style={{ marginBottom: '40px' }}>
        <h1>Analytics & Financials</h1>
        <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>Monitor platform revenue, operational costs, and growth metrics.</p>
      </header>

      <h2>Revenue Overview</h2>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '24px', margin: '24px 0 40px 0' }}>
        <MetricCard title="Total Platform Revenue" value="$14,250" trend="+12%" icon={DollarSign} color="var(--primary)" />
        <MetricCard title="Sponsored Listings" value="$4,800" trend="+5%" icon={TrendingUp} color="var(--secondary)" />
        <MetricCard title="Stripe KYC Costs" value="$320" trend="-2%" icon={Activity} color="var(--danger)" />
      </div>

      <h2>Engagement Metrics</h2>
      <div className="glass-card" style={{ padding: '24px', marginTop: '24px' }}>
        <div style={{ height: '300px', display: 'flex', alignItems: 'center', justifyContent: 'center', flexDirection: 'column' }}>
          <Activity size={48} color="var(--text-tertiary)" style={{ marginBottom: '16px' }} />
          <p style={{ color: 'var(--text-secondary)' }}>Detailed engagement charts will render here.</p>
        </div>
      </div>
    </div>
  );
}

function MetricCard({ title, value, trend, icon: Icon, color }) {
  return (
    <div className="glass-card" style={{ padding: '24px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '16px' }}>
        <div style={{ padding: '12px', background: `${color}15`, borderRadius: '12px' }}>
          <Icon size={24} color={color} />
        </div>
        <span className="badge badge-green">{trend}</span>
      </div>
      <h3 style={{ color: 'var(--text-secondary)', fontWeight: 500, fontSize: '0.9rem', marginBottom: '8px' }}>{title}</h3>
      <p style={{ fontSize: '2rem', fontWeight: 800 }}>{value}</p>
    </div>
  );
}
