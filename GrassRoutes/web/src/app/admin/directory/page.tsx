import styles from '../admin.module.css';
import { Plus, Edit2, Trash2 } from 'lucide-react';

export default function DirectoryManagement() {
  return (
    <div>
      <div className={styles.pageHeader}>
        <div>
          <h1>Directory Management</h1>
          <p>Add, edit, or remove resources from the community directory.</p>
        </div>
        <button className={styles.primaryButton}>
          <Plus size={18} />
          <span>Add New Listing</span>
        </button>
      </div>

      <div className={styles.tableContainer}>
        <div className={styles.tableHeader}>
          <h3>Active Listings</h3>
        </div>
        <table className={styles.table}>
          <thead>
            <tr>
              <th>Name</th>
              <th>Category</th>
              <th>Neighborhood</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {[
              { id: '1', name: 'South Philly Community Center', cat: 'Community Centers', n: 'South Philly', status: 'Active' },
              { id: '2', name: 'Fishtown Library', cat: 'Public Services', n: 'Fishtown', status: 'Active' },
              { id: '3', name: 'Broad Street Food Pantry', cat: 'Emergency Resources', n: 'Center City', status: 'Active' },
              { id: '4', name: 'Philly Rent Assist', cat: 'Emergency Resources', n: 'All', status: 'Under Review' },
              { id: '5', name: 'Schuylkill River Runners', cat: 'Social Groups', n: 'Center City', status: 'Active' },
            ].map(listing => (
              <tr key={listing.id} className={styles.tableRow}>
                <td style={{ fontWeight: 500 }}>{listing.name}</td>
                <td>{listing.cat}</td>
                <td>{listing.n}</td>
                <td>
                  <span className={`${styles.badge} ${listing.status === 'Active' ? styles.badgeGreen : styles.badgeBlue}`}>
                    {listing.status}
                  </span>
                </td>
                <td>
                  <div className={styles.actionCell}>
                    <button className={styles.iconBtn} title="Edit"><Edit2 size={16} /></button>
                    <button className={styles.iconBtn} title="Delete" style={{ color: '#ef4444' }}><Trash2 size={16} /></button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
