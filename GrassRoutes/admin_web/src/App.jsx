import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import Layout from './components/Layout';
import Dashboard from './pages/Dashboard';
import DirectoryManager from './pages/DirectoryManager';
import FinancialReports from './pages/FinancialReports';
import MutualAidAdmin from './pages/MutualAidAdmin';

function App() {
  return (
    <Router>
      <Routes>
        <Route path="/" element={<Layout />}>
          <Route index element={<Dashboard />} />
          <Route path="directory" element={<DirectoryManager />} />
          <Route path="financials" element={<FinancialReports />} />
          <Route path="mutual-aid" element={<MutualAidAdmin />} />
        </Route>
      </Routes>
    </Router>
  );
}

export default App;
