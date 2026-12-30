import { type SubmitEvent, useState } from 'react'

import { changePassword } from '../api/auth'
import { getErrorMessage } from '../api/client'
import Button from '../components/Button/Button'
import TextField from '../components/TextField/TextField'
import styles from './AccountPage.module.css'

const MISMATCH = 'Parolele nu coincid.'
const EMPTY = 'Acest câmp nu poate fi gol.'

export default function ChangePasswordForm() {
  const [current, setCurrent] = useState('')
  const [next, setNext] = useState('')
  const [confirmation, setConfirmation] = useState('')
  const [localErrors, setLocalErrors] = useState<Record<string, string>>({})
  const [error, setError] = useState<unknown>(null)
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [saved, setSaved] = useState(false)

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    setSaved(false)
    setError(null)

    // Verificările simple se fac aici; regulile parolei le aplică serverul.
    const errors: Record<string, string> = {}
    if (!current) errors.current = EMPTY
    if (!next) errors.next = EMPTY
    if (!confirmation) errors.confirmation = EMPTY
    else if (next && next !== confirmation) errors.confirmation = MISMATCH
    setLocalErrors(errors)
    if (Object.keys(errors).length > 0) return

    setIsSubmitting(true)
    try {
      await changePassword({ current_password: current, new_password: next })
      setCurrent('')
      setNext('')
      setConfirmation('')
      setSaved(true)
    } catch (caught) {
      setError(caught)
    } finally {
      setIsSubmitting(false)
    }
  }

  const currentError =
    localErrors.current ?? getErrorMessage(error, 'current_password')
  const nextError = localErrors.next ?? getErrorMessage(error, 'new_password')
  const hasFieldError = Boolean(
    getErrorMessage(error, 'current_password') ??
    getErrorMessage(error, 'new_password'),
  )
  const formError =
    error && !hasFieldError
      ? (getErrorMessage(error, 'non_field_errors') ??
        getErrorMessage(error, 'detail') ??
        'Nu ne-am putut conecta la server. Încearcă din nou.')
      : undefined

  return (
    <form className={styles.form} onSubmit={handleSubmit} noValidate>
      {formError && (
        <p className={styles.alert} role="alert">
          {formError}
        </p>
      )}
      {saved && (
        <p className={styles.success} role="status">
          Parola a fost schimbată. Aplicația de pe telefon cere din nou
          autentificarea.
        </p>
      )}
      <TextField
        label="Parola actuală"
        type="password"
        autoComplete="current-password"
        value={current}
        onChange={(event) => setCurrent(event.target.value)}
        error={currentError}
      />
      <TextField
        label="Parola nouă"
        type="password"
        autoComplete="new-password"
        value={next}
        onChange={(event) => setNext(event.target.value)}
        error={nextError}
      />
      <TextField
        label="Confirmă parola nouă"
        type="password"
        autoComplete="new-password"
        value={confirmation}
        onChange={(event) => setConfirmation(event.target.value)}
        error={localErrors.confirmation}
      />
      <div className={styles.formActions}>
        <Button type="submit" disabled={isSubmitting}>
          {isSubmitting ? 'Se salvează...' : 'Schimbă parola'}
        </Button>
      </div>
    </form>
  )
}
