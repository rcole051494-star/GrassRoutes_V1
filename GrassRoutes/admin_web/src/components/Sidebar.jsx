import { NavLink } from 'react-router-dom';
import { LayoutDashboard, Users, PieChart, HeartHandshake, Settings, LogOut } from 'lucide-react';

export default function Sidebar() {
  const navItems = [
    { name: 'Dashboard', path: '/', icon: LayoutDashboard },
    { name: 'Directory', path: '/directory', icon: Users },
    { name: 'Financials', path: '/financials', icon: PieChart },
    { name: 'Mutual Aid', path: '/mutual-aid', icon: HeartHandshake },
  ];

  return (
    <aside className="sidebar glass-panel">
      <div className="sidebar-header">
        <div className="sidebar-logo-icon">
          <HeartHandshake size={32} />
        </div>
        <div>
          <h2 style={{ fontSize: '1.2rem', margin: 0 }}>GrassRoutes</h2>
          <span style={{ fontSize: '0.75rem', color: 'var(--text-tertiary)', letterSpacing: '0.05em' }}>ADMIN PORTAL</span>
        </div>
      </div>

      <nav style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: '8px' }}>
        {navItems.map((item) => (
          <NavLink
            key={item.name}
            to={item.path}
            className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
          >
            <item.icon size={20} />
            {item.name}
          </NavLink>
        ))}
      </nav>

      <div style={{ marginTop: 'auto', borderTop: '1px solid var(--border-color)', paddingTop: '16px' }}>
        <button className="nav-item" style={{ width: '100%', background: 'transparent' }}>
          <Settings size={20} />
          Settings
        </button>
        <button className="nav-item" style={{ width: '100%', background: 'transparent', color: 'var(--danger)' }}>
          <LogOut size={20} />
          Log Out
        </button>
      </div>
    </aside>
  );
}
