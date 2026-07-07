"use client";

import { useState } from "react";
import { loadStripe } from "@stripe/stripe-js";

const stripePromise = loadStripe(
  process.env.NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY as string
);

export default function Home() {
  const [quantity, setQuantity] = useState(1);
  const [loading, setLoading] = useState(false);

  // In production, this UID comes from the query params when redirected from the Flutter App
  // e.g. https://store.grassroutes.com/?uid=12345
  const mockUid = "abc-123-business-uid"; 
  const PRICE_ID = "price_1XXXXXXXXXXXXXXX"; // Replace with actual Stripe Price ID
  const PRICE_PER_POST = 5.0; 

  const handleCheckout = async () => {
    setLoading(true);
    try {
      const response = await fetch("/api/checkout", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          uid: mockUid,
          quantity: quantity,
          priceId: PRICE_ID,
        }),
      });

      const data = await response.json();

      if (data.url) {
        window.location.href = data.url;
      } else {
        console.error("Checkout failed:", data.error);
        alert("Failed to initiate checkout. Please try again.");
      }
    } catch (err) {
      console.error(err);
      alert("An unexpected error occurred.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <main style={styles.main}>
      <div style={styles.glassContainer}>
        <div style={styles.header}>
          <h1 style={styles.title}>GrassRoutes</h1>
          <p style={styles.subtitle}>Small Business Microtransactions</p>
        </div>

        <div style={styles.card}>
          <div style={styles.iconContainer}>
            <span style={styles.icon}>🏷️</span>
          </div>
          <h2 style={styles.cardTitle}>Extra Community Post</h2>
          <p style={styles.cardDescription}>
            Reach the local community directly. Bypassing the 5-post monthly limit
            helps keep the platform ad-free and authentic.
          </p>

          <div style={styles.quantitySelector}>
            <button
              style={styles.circleBtn}
              onClick={() => setQuantity(Math.max(1, quantity - 1))}
            >
              -
            </button>
            <span style={styles.quantityText}>{quantity}</span>
            <button
              style={styles.circleBtn}
              onClick={() => setQuantity(quantity + 1)}
            >
              +
            </button>
          </div>

          <div style={styles.totalRow}>
            <span style={styles.totalLabel}>Total:</span>
            <span style={styles.totalAmount}>
              ${(quantity * PRICE_PER_POST).toFixed(2)}
            </span>
          </div>

          <button
            style={loading ? styles.checkoutBtnLoading : styles.checkoutBtn}
            onClick={handleCheckout}
            disabled={loading}
          >
            {loading ? "Processing..." : "Secure Checkout via Stripe"}
          </button>
          
          <p style={styles.disclaimer}>
            Payments are securely processed by Stripe. GrassRoutes does not store your card information.
          </p>
        </div>
      </div>
    </main>
  );
}

const styles: Record<string, React.CSSProperties> = {
  main: {
    minHeight: "100vh",
    backgroundColor: "#F9F7F3", // Warm neutral
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    justifyContent: "center",
    fontFamily: "system-ui, -apple-system, sans-serif",
    padding: "20px",
  },
  glassContainer: {
    maxWidth: "500px",
    width: "100%",
  },
  header: {
    textAlign: "center",
    marginBottom: "40px",
  },
  title: {
    fontSize: "36px",
    fontWeight: 800,
    color: "#2E4D38", // Earthy dark green
    margin: 0,
    letterSpacing: "-1px",
  },
  subtitle: {
    color: "#7A7571",
    fontSize: "16px",
    marginTop: "8px",
  },
  card: {
    backgroundColor: "#FFFFFF",
    padding: "40px",
    borderRadius: "24px",
    boxShadow: "0 20px 40px rgba(0,0,0,0.05)",
    border: "1px solid #E5E0D8",
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
  },
  iconContainer: {
    backgroundColor: "rgba(74, 124, 89, 0.1)", // Green primary with opacity
    width: "64px",
    height: "64px",
    borderRadius: "32px",
    display: "flex",
    justifyContent: "center",
    alignItems: "center",
    marginBottom: "24px",
  },
  icon: {
    fontSize: "28px",
  },
  cardTitle: {
    fontSize: "24px",
    fontWeight: 600,
    color: "#2C2A29",
    margin: "0 0 12px 0",
  },
  cardDescription: {
    textAlign: "center",
    color: "#7A7571",
    lineHeight: "1.5",
    marginBottom: "32px",
  },
  quantitySelector: {
    display: "flex",
    alignItems: "center",
    gap: "24px",
    marginBottom: "32px",
  },
  circleBtn: {
    width: "40px",
    height: "40px",
    borderRadius: "20px",
    border: "1px solid #E5E0D8",
    backgroundColor: "#FFFFFF",
    fontSize: "20px",
    cursor: "pointer",
    display: "flex",
    justifyContent: "center",
    alignItems: "center",
    color: "#2C2A29",
  },
  quantityText: {
    fontSize: "24px",
    fontWeight: 600,
    color: "#2C2A29",
  },
  totalRow: {
    width: "100%",
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    borderTop: "1px solid #E5E0D8",
    paddingTop: "24px",
    marginBottom: "32px",
  },
  totalLabel: {
    fontSize: "18px",
    color: "#7A7571",
  },
  totalAmount: {
    fontSize: "28px",
    fontWeight: 700,
    color: "#4A7C59", // Green primary
  },
  checkoutBtn: {
    width: "100%",
    padding: "18px",
    borderRadius: "16px",
    backgroundColor: "#4A7C59",
    color: "white",
    fontSize: "18px",
    fontWeight: 600,
    border: "none",
    cursor: "pointer",
    boxShadow: "0 10px 20px rgba(74, 124, 89, 0.2)",
    transition: "transform 0.2s ease",
  },
  checkoutBtnLoading: {
    width: "100%",
    padding: "18px",
    borderRadius: "16px",
    backgroundColor: "#86A873",
    color: "white",
    fontSize: "18px",
    fontWeight: 600,
    border: "none",
    cursor: "not-allowed",
  },
  disclaimer: {
    fontSize: "12px",
    color: "#A09B96",
    textAlign: "center",
    marginTop: "20px",
  }
};
