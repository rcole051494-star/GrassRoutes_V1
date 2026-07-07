import { useState, useEffect } from 'react';
import { db } from '../firebase';
import { doc, getDoc, setDoc } from 'firebase/firestore';

export default function ListingManager() {
  const orgDocId = 'org_demo_1'; // Hardcoded for demo until Auth is implemented
  
  const [formData, setFormData] = useState({
    name: 'South Philly Food Co-op',
    description: 'A community-owned grocery store providing fresh, local, and sustainable foods.',
    address: '2031 S Juniper St, Philadelphia',
    phone: '(215) 333-4444',
    canDM: true,
    categoryId: 'small_businesses'
  });

  useEffect(() => {
    const fetchListing = async () => {
      const docRef = doc(db, 'directory_listings', orgDocId);
      const docSnap = await getDoc(docRef);
      if (docSnap.exists()) {
        setFormData(docSnap.data());
      }
    };
    fetchListing();
  }, []);

  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: type === 'checkbox' ? checked : value
    }));
  };

  const handleSave = async (e) => {
    e.preventDefault();
    try {
      await setDoc(doc(db, 'directory_listings', orgDocId), formData, { merge: true });
      alert("Profile Saved to Firebase!");
    } catch (err) {
      console.error(err);
      alert("Failed to save.");
    }
  };

  return (
    <div style={{ maxWidth: '800px' }}>
      <header style={{ marginBottom: '40px' }}>
        <h1>Profile Listing</h1>
        <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>
          Update how your organization appears in the local neighborhood directory.
        </p>
      </header>

      <div className="glass-card" style={{ padding: '32px' }}>
        <form onSubmit={handleSave}>
          <div className="form-group">
            <label className="form-label">Organization Name</label>
            <input name="name" type="text" className="input-field" value={formData.name} onChange={handleChange} />
          </div>

          <div className="form-group">
            <label className="form-label">Description</label>
            <textarea 
              name="description"
              className="input-field" 
              rows={4} 
              value={formData.description}
              onChange={handleChange}
            />
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px' }}>
            <div className="form-group">
              <label className="form-label">Address</label>
              <input name="address" type="text" className="input-field" value={formData.address} onChange={handleChange} />
            </div>
            <div className="form-group">
              <label className="form-label">Phone Number</label>
              <input name="phone" type="text" className="input-field" value={formData.phone} onChange={handleChange} />
            </div>
          </div>

          <div className="form-group">
            <label className="form-label" style={{ display: 'flex', alignItems: 'center', gap: '12px', cursor: 'pointer' }}>
              <input name="canDM" type="checkbox" checked={formData.canDM} onChange={handleChange} style={{ width: '18px', height: '18px' }} />
              Allow neighbors to send you direct messages (DMs)
            </label>
          </div>

          <div style={{ marginTop: '32px', display: 'flex', justifyContent: 'flex-end', gap: '16px' }}>
            <button type="button" className="btn-secondary">Discard Changes</button>
            <button type="submit" className="btn-primary">Save Profile</button>
          </div>
        </form>
      </div>
    </div>
  );
}
