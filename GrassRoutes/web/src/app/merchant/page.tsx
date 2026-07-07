import styles from './merchant.module.css';
import { Eye, MapPin, MessageSquare, Megaphone } from 'lucide-react';

export default function MerchantOverview() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Analytics Overview</h1>
          <p>See how your neighborhood is interacting with your business this week.</p>
        </div>
      </div>

      <div className={styles.statsGrid}>
        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Profile Views</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#dbeafe', color: '#3b82f6' }}>
              <Eye size={20} />
            </div>
          </div>
          <div className={styles.statValue}>482</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>+12% from last week</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>"Show on Map" Clicks</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#d1fae5', color: '#10b981' }}>
              <MapPin size={20} />
            </div>
          </div>
          <div className={styles.statValue}>89</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>+5% from last week</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Secure DMs Received</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#f3e8ff', color: '#a855f7' }}>
              <MessageSquare size={20} />
            </div>
          </div>
          <div className={styles.statValue}>14</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>3 Unread Messages</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Feed Post Reach</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#fee2e2', color: '#ef4444' }}>
              <Megaphone size={20} />
            </div>
          </div>
          <div className={styles.statValue}>1.2k</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>Highly active today</div>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Recent Activity Feed</h2>
        <ul style={{ listStyle: 'none', padding: 0, margin: 0 }}>
          <li style={{ padding: '16px 0', borderBottom: '1px solid #e2e8f0', display: 'flex', gap: '12px' }}>
            <div style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: '#10b981', marginTop: '6px' }} />
            <div>
              <div style={{ fontWeight: 600 }}>New Secure DM Received</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>An anonymous neighbor sent you a message about your espresso promo.</div>
              <div style={{ color: '#94a3b8', fontSize: '12px', marginTop: '4px' }}>2 hours ago</div>
            </div>
          </li>
          <li style={{ padding: '16px 0', borderBottom: '1px solid #e2e8f0', display: 'flex', gap: '12px' }}>
            <div style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: '#3b82f6', marginTop: '6px' }} />
            <div>
              <div style={{ fontWeight: 600 }}>Map Click Milestone</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>Your profile was clicked on the map 50 times this week.</div>
              <div style={{ color: '#94a3b8', fontSize: '12px', marginTop: '4px' }}>Yesterday</div>
            </div>
          </li>
        </ul>
      </div>
    </div>
  );
}
