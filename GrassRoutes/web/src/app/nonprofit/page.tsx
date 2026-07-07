import styles from './nonprofit.module.css';
import { Heart, Users, MessageSquare, Megaphone } from 'lucide-react';

export default function NonProfitOverview() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Community Impact</h1>
          <p>See how your organization is helping the neighborhood this month.</p>
        </div>
      </div>

      <div className={styles.statsGrid}>
        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Donations Received</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#d1fae5', color: '#10b981' }}>
              <Heart size={20} />
            </div>
          </div>
          <div className={styles.statValue}>$1,240</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>+ $400 from last month</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Volunteer Signups</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#e0f2fe', color: '#0ea5e9' }}>
              <Users size={20} />
            </div>
          </div>
          <div className={styles.statValue}>42</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>Ready to mobilize</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>"Get Help" Requests</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#f3e8ff', color: '#a855f7' }}>
              <MessageSquare size={20} />
            </div>
          </div>
          <div className={styles.statValue}>8</div>
          <div className={`${styles.statTrend} ${styles.trendNeutral}`}>2 Unread Messages</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Resource Alert Reach</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#ffedd5', color: '#f97316' }}>
              <Megaphone size={20} />
            </div>
          </div>
          <div className={styles.statValue}>3.4k</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>Neighbors notified</div>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Recent Community Activity</h2>
        <ul style={{ listStyle: 'none', padding: 0, margin: 0 }}>
          <li style={{ padding: '16px 0', borderBottom: '1px solid #e2e8f0', display: 'flex', gap: '12px' }}>
            <div style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: '#10b981', marginTop: '6px' }} />
            <div>
              <div style={{ fontWeight: 600 }}>New Donation Received</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>An anonymous neighbor in Center City donated $50.00.</div>
              <div style={{ color: '#94a3b8', fontSize: '12px', marginTop: '4px' }}>1 hour ago</div>
            </div>
          </li>
          <li style={{ padding: '16px 0', borderBottom: '1px solid #e2e8f0', display: 'flex', gap: '12px' }}>
            <div style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: '#0ea5e9', marginTop: '6px' }} />
            <div>
              <div style={{ fontWeight: 600 }}>Volunteer Signup</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>Someone from North Philly offered to help with your food drive this Saturday.</div>
              <div style={{ color: '#94a3b8', fontSize: '12px', marginTop: '4px' }}>3 hours ago</div>
            </div>
          </li>
        </ul>
      </div>
    </div>
  );
}
