import { MessageSquare, Send } from 'lucide-react';

export default function Inbox() {
  return (
    <div style={{ height: 'calc(100vh - 80px)', display: 'flex', flexDirection: 'column' }}>
      <header style={{ marginBottom: '24px' }}>
        <h1>Organization Inbox</h1>
        <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>
          Secure, encrypted messages from community members.
        </p>
      </header>

      <div className="glass-card" style={{ flex: 1, display: 'grid', gridTemplateColumns: '300px 1fr', overflow: 'hidden' }}>
        <div style={{ borderRight: '1px solid var(--border-color)', display: 'flex', flexDirection: 'column' }}>
          <div style={{ padding: '16px', borderBottom: '1px solid var(--border-color)' }}>
            <input type="text" className="input-field" placeholder="Search messages..." />
          </div>
          <div style={{ flex: 1, overflowY: 'auto' }}>
            {/* Active Chat Item */}
            <div style={{ padding: '16px', borderBottom: '1px solid var(--border-color)', background: 'rgba(255,255,255,0.05)', cursor: 'pointer' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '4px' }}>
                <h4 style={{ fontWeight: 600 }}>Neighbor #402</h4>
                <span style={{ fontSize: '0.75rem', color: 'var(--text-tertiary)' }}>10m ago</span>
              </div>
              <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                Are you guys open this Sunday for the market?
              </p>
            </div>
            {/* Read Chat Item */}
            <div style={{ padding: '16px', borderBottom: '1px solid var(--border-color)', cursor: 'pointer' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '4px' }}>
                <h4 style={{ fontWeight: 500, color: 'var(--text-secondary)' }}>Neighbor #112</h4>
                <span style={{ fontSize: '0.75rem', color: 'var(--text-tertiary)' }}>Yesterday</span>
              </div>
              <p style={{ fontSize: '0.85rem', color: 'var(--text-tertiary)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                Thanks so much for the help!
              </p>
            </div>
          </div>
        </div>

        <div style={{ display: 'flex', flexDirection: 'column' }}>
          <div style={{ padding: '24px', borderBottom: '1px solid var(--border-color)' }}>
            <h3 style={{ marginBottom: '4px' }}>Chat with Neighbor #402</h3>
            <p style={{ fontSize: '0.85rem', color: 'var(--success)', display: 'flex', alignItems: 'center', gap: '6px' }}>
              <MessageSquare size={14} /> End-to-End Encrypted
            </p>
          </div>
          
          <div style={{ flex: 1, padding: '24px', overflowY: 'auto', display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div style={{ alignSelf: 'flex-start', background: 'rgba(255,255,255,0.05)', padding: '12px 16px', borderRadius: '16px', borderBottomLeftRadius: '4px', maxWidth: '80%' }}>
              <p>Hello! Are you guys open this Sunday for the local market? I wanted to stop by and drop off some donations.</p>
            </div>
          </div>

          <div style={{ padding: '16px', borderTop: '1px solid var(--border-color)' }}>
            <div style={{ display: 'flex', gap: '12px' }}>
              <input type="text" className="input-field" placeholder="Type an encrypted reply..." />
              <button className="btn-primary" style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '12px', borderRadius: '12px' }}>
                <Send size={18} />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
