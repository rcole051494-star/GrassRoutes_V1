import { useOrg } from '../context/OrgContext';
import { Eye, MousePointerClick, Heart, TrendingUp, HandCoins, Users } from 'lucide-react';

export default function Dashboard() {
  const { orgType } = useOrg();

  const businessStats = [
    { label: 'Profile Views (30d)', value: '1,240', trend: '+15%', icon: Eye },
    { label: 'Map Directions Clicks', value: '342', trend: '+8%', icon: MousePointerClick },
    { label: 'Favorites', value: '89', trend: '+12%', icon: Heart },
  ];

  const nonprofitStats = [
    { label: 'Donations Received', value: '$4,250', trend: '+22%', icon: HandCoins },
    { label: 'Volunteer Signups', value: '45', trend: '+5', icon: Users },
    { label: 'Profile Views (30d)', value: '2,104', trend: '+18%', icon: Eye },
  ];

  const stats = orgType === 'business' ? businessStats : nonprofitStats;

  return (
    <div>
      <header style={{ marginBottom: '40px' }}>
        <h1>Welcome to your {orgType === 'business' ? 'Business' : 'Non-Profit'} Dashboard</h1>
        <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>
          Track your local engagement and manage your presence on GrassRoutes.
        </p>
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

      <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: '24px' }}>
        <div className="glass-card" style={{ padding: '24px' }}>
          <h2 style={{ fontSize: '1.2rem', marginBottom: '16px' }}>Engagement Overview</h2>
          <div style={{ height: '250px', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'rgba(0,0,0,0.1)', borderRadius: '12px' }}>
            <TrendingUp size={48} color="var(--text-tertiary)" />
          </div>
        </div>

        {orgType === 'nonprofit' && (
          <div className="glass-card" style={{ padding: '24px', background: 'linear-gradient(135deg, rgba(99, 102, 241, 0.1), rgba(236, 72, 153, 0.1))' }}>
            <h2 style={{ fontSize: '1.2rem', marginBottom: '16px' }}>Mutual Aid Status</h2>
            <p style={{ fontSize: '2rem', fontWeight: 800, marginBottom: '8px' }}>Active</p>
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginBottom: '24px' }}>Your organization is currently receiving community mutual aid funds.</p>
            <button className="btn-primary" style={{ width: '100%' }}>Manage Funds</button>
          </div>
        )}
        {orgType === 'business' && (
          <div className="glass-card" style={{ padding: '24px' }}>
            <h2 style={{ fontSize: '1.2rem', marginBottom: '16px' }}>Sponsor Your Listing</h2>
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.9rem', marginBottom: '24px' }}>Boost your visibility in the neighborhood directory by sponsoring your local listing.</p>
            <button className="btn-primary" style={{ width: '100%' }}>Boost Visibility</button>
          </div>
        )}
      </div>
    </div>
  );
}
