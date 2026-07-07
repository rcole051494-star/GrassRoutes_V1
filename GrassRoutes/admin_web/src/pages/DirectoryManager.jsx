import { useState, useEffect } from 'react';
import { Plus, Edit2, Trash2, Search, Store } from 'lucide-react';
import { db } from '../firebase';
import { collection, onSnapshot, addDoc, deleteDoc, doc } from 'firebase/firestore';

export default function DirectoryManager() {
  const [categories, setCategories] = useState([]);
  const [newCatName, setNewCatName] = useState('');

  useEffect(() => {
    const unsubscribe = onSnapshot(collection(db, 'directory_categories'), (snapshot) => {
      const cats = snapshot.docs.map(doc => ({
        id: doc.id,
        ...doc.data()
      }));
      setCategories(cats);
    });

    return () => unsubscribe();
  }, []);

  const handleAddCategory = async () => {
    if (!newCatName.trim()) return;
    try {
      await addDoc(collection(db, 'directory_categories'), {
        name: newCatName,
        subcategories: []
      });
      setNewCatName('');
    } catch (e) {
      console.error("Error adding document: ", e);
    }
  };

  const handleDelete = async (id) => {
    if (window.confirm("Are you sure you want to delete this category?")) {
      await deleteDoc(doc(db, 'directory_categories', id));
    }
  };

  return (
    <div>
      <header style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '40px' }}>
        <div>
          <h1>Directory Management</h1>
          <p style={{ color: 'var(--text-secondary)', marginTop: '8px' }}>Manage categories and listings in the neighborhood guide.</p>
        </div>
        <div style={{ display: 'flex', gap: '8px' }}>
          <input 
            type="text" 
            className="input-field" 
            placeholder="New Category Name" 
            value={newCatName} 
            onChange={(e) => setNewCatName(e.target.value)}
          />
          <button className="btn-primary" onClick={handleAddCategory} style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Plus size={18} /> Add
          </button>
        </div>
      </header>

      <div className="glass-card" style={{ padding: '24px', marginBottom: '24px' }}>
        <div style={{ display: 'flex', gap: '16px', marginBottom: '24px' }}>
          <div style={{ flex: 1, position: 'relative' }}>
            <Search size={18} style={{ position: 'absolute', left: '16px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-tertiary)' }} />
            <input 
              type="text" 
              placeholder="Search categories..." 
              className="input-field"
              style={{ paddingLeft: '44px' }}
            />
          </div>
        </div>

        <div className="data-table-container">
          <table className="data-table">
            <thead>
              <tr>
                <th>Category Name</th>
                <th>Status</th>
                <th style={{ textAlign: 'right' }}>Actions</th>
              </tr>
            </thead>
            <tbody>
              {categories.map((cat) => (
                <tr key={cat.id}>
                  <td>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                      <div style={{ padding: '8px', background: 'rgba(255,255,255,0.05)', borderRadius: '8px' }}>
                        <Store size={16} color="var(--secondary)" />
                      </div>
                      <span style={{ fontWeight: 500 }}>{cat.name}</span>
                    </div>
                  </td>
                  <td><span className="badge badge-green">Active</span></td>
                  <td style={{ textAlign: 'right' }}>
                    <button style={{ background: 'transparent', color: 'var(--text-secondary)', padding: '8px', marginRight: '8px' }}><Edit2 size={16} /></button>
                    <button onClick={() => handleDelete(cat.id)} style={{ background: 'transparent', color: 'var(--danger)', padding: '8px', cursor: 'pointer' }}><Trash2 size={16} /></button>
                  </td>
                </tr>
              ))}
              {categories.length === 0 && (
                <tr>
                  <td colSpan="3" style={{ textAlign: 'center', color: 'var(--text-tertiary)' }}>No categories found in Firestore.</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
