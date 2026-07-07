import { NavLink } from 'react-router-dom';
import { LayoutDashboard, Store, MessageSquare, Settings, LogOut, ToggleLeft, ToggleRight } from 'lucide-react';
import { useOrg } from '../context/OrgContext';

export default function Sidebar() {
  const { orgType, setOrgType } = useOrg();

  const navItems = [
    { name: 'Dashboard', path: '/', icon: LayoutDashboard },
    { name: 'Profile Listing', path: '/listing', icon: Store },
    { name: 'Inbox', path: '/inbox', icon: MessageSquare },
  ];

  return (
    <aside className="sidebar glass-panel" style={{ borderTopLeftRadius: 0, borderBottomLeftRadius: 0, borderTop: 0, borderBottom: 0 }}>
      <div className="sidebar-header">
        <div className="sidebar-logo-icon">
          <Store size={32} />
        </div>
        <div>
          <h2 style={{ fontSize: '1.2rem', margin: 0 }}>GrassRoutes</h2>
          <span style={{ fontSize: '0.75rem', color: 'var(--text-tertiary)', letterSpacing: '0.05em', textTransform: 'uppercase' }}>
            {orgType === 'business' ? 'Business Portal' : 'Non-Profit Portal'}
          </span>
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
        <div style={{ padding: '12px 16px', background: 'rgba(255,255,255,0.03)', borderRadius: '12px', marginBottom: '16px' }}>
          <p style={{ fontSize: '0.75rem', color: 'var(--text-tertiary)', marginBottom: '8px', textTransform: 'uppercase', letterSpacing: '0.05em' }}>View Mode</p>
          <button 
            onClick={() => setOrgType(orgType === 'business' ? 'nonprofit' : 'business')}
            style={{ width: '100%', display: 'flex', alignItems: 'center', gap: '12px', background: 'transparent', color: 'var(--text-primary)', fontWeight: 500 }}
          >
            {orgType === 'business' ? <ToggleLeft size={24} color="var(--text-secondary)" /> : <ToggleRight size={24} color="var(--primary)" />}
            {orgType === 'business' ? 'Business' : 'Non-Profit'}
          </button>
        </div>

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
