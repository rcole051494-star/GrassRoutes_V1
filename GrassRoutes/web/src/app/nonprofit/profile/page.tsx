import styles from '../nonprofit.module.css';

export default function NonProfitProfile() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Organization Profile</h1>
          <p>Update how your organization appears in the App Directory and Map.</p>
        </div>
        <button className={styles.primaryButton}>Save Changes</button>
      </div>

      <div className={styles.card}>
        <h2>Public Organization Information</h2>
        
        <div className={styles.formGroup}>
          <label>Organization Name</label>
          <input type="text" defaultValue="Broad Street Food Pantry" />
        </div>

        <div className={styles.formGroup}>
          <label>Mission Statement / Description</label>
          <textarea 
            rows={3} 
            defaultValue="Providing fresh groceries and canned goods for families in need. Open Tuesdays and Thursdays 9AM-2PM."
          />
        </div>

        <div className={styles.formRow}>
          <div className={styles.formGroup}>
            <label>Category</label>
            <select defaultValue="em_food">
              <option value="em_food">Emergency Resources &gt; Food Resources</option>
              <option value="cc">Community Centers & Public Services</option>
            </select>
          </div>
          
          <div className={styles.formGroup}>
            <label>Neighborhood</label>
            <select defaultValue="Center City">
              <option value="Center City">Center City</option>
              <option value="North Philly">North Philly</option>
            </select>
          </div>
        </div>

        <div className={styles.formRow}>
          <div className={styles.formGroup}>
            <label>Street Address (For Map Pin)</label>
            <input type="text" defaultValue="789 Broad St, Philadelphia, PA 19123" />
          </div>
          
          <div className={styles.formGroup}>
            <label>Public Phone Number</label>
            <input type="text" defaultValue="(215) 555-0200" />
          </div>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Community Needs & Status</h2>
        
        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          {/* Volunteer Toggle */}
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '16px', backgroundColor: '#f8fafc', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
            <div>
              <div style={{ fontWeight: 600, fontSize: '16px', color: '#0f172a' }}>Accepting Volunteers</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>Adds a "Volunteer" badge and button to your directory profile.</div>
            </div>
            <div style={{ width: '44px', height: '24px', backgroundColor: '#0ea5e9', borderRadius: '12px', padding: '2px', cursor: 'pointer' }}>
              <div style={{ width: '20px', height: '20px', backgroundColor: 'white', borderRadius: '50%', float: 'right' }} />
            </div>
          </div>

          {/* Donations Toggle */}
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '16px', backgroundColor: '#f8fafc', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
            <div>
              <div style={{ fontWeight: 600, fontSize: '16px', color: '#0f172a' }}>Accepting Financial Donations</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>Enables secure Stripe checkout directly from your profile.</div>
            </div>
            <div style={{ width: '44px', height: '24px', backgroundColor: '#10b981', borderRadius: '12px', padding: '2px', cursor: 'pointer' }}>
              <div style={{ width: '20px', height: '20px', backgroundColor: 'white', borderRadius: '50%', float: 'right' }} />
            </div>
          </div>

          {/* Secure DMs Toggle */}
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '16px', backgroundColor: '#f8fafc', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
            <div>
              <div style={{ fontWeight: 600, fontSize: '16px', color: '#0f172a' }}>Accept "Get Help" Direct Messages</div>
              <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>Allow neighbors in need to message you securely and anonymously.</div>
            </div>
            <div style={{ width: '44px', height: '24px', backgroundColor: '#0ea5e9', borderRadius: '12px', padding: '2px', cursor: 'pointer' }}>
              <div style={{ width: '20px', height: '20px', backgroundColor: 'white', borderRadius: '50%', float: 'right' }} />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
