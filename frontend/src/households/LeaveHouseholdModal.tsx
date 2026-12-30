import { useState } from 'react'

import { getErrorMessage } from '../api/client'
import { leaveHousehold } from '../api/households'
import Button from '../components/Button/Button'
import Modal from '../components/Modal/Modal'
import styles from '../expenses/ExpenseModal.module.css'

type LeaveHouseholdModalProps = {
  householdName: string
  onClose: () => void
  onLeft: () => void
}

export default function LeaveHouseholdModal({
  householdName,
  onClose,
  onLeft,
}: LeaveHouseholdModalProps) {
  const [error, setError] = useState<unknown>(null)
  const [isSubmitting, setIsSubmitting] = useState(false)

  function handleClose() {
    if (!isSubmitting) onClose()
  }

  async function handleConfirm() {
    setError(null)
    setIsSubmitting(true)
    try {
      await leaveHousehold()
      onLeft()
    } catch (caught) {
      setError(caught)
      setIsSubmitting(false)
    }
  }

  // Refuzurile serverului (ultimul membru, singurul admin) vin ca non_field_errors.
  const formError = error
    ? (getErrorMessage(error, 'non_field_errors') ??
      getErrorMessage(error, 'detail') ??
      'Nu ne-am putut conecta la server. Încearcă din nou.')
    : undefined

  return (
    <Modal title="Ieși din gospodărie" onClose={handleClose}>
      <div className={styles.form}>
        {formError && (
          <p className={styles.alert} role="alert">
            {formError}
          </p>
        )}
        <p className={styles.text}>
          Ieși din gospodăria <strong>{householdName}</strong>. Cheltuielile,
          veniturile și celelalte date introduse de tine rămân în gospodărie. Ca
          să revii, îți trebuie din nou codul de invitație.
        </p>
        <div className={styles.actions}>
          <Button
            type="button"
            variant="secondary"
            onClick={handleClose}
            disabled={isSubmitting}
          >
            Renunță
          </Button>
          <Button
            type="button"
            variant="danger"
            onClick={handleConfirm}
            disabled={isSubmitting}
          >
            {isSubmitting ? 'Se iese...' : 'Ieși din gospodărie'}
          </Button>
        </div>
      </div>
    </Modal>
  )
}
