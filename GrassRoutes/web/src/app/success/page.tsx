"use client";

import { useSearchParams } from "next/navigation";
import { Suspense } from "react";

function SuccessContent() {
  const searchParams = useSearchParams();
  const sessionId = searchParams.get("session_id");

  return (
    <main style={styles.main}>
      <div style={styles.container}>
        {/* Animated checkmark */}
        <div style={styles.iconCircle}>
          <svg
            style={styles.checkIcon}
            viewBox="0 0 52 52"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <circle cx="26" cy="26" r="25" stroke="#4A7C59" strokeWidth="2" />
            <path
              d="M14.5 26L22 33.5L37.5 18"
              stroke="#4A7C59"
              strokeWidth="3"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
          </svg>
        </div>

        <h1 style={styles.title}>Payment Successful!</h1>
        <p style={styles.subtitle}>
          Your extra post credits have been added to your GrassRoutes account.
          Head back to the app to start posting!
        </p>

        {sessionId && (
          <p style={styles.sessionId}>
            Confirmation: <span style={styles.mono}>{sessionId.slice(0, 20)}...</span>
          </p>
        )}

        <div style={styles.card}>
          <div style={styles.cardRow}>
            <span style={styles.cardIcon}>🏷️</span>
            <div>
              <p style={styles.cardTitle}>Post Credits Added</p>
              <p style={styles.cardSubtitle}>
                Your account has been updated. Open GrassRoutes to see your new balance.
              </p>
            </div>
          </div>
        </div>

        <a href="/" style={styles.backLink}>
          ← Back to Store
        </a>
      </div>
    </main>
  );
}

export default function SuccessPage() {
  return (
    <Suspense fallback={<main style={styles.main}><p>Loading...</p></main>}>
      <SuccessContent />
    </Suspense>
  );
}

const styles: Record<string, React.CSSProperties> = {
  main: {
    minHeight: "100vh",
    backgroundColor: "#F9F7F3",
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    justifyContent: "center",
    fontFamily: "system-ui, -apple-system, sans-serif",
    padding: "20px",
  },
  container: {
    maxWidth: "480px",
    width: "100%",
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    textAlign: "center",
  },
  iconCircle: {
    marginBottom: "32px",
  },
  checkIcon: {
    width: "80px",
    height: "80px",
  },
  title: {
    fontSize: "32px",
    fontWeight: 800,
    color: "#2E4D38",
    margin: "0 0 12px 0",
    letterSpacing: "-0.5px",
  },
  subtitle: {
    fontSize: "16px",
    color: "#7A7571",
    lineHeight: "1.6",
    marginBottom: "32px",
  },
  sessionId: {
    fontSize: "12px",
    color: "#A09B96",
    marginBottom: "24px",
  },
  mono: {
    fontFamily: "monospace",
    backgroundColor: "#F0EDE8",
    padding: "2px 6px",
    borderRadius: "4px",
  },
  card: {
    backgroundColor: "#FFFFFF",
    padding: "24px",
    borderRadius: "20px",
    boxShadow: "0 10px 30px rgba(0,0,0,0.05)",
    border: "1px solid #E5E0D8",
    width: "100%",
    marginBottom: "32px",
  },
  cardRow: {
    display: "flex",
    alignItems: "flex-start",
    gap: "16px",
    textAlign: "left",
  },
  cardIcon: {
    fontSize: "32px",
  },
  cardTitle: {
    fontSize: "16px",
    fontWeight: 600,
    color: "#2C2A29",
    margin: "0 0 4px 0",
  },
  cardSubtitle: {
    fontSize: "14px",
    color: "#7A7571",
    margin: 0,
    lineHeight: "1.5",
  },
  backLink: {
    fontSize: "15px",
    color: "#4A7C59",
    fontWeight: 600,
    textDecoration: "none",
  },
};
