import { useState } from 'react'

import { getErrorMessage } from '../api/client'
import { type EntryTemplate, deleteEntryTemplate } from '../api/entry_templates'
import Button from '../components/Button/Button'
import Modal from '../components/Modal/Modal'
import styles from './EntryTemplateModal.module.css'

type DeleteEntryTemplateModalProps = {
  template: EntryTemplate
  onClose: () => void
  onDeleted: () => void
}

export default function DeleteEntryTemplateModal({
  template,
  onClose,
  onDeleted,
}: DeleteEntryTemplateModalProps) {
  const [error, setError] = useState<unknown>(null)
  const [isSubmitting, setIsSubmitting] = useState(false)

  function handleClose() {
    if (!isSubmitting) onClose()
  }

  async function handleConfirm() {
    setError(null)
    setIsSubmitting(true)
    try {
      await deleteEntryTemplate(template.id)
      onDeleted()
    } catch (caught) {
      setError(caught)
      setIsSubmitting(false)
    }
  }

  const formError = error
    ? (getErrorMessage(error, 'detail') ??
      'Nu ne-am putut conecta la server. Încearcă din nou.')
    : undefined

  const records = template.kind === 'income' ? 'Veniturile' : 'Cheltuielile'

  return (
    <Modal title="Șterge template-ul" onClose={handleClose}>
      <div className={styles.form}>
        {formError && (
          <p className={styles.alert} role="alert">
            {formError}
          </p>
        )}
        <p className={styles.text}>
          Ștergi template-ul <strong>{template.name}</strong>? {records}{' '}
          adăugate din el nu se schimbă. Acțiunea nu poate fi anulată.
        </p>
        <div className={styles.actions}>
          <Button
            type="button"
            variant="secondary"
            onClick={handleClose}
            disabled={isSubmitting}
          >
            Anulează
          </Button>
          <Button
            type="button"
            variant="danger"
            onClick={handleConfirm}
            disabled={isSubmitting}
          >
            {isSubmitting ? 'Se șterge...' : 'Șterge'}
          </Button>
        </div>
      </div>
    </Modal>
  )
}
