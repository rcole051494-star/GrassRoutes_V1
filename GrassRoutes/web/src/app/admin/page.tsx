import styles from './admin.module.css';
import { Users, FileText, AlertOctagon, TrendingUp } from 'lucide-react';

export default function AdminOverview() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Dashboard Overview</h1>
          <p>Welcome back, System Admin. Here's what's happening today.</p>
        </div>
      </div>

      <div className={styles.statsGrid}>
        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Total Active Users</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#dbeafe', color: '#3b82f6' }}>
              <Users size={20} />
            </div>
          </div>
          <div className={styles.statValue}>12,482</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>+14.2% from last month</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Directory Listings</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#d1fae5', color: '#10b981' }}>
              <FileText size={20} />
            </div>
          </div>
          <div className={styles.statValue}>487</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>+5 added this week</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Active Reports</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#fee2e2', color: '#ef4444' }}>
              <AlertOctagon size={20} />
            </div>
          </div>
          <div className={styles.statValue}>12</div>
          <div className={`${styles.statTrend} ${styles.trendDown}`}>Requires moderation</div>
        </div>

        <div className={styles.statCard}>
          <div className={styles.statHeader}>
            <span>Engagement Rate</span>
            <div className={styles.statIcon} style={{ backgroundColor: '#f3e8ff', color: '#a855f7' }}>
              <TrendingUp size={20} />
            </div>
          </div>
          <div className={styles.statValue}>68%</div>
          <div className={`${styles.statTrend} ${styles.trendUp}`}>+2.4% from yesterday</div>
        </div>
      </div>

      <div className={styles.tableContainer}>
        <div className={styles.tableHeader}>
          <h3>Recent Signups</h3>
        </div>
        <table className={styles.table}>
          <thead>
            <tr>
              <th>Neighborhood</th>
              <th>Status</th>
              <th>Joined Date</th>
            </tr>
          </thead>
          <tbody>
            {[
              { id: '1', n: 'South Philly', status: 'Anonymous', date: 'Just now' },
              { id: '2', n: 'Fishtown', status: 'Anonymous', date: '5 mins ago' },
              { id: '3', n: 'Center City', status: 'Anonymous', date: '1 hour ago' },
              { id: '4', n: 'Kensington', status: 'Anonymous', date: '3 hours ago' },
            ].map(user => (
              <tr key={user.id} className={styles.tableRow}>
                <td>{user.n}</td>
                <td><span className={`${styles.badge} ${styles.badgeGreen}`}>{user.status}</span></td>
                <td><span style={{ color: '#64748b' }}>{user.date}</span></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
