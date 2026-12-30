import { useState } from 'react'

import { MOBILE_APP_URL } from '../../utils/mobileApp'
import styles from './MobileAppNotice.module.css'

const DISMISSED_KEY = 'mobileAppNoticeDismissed'

export default function MobileAppNotice() {
  const [dismissed, setDismissed] = useState(
    () => localStorage.getItem(DISMISSED_KEY) === 'true',
  )

  if (dismissed) return null

  function handleDismiss() {
    localStorage.setItem(DISMISSED_KEY, 'true')
    setDismissed(true)
  }

  return (
    <aside className={styles.notice} aria-label="Aplicația mobilă">
      <span className={styles.icon}>
        <svg
          width="22"
          height="22"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
        >
          <rect x="6" y="2" width="12" height="20" rx="3" />
          <path d="M11 18h2" />
        </svg>
      </span>
      <div className={styles.body}>
        <p className={styles.title}>Our Money e și pe telefon</p>
        <p className={styles.text}>
          Adaugă cheltuieli și venituri direct din aplicația Android.
        </p>
        <a
          href={MOBILE_APP_URL}
          target="_blank"
          rel="noreferrer"
          className={styles.link}
        >
          Descarcă aplicația
        </a>
      </div>
      <button
        type="button"
        className={styles.close}
        aria-label="Închide anunțul"
        onClick={handleDismiss}
      >
        <svg
          width="16"
          height="16"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          aria-hidden="true"
        >
          <path d="M6 6l12 12M18 6 6 18" />
        </svg>
      </button>
    </aside>
  )
}
