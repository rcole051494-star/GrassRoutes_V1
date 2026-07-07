import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { OrgProvider } from './context/OrgContext';
import Layout from './components/Layout';
import Dashboard from './pages/Dashboard';
import ListingManager from './pages/ListingManager';
import Inbox from './pages/Inbox';

function App() {
  return (
    <OrgProvider>
      <Router>
        <Routes>
          <Route path="/" element={<Layout />}>
            <Route index element={<Dashboard />} />
            <Route path="listing" element={<ListingManager />} />
            <Route path="inbox" element={<Inbox />} />
          </Route>
        </Routes>
      </Router>
    </OrgProvider>
  );
}

export default App;
