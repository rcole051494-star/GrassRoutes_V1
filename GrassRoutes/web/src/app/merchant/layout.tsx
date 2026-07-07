import Link from 'next/link';
import { LayoutDashboard, Store, Megaphone, Settings, LogOut } from 'lucide-react';
import styles from './merchant.module.css';

export default function MerchantLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className={styles.merchantContainer}>
      {/* Sidebar Navigation */}
      <aside className={styles.sidebar}>
        <div className={styles.sidebarHeader}>
          <div className={styles.logo}>
            <h2 className={styles.businessName}>Philly Coffee Roasters</h2>
            <span className={styles.portalLabel}>Merchant Portal</span>
          </div>
        </div>

        <nav className={styles.sidebarNav}>
          <Link href="/merchant" className={styles.navItem}>
            <LayoutDashboard size={20} />
            <span>Analytics Overview</span>
          </Link>
          <Link href="/merchant/profile" className={styles.navItem}>
            <Store size={20} />
            <span>Directory Profile</span>
          </Link>
          <Link href="/merchant/posts" className={styles.navItem}>
            <Megaphone size={20} />
            <span>Posts & Promos</span>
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
            <Link href="/merchant/posts" style={{textDecoration: 'none'}}>
              <button className={styles.primaryButton}>New Promotion</button>
            </Link>
          </div>
          <div className={styles.userProfile}>
            <div className={styles.avatar}>PC</div>
            <span>Admin</span>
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
