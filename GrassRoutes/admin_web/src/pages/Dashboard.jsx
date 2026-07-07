import { ArrowUpRight, Users, HeartHandshake, TrendingUp } from 'lucide-react';
import { Link } from 'react-router-dom';

export default function Dashboard() {
  const stats = [
    { label: 'Total Verified Users', value: '4,208', trend: '+12%', icon: Users },
    { label: 'Platform Revenue', value: '$14,250', trend: '+8%', icon: TrendingUp },
    { label: 'Active Aid Requests', value: '24', trend: '-2', icon: HeartHandshake },
  ];

  return (
    <div>
      <header style={{ marginBottom: '40px' }}>
        <h1>Welcome back, Admin</h1>
        <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>Here is what is happening across GrassRoutes today.</p>
      </header>

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '24px', marginBottom: '40px' }}>
        {stats.map((stat, i) => (
          <div key={i} className="glass-card" style={{ padding: '24px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '16px' }}>
              <div style={{ padding: '12px', background: 'rgba(255,255,255,0.05)', borderRadius: '12px' }}>
                <stat.icon size={24} color="var(--primary)" />
              </div>
              <span className="badge badge-green">{stat.trend}</span>
            </div>
            <h3 style={{ color: 'var(--text-secondary)', fontWeight: 500, fontSize: '0.9rem', marginBottom: '8px' }}>{stat.label}</h3>
            <p style={{ fontSize: '2rem', fontWeight: 800 }}>{stat.value}</p>
          </div>
        ))}
      </div>

      <h2>Quick Actions</h2>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: '24px', marginTop: '24px' }}>
        <Link to="/directory" className="glass-card" style={{ padding: '32px', display: 'flex', alignItems: 'center', gap: '24px' }}>
          <div style={{ padding: '16px', background: 'rgba(96, 165, 250, 0.1)', borderRadius: '16px' }}>
            <Users size={32} color="var(--secondary)" />
          </div>
          <div>
            <h3>Manage Directory</h3>
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>Add or edit local businesses and community centers.</p>
          </div>
          <ArrowUpRight style={{ marginLeft: 'auto', color: 'var(--text-tertiary)' }} />
        </Link>
        <Link to="/mutual-aid" className="glass-card" style={{ padding: '32px', display: 'flex', alignItems: 'center', gap: '24px' }}>
          <div style={{ padding: '16px', background: 'rgba(167, 139, 250, 0.1)', borderRadius: '16px' }}>
            <HeartHandshake size={32} color="var(--accent)" />
          </div>
          <div>
            <h3>Review Mutual Aid</h3>
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginTop: '4px' }}>Approve requests and allocate company funds.</p>
          </div>
          <ArrowUpRight style={{ marginLeft: 'auto', color: 'var(--text-tertiary)' }} />
        </Link>
      </div>
    </div>
  );
}
