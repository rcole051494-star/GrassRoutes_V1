import styles from '../merchant.module.css';

export default function MerchantProfile() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Directory Profile</h1>
          <p>Update how your business appears to the community in the App Directory and Map.</p>
        </div>
        <button className={styles.primaryButton}>Save Changes</button>
      </div>

      <div className={styles.card}>
        <h2>Public Business Information</h2>
        
        <div className={styles.formGroup}>
          <label>Business Name</label>
          <input type="text" defaultValue="Philly Coffee Roasters" />
        </div>

        <div className={styles.formGroup}>
          <label>Description (Shows on Listing Card)</label>
          <textarea 
            rows={3} 
            defaultValue="Locally sourced coffee and fresh pastries. Come hang out in our quiet work area or grab a latte to go."
          />
        </div>

        <div className={styles.formRow}>
          <div className={styles.formGroup}>
            <label>Category</label>
            <select defaultValue="sb_food">
              <option value="sb_food">Small Businesses &gt; Food & Drink</option>
              <option value="sb_retail">Small Businesses &gt; Retail</option>
            </select>
          </div>
          
          <div className={styles.formGroup}>
            <label>Neighborhood</label>
            <select defaultValue="Center City">
              <option value="Center City">Center City</option>
              <option value="South Philly">South Philly</option>
              <option value="Fishtown">Fishtown</option>
            </select>
          </div>
        </div>

        <div className={styles.formRow}>
          <div className={styles.formGroup}>
            <label>Street Address (For Map Pin)</label>
            <input type="text" defaultValue="222 Passyunk Ave, Philadelphia, PA 19147" />
          </div>
          
          <div className={styles.formGroup}>
            <label>Public Phone Number</label>
            <input type="text" defaultValue="(215) 555-0400" />
          </div>
        </div>
      </div>

      <div className={styles.card}>
        <h2>Communication Preferences</h2>
        
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '16px', backgroundColor: '#f8fafc', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
          <div>
            <div style={{ fontWeight: 600, fontSize: '16px', color: '#0f172a' }}>Accept Secure Direct Messages</div>
            <div style={{ color: '#64748b', fontSize: '14px', marginTop: '4px' }}>Allow users to securely message you from your Directory card.</div>
          </div>
          {/* Mock Toggle Switch */}
          <div style={{ width: '44px', height: '24px', backgroundColor: '#10b981', borderRadius: '12px', padding: '2px', cursor: 'pointer' }}>
            <div style={{ width: '20px', height: '20px', backgroundColor: 'white', borderRadius: '50%', float: 'right' }} />
          </div>
        </div>
      </div>
    </div>
  );
}
