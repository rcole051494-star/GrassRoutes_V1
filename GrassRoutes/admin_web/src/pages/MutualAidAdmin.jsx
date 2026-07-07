import { HeartHandshake, CheckCircle2, XCircle } from 'lucide-react';
import { useState, useEffect } from 'react';
import { db } from '../firebase';
import { collection, onSnapshot, doc, deleteDoc, updateDoc } from 'firebase/firestore';

export default function MutualAidAdmin() {
  const [requests, setRequests] = useState([]);

  useEffect(() => {
    const unsubscribe = onSnapshot(collection(db, 'mutual_aid_requests'), (snapshot) => {
      const reqs = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));
      setRequests(reqs);
    });

    return () => unsubscribe();
  }, []);

  const handleFund = async (req) => {
    // Basic simulate funding
    if (window.confirm(`Fund $${req.goalAmount - req.raisedAmount} from company pool to complete this request?`)) {
      await updateDoc(doc(db, 'mutual_aid_requests', req.id), {
        raisedAmount: req.goalAmount
      });
    }
  };

  const handleReject = async (id) => {
    if (window.confirm("Remove this mutual aid request?")) {
      await deleteDoc(doc(db, 'mutual_aid_requests', id));
    }
  };

  return (
    <div>
      <header style={{ marginBottom: '40px' }}>
        <h1>Mutual Aid Administration</h1>
        <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>Manage the company fund and oversee community aid requests.</p>
      </header>

      <div style={{
        background: 'linear-gradient(135deg, var(--primary), #059669)',
        borderRadius: '24px',
        padding: '32px',
        marginBottom: '40px',
        boxShadow: '0 20px 40px -10px rgba(74, 222, 128, 0.3)',
        color: '#000'
      }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '24px' }}>
          <h2 style={{ fontSize: '1.2rem' }}>Company Fund Balance</h2>
          <span className="badge" style={{ background: 'rgba(0,0,0,0.1)' }}>July 2026</span>
        </div>
        <p style={{ fontSize: '3rem', fontWeight: 800, letterSpacing: '-0.02em', marginBottom: '8px' }}>$2,450.00</p>
        <p style={{ opacity: 0.8, fontWeight: 500 }}>Out of $5,000.00 monthly allocation</p>
        
        <div style={{ marginTop: '32px', background: 'rgba(0,0,0,0.1)', height: '8px', borderRadius: '4px', overflow: 'hidden' }}>
          <div style={{ width: '49%', background: '#000', height: '100%' }}></div>
        </div>
      </div>

      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '24px' }}>
        <h2>Active Requests</h2>
        <span style={{ color: 'var(--text-tertiary)', fontSize: '0.9rem' }}>Showing {requests.length} requests</span>
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
        {requests.map((req) => (
          <div key={req.id} className="glass-card" style={{ padding: '24px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '16px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <div style={{ width: '40px', height: '40px', borderRadius: '20px', background: 'var(--primary)', color: '#000', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 'bold' }}>
                  {(req.authorName || 'A').charAt(0)}
                </div>
                <div>
                  <h3 style={{ fontSize: '1rem', marginBottom: '2px' }}>{req.authorName || 'Anonymous Neighbor'}</h3>
                  <p style={{ fontSize: '0.8rem', color: 'var(--text-tertiary)' }}>Active</p>
                </div>
              </div>
            </div>
            
            <h2 style={{ fontSize: '1.1rem', marginBottom: '16px' }}>{req.title}</h2>
            <p style={{ color: 'var(--text-secondary)', marginBottom: '16px', fontSize: '0.9rem' }}>{req.description}</p>
            
            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '8px', fontSize: '0.9rem' }}>
              <span style={{ color: 'var(--primary)', fontWeight: 'bold' }}>${req.raisedAmount || 0} raised</span>
              <span style={{ color: 'var(--text-secondary)' }}>of ${req.goalAmount}</span>
            </div>
            <div style={{ background: 'rgba(255,255,255,0.05)', height: '6px', borderRadius: '3px', overflow: 'hidden', marginBottom: '24px' }}>
              <div style={{ width: `${Math.min(((req.raisedAmount || 0) / req.goalAmount) * 100, 100)}%`, background: 'var(--primary)', height: '100%' }}></div>
            </div>

            <div style={{ display: 'flex', gap: '12px' }}>
              <button onClick={() => handleFund(req)} className="btn-primary" style={{ flex: 1, display: 'flex', justifyContent: 'center', alignItems: 'center', gap: '8px' }}>
                <HeartHandshake size={18} /> Fund from Pool
              </button>
              <button onClick={() => handleReject(req.id)} className="btn-danger" style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', gap: '8px' }}>
                <XCircle size={18} /> Reject
              </button>
            </div>
          </div>
        ))}
        {requests.length === 0 && (
          <p style={{ textAlign: 'center', color: 'var(--text-tertiary)', padding: '24px' }}>No active requests in Firestore.</p>
        )}
      </div>
    </div>
  );
}
