import Link from 'next/link';
import { LayoutDashboard, HeartHandshake, Megaphone, Settings, LogOut } from 'lucide-react';
import styles from './nonprofit.module.css';

export default function NonProfitLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className={styles.container}>
      {/* Sidebar Navigation */}
      <aside className={styles.sidebar}>
        <div className={styles.sidebarHeader}>
          <div className={styles.logo}>
            <h2 className={styles.orgName}>Broad Street Pantry</h2>
            <span className={styles.portalLabel}>Community Partner</span>
          </div>
        </div>

        <nav className={styles.sidebarNav}>
          <Link href="/nonprofit" className={styles.navItem}>
            <LayoutDashboard size={20} />
            <span>Impact Overview</span>
          </Link>
          <Link href="/nonprofit/profile" className={styles.navItem}>
            <HeartHandshake size={20} />
            <span>Organization Profile</span>
          </Link>
          <Link href="/nonprofit/posts" className={styles.navItem}>
            <Megaphone size={20} />
            <span>Action Alerts</span>
          </Link>
          <div className={styles.divider} />
          <Link href="#" className={styles.navItem}>
            <Settings size={20} />
            <span>Account Settings</span>
          </Link>
        </nav>

        <div className={styles.sidebarFooter}>
          <Link href="/" className={styles.logoutBtn}>
            <LogOut size={20} />
            <span>Log Out</span>
          </Link>
        </div>
      </aside>

      {/* Main Content Area */}
      <main className={styles.mainContent}>
        {/* Top Header */}
        <header className={styles.topHeader}>
          <div className={styles.quickActions}>
            <Link href="/nonprofit/posts" style={{textDecoration: 'none'}}>
              <button className={styles.primaryButton}>Broadcast Alert</button>
            </Link>
          </div>
          <div className={styles.userProfile}>
            <div className={styles.avatar}>BS</div>
            <span>Coordinator</span>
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
