import ChangePasswordForm from '../account/ChangePasswordForm'
import styles from '../account/AccountPage.module.css'
import { useAuth } from '../auth/useAuth'
import { MOBILE_APP_URL } from '../utils/mobileApp'

export default function AccountPage() {
  const { user } = useAuth()

  if (!user) return null
  const fullName = [user.first_name, user.last_name].filter(Boolean).join(' ')

  return (
    <div className={styles.page}>
      <h1 className={styles.title}>Contul meu</h1>

      <section className={styles.card} aria-labelledby="account-details">
        <h2 id="account-details" className={styles.cardTitle}>
          Datele contului
        </h2>
        <dl className={styles.details}>
          <dt>Utilizator</dt>
          <dd>{user.username}</dd>
          {fullName && (
            <>
              <dt>Nume</dt>
              <dd>{fullName}</dd>
            </>
          )}
          {user.email && (
            <>
              <dt>Email</dt>
              <dd>{user.email}</dd>
            </>
          )}
          <dt>Gospodăria</dt>
          <dd>{user.household?.name}</dd>
          <dt>Rol</dt>
          <dd>{user.role === 'admin' ? 'Administrator' : 'Membru'}</dd>
        </dl>
      </section>

      <section className={styles.card} aria-labelledby="account-password">
        <h2 id="account-password" className={styles.cardTitle}>
          Schimbă parola
        </h2>
        <ChangePasswordForm />
      </section>

      <section className={styles.card} aria-labelledby="account-mobile">
        <h2 id="account-mobile" className={styles.cardTitle}>
          Aplicația mobilă
        </h2>
        <p className={styles.text}>
          Adaugă cheltuieli și venituri direct de pe telefonul Android.
        </p>
        <a
          href={MOBILE_APP_URL}
          target="_blank"
          rel="noreferrer"
          className={styles.link}
        >
          Descarcă aplicația
        </a>
      </section>
    </div>
  )
}
