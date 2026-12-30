import { NavLink, Outlet, useNavigate } from 'react-router'

import { useAuth } from '../../auth/useAuth'
import styles from './Layout.module.css'
import Logo from '../Logo/Logo'

export default function Layout() {
  const { user, logout } = useAuth()
  const navigate = useNavigate()

  async function handleLogout() {
    await logout()
    navigate('/login', { replace: true })
  }

  return (
    <div className={styles.layout}>
      <header className={styles.header}>
        <NavLink to="/" className={styles.brand}>
          <Logo size={32} />
          Our Money --
          {user?.household && <span>{user.household.name}</span>}
        </NavLink>

        <nav className={styles.nav} aria-label="Navigare principală">
          <NavLink to="/" end>
            Acasă
          </NavLink>
          <NavLink to="/expenses">Cheltuieli</NavLink>
          <NavLink to="/incomes">Venituri</NavLink>
          {user?.role === 'admin' && (
            <NavLink to="/settings">Setări sistem</NavLink>
          )}
        </nav>
        <div className={styles.user}>
          <NavLink to="/account" className={styles.account} title="Contul meu">
            <span className={styles.roleBadge}>
              {user?.role === 'admin' ? 'ADMIN' : 'USER'}
            </span>
            <span className={styles.username}>{user?.username}</span>
          </NavLink>
          <button
            type="button"
            className={styles.logout}
            onClick={handleLogout}
          >
            Ieșire
          </button>
        </div>
      </header>
      <main className={styles.content}>
        <Outlet />
      </main>
    </div>
  )
}
