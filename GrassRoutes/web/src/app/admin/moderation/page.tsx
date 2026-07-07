import styles from '../admin.module.css';
import { AlertTriangle, Check, Trash2, Ban } from 'lucide-react';

export default function ModerationQueue() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Moderation Queue</h1>
          <p>Review user reports and flagged content from the community feed.</p>
        </div>
      </div>

      <div className={styles.modGrid}>
        {[
          {
            id: 'report-1',
            type: 'Spam',
            reporter: 'Anonymous User (South Philly)',
            content: 'CLICK HERE TO EARN $500/DAY WORKING FROM HOME!!!! https://spam-link.com',
            author: 'Anonymous User (Kensington)'
          },
          {
            id: 'report-2',
            type: 'Harassment',
            reporter: 'Anonymous User (Fishtown)',
            content: 'You guys are absolutely terrible, I hate everyone in this neighborhood group.',
            author: 'Anonymous User (Fishtown)'
          },
          {
            id: 'report-3',
            type: 'Off-Topic',
            reporter: 'Anonymous User (Center City)',
            content: 'Does anyone know what time the Eagles play tomorrow?',
            author: 'Anonymous User (South Philly)'
          }
        ].map(report => (
          <div key={report.id} className={styles.modCard}>
            <div className={styles.modHeader}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <AlertTriangle size={16} />
                <span>Flagged for: {report.type}</span>
              </div>
              <span style={{ color: '#64748b', fontSize: '12px' }}>Reported by {report.reporter}</span>
            </div>
            <div className={styles.modContent}>
              <div style={{ marginBottom: '12px', fontSize: '12px', color: '#64748b' }}>
                Posted by {report.author}
              </div>
              <div className={styles.modPost}>
                {report.content}
              </div>
              <div className={styles.modActions}>
                <button className={styles.btnApprove} title="Keep Post (Dismiss Report)">
                  <Check size={18} style={{ marginRight: '8px', verticalAlign: 'middle' }} />
                  Dismiss Report
                </button>
                <button className={styles.btnReject} title="Delete Post">
                  <Trash2 size={18} style={{ marginRight: '8px', verticalAlign: 'middle' }} />
                  Remove Post
                </button>
              </div>
              <div style={{ marginTop: '12px', textAlign: 'center' }}>
                <button className={styles.iconBtn} style={{ color: '#ef4444', fontSize: '12px', display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
                  <Ban size={14} /> Ban User
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
