'use client';
import { useState } from 'react';
import styles from '../nonprofit.module.css';
import { Send, Users, Package } from 'lucide-react';

export default function NonProfitPosts() {
  const [postType, setPostType] = useState<'volunteer' | 'resource'>('volunteer');
  const [postTitle, setPostTitle] = useState('Weekend Cleanup Volunteers Needed');
  const [postDesc, setPostDesc] = useState('We are doing a massive neighborhood cleanup this Saturday starting at 9 AM. Gloves and bags provided!');

  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Action Alerts</h1>
          <p>Broadcast volunteer requests or available resources to the Community Feed.</p>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Create Action Alert</h2>
        
        {/* Post Type Toggles */}
        <div style={{ display: 'flex', gap: '16px', marginBottom: '24px' }}>
          <button 
            onClick={() => { setPostType('volunteer'); setPostTitle(''); setPostDesc(''); }}
            style={{ 
              flex: 1, 
              padding: '16px', 
              borderRadius: '8px', 
              border: `2px solid ${postType === 'volunteer' ? '#0ea5e9' : '#e2e8f0'}`,
              backgroundColor: postType === 'volunteer' ? '#f0f9ff' : 'white',
              cursor: 'pointer',
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              gap: '8px'
            }}
          >
            <Users size={24} color={postType === 'volunteer' ? '#0ea5e9' : '#94a3b8'} />
            <span style={{ fontWeight: 600, color: postType === 'volunteer' ? '#0284c7' : '#64748b' }}>Request Volunteers</span>
          </button>
          
          <button 
            onClick={() => { setPostType('resource'); setPostTitle(''); setPostDesc(''); }}
            style={{ 
              flex: 1, 
              padding: '16px', 
              borderRadius: '8px', 
              border: `2px solid ${postType === 'resource' ? '#10b981' : '#e2e8f0'}`,
              backgroundColor: postType === 'resource' ? '#ecfdf5' : 'white',
              cursor: 'pointer',
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              gap: '8px'
            }}
          >
            <Package size={24} color={postType === 'resource' ? '#10b981' : '#94a3b8'} />
            <span style={{ fontWeight: 600, color: postType === 'resource' ? '#065f46' : '#64748b' }}>Broadcast Resource</span>
          </button>
        </div>

        <div className={styles.actionBuilder}>
          {/* Builder Form */}
          <div className={styles.actionForm}>
            <div className={styles.formGroup}>
              <label>Headline</label>
              <input 
                type="text" 
                value={postTitle}
                onChange={(e) => setPostTitle(e.target.value)}
                placeholder={postType === 'volunteer' ? "e.g. Volunteers needed for weekend event" : "e.g. Fresh produce available today"} 
              />
            </div>
            <div className={styles.formGroup}>
              <label>Details</label>
              <textarea 
                rows={4} 
                value={postDesc}
                onChange={(e) => setPostDesc(e.target.value)}
                placeholder="Provide details, times, and instructions..."
              />
            </div>
            
            <div style={{ marginTop: '24px' }}>
              <button className={styles.primaryButton} style={{ backgroundColor: postType === 'volunteer' ? '#0ea5e9' : '#10b981' }}>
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
            <div className={styles.actionPreview}>
              <div className={styles.previewHeader}>
                <div className={styles.previewAvatar}>BS</div>
                <div>
                  <div className={styles.previewName}>Broad Street Pantry</div>
                  <div className={styles.previewLocation}>Community Center • Center City</div>
                </div>
              </div>
              <div className={styles.previewBody}>
                <div style={{ fontWeight: 800, fontSize: '16px', marginBottom: '8px' }}>
                  {postTitle || 'Alert Headline'}
                </div>
                <div>
                  {postDesc || 'Details of the alert will appear here in the community feed.'}
                </div>
              </div>
              
              {/* Dynamic Call to Action Button */}
              {postType === 'volunteer' ? (
                <div className={`${styles.previewButton} ${styles.btnVolunteer}`}>
                  Sign Up to Volunteer
                </div>
              ) : (
                <div className={`${styles.previewButton} ${styles.btnResource}`}>
                  Get Directions to Resource
                </div>
              )}
            </div>
          </div>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Past Action Alerts</h2>
        <table className={styles.table} style={{ marginTop: '16px' }}>
          <thead>
            <tr>
              <th>Type</th>
              <th>Headline</th>
              <th>Date Posted</th>
              <th>Impact</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td><span style={{ backgroundColor: '#e0f2fe', color: '#0369a1', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: 'bold' }}>Volunteer</span></td>
              <td>Thanksgiving Prep Help</td>
              <td>Nov 20, 2025</td>
              <td>12 Signups</td>
            </tr>
            <tr>
              <td><span style={{ backgroundColor: '#d1fae5', color: '#047857', padding: '4px 8px', borderRadius: '4px', fontSize: '12px', fontWeight: 'bold' }}>Resource</span></td>
              <td>Winter Coats Available</td>
              <td>Dec 1, 2025</td>
              <td>48 Views</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  );
}
