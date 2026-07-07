import Link from 'next/link';
import { LayoutDashboard, BookOpen, ShieldAlert, Settings, LogOut, Search } from 'lucide-react';
import styles from './admin.module.css';

export default function AdminLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className={styles.adminContainer}>
      {/* Sidebar Navigation */}
      <aside className={styles.sidebar}>
        <div className={styles.sidebarHeader}>
          <div className={styles.logo}>
            <span className={styles.logoIcon}>GR</span>
            <h2>Admin<span className={styles.light}>Portal</span></h2>
          </div>
        </div>

        <nav className={styles.sidebarNav}>
          <Link href="/admin" className={styles.navItem}>
            <LayoutDashboard size={20} />
            <span>Overview</span>
          </Link>
          <Link href="/admin/directory" className={styles.navItem}>
            <BookOpen size={20} />
            <span>Directory</span>
          </Link>
          <Link href="/admin/moderation" className={styles.navItem}>
            <ShieldAlert size={20} />
            <span>Moderation</span>
          </Link>
          <div className={styles.divider} />
          <Link href="#" className={styles.navItem}>
            <Settings size={20} />
            <span>Settings</span>
          </Link>
        </nav>

        <div className={styles.sidebarFooter}>
          <Link href="/" className={styles.logoutBtn}>
            <LogOut size={20} />
            <span>Exit to App</span>
          </Link>
        </div>
      </aside>

      {/* Main Content Area */}
      <main className={styles.mainContent}>
        {/* Top Header */}
        <header className={styles.topHeader}>
          <div className={styles.searchBar}>
            <Search size={18} className={styles.searchIcon} />
            <input type="text" placeholder="Search resources, users, or reports..." />
          </div>
          <div className={styles.userProfile}>
            <div className={styles.avatar}>A</div>
            <span>System Admin</span>
          </div>
        </header>

        {/* Page Content */}
        <div className={styles.pageContentWrapper}>
          {children}
        </div>
      </main>
    </div>
  );
}
