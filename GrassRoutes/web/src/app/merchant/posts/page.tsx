'use client';
import { useState } from 'react';
import styles from '../merchant.module.css';
import { Send, Tag } from 'lucide-react';

export default function MerchantPosts() {
  const [promoCode, setPromoCode] = useState('GRASSROOTS25');
  const [promoDesc, setPromoDesc] = useState('25% off your entire order when you show this at the register.');

  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Posts & Promos</h1>
          <p>Publish updates and app-exclusive promotions to the GrassRoutes Community Feed.</p>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Create App-Exclusive Promotion</h2>
        <div className={styles.promoBuilder}>
          {/* Builder Form */}
          <div className={styles.promoForm}>
            <div className={styles.formGroup}>
              <label>Promo / Discount Code</label>
              <input 
                type="text" 
                value={promoCode}
                onChange={(e) => setPromoCode(e.target.value.toUpperCase())}
                placeholder="e.g. HALFOFF" 
              />
            </div>
            <div className={styles.formGroup}>
              <label>Offer Details</label>
              <textarea 
                rows={3} 
                value={promoDesc}
                onChange={(e) => setPromoDesc(e.target.value)}
                placeholder="Describe the promotion..."
              />
            </div>
            
            <div style={{ marginTop: '24px' }}>
              <button className={styles.primaryButton}>
                <Send size={18} />
                Publish to Community Feed
              </button>
            </div>
          </div>

          {/* Live Mobile Preview */}
          <div>
            <label style={{ display: 'block', fontWeight: 600, marginBottom: '8px', color: '#334155', fontSize: '14px' }}>
              Live App Preview
            </label>
            <div className={styles.promoPreview}>
              <div className={styles.previewHeader}>
                <div className={styles.previewAvatar}></div>
                <div>
                  <div className={styles.previewName}>Philly Coffee Roasters</div>
                  <div className={styles.previewLocation}>Local Business • Center City</div>
                </div>
              </div>
              <div className={styles.previewBody}>
                Hey neighbors! We are running an exclusive promo just for the GrassRoutes community this week. Come grab a coffee on us!
              </div>
              <div className={styles.previewCoupon}>
                <Tag size={20} color="#059669" style={{ marginBottom: '8px' }} />
                <div className={styles.previewCouponCode}>{promoCode || 'ENTER CODE'}</div>
                <div className={styles.previewCouponDesc}>{promoDesc || 'Enter offer details'}</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Past Posts & Promos</h2>
        <table className={styles.table} style={{ marginTop: '16px' }}>
          <thead>
            <tr>
              <th>Type</th>
              <th>Content Snippet</th>
              <th>Date Posted</th>
              <th>Reach</th>
            </tr>
          </thead>
          <tbody>
            <tr className={styles.tableRow}>
              <td><span className={`${styles.badge} ${styles.badgeGreen}`}>Promotion</span></td>
              <td>2-for-1 espresso until noon...</td>
              <td>Oct 12, 2026</td>
              <td>842 views</td>
            </tr>
            <tr className={styles.tableRow}>
              <td><span className={`${styles.badge} ${styles.badgeBlue}`}>Standard Update</span></td>
              <td>We are closing early today due...</td>
              <td>Oct 10, 2026</td>
              <td>1.2k views</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  );
}
