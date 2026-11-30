import { type ReactNode, useEffect, useId, useRef } from 'react'

import styles from './Modal.module.css'

type ModalProps = {
  title: string
  onClose: () => void
  children: ReactNode
  // Conținut opțional în dreapta titlului (de ex. alegerea unui template).
  actions?: ReactNode
  size?: 'default' | 'wide' | 'large'
}

export default function Modal({
  title,
  onClose,
  children,
  actions,
  size = 'default',
}: ModalProps) {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const titleId = useId()

  useEffect(() => {
    const dialog = dialogRef.current
    dialog?.showModal()
    // showModal() pune focusul pe primul câmp; un câmp marcat cu data-autofocus îl preia.
    dialog?.querySelector<HTMLElement>('[data-autofocus]')?.focus()
    return () => dialog?.close()
  }, [])

  return (
    <dialog
      ref={dialogRef}
      className={`${styles.dialog} ${size === 'default' ? '' : styles[size]}`}
      aria-labelledby={titleId}
      onCancel={(event) => {
        // Un modal deschis peste acesta își tratează singur Escape-ul.
        if (event.target !== event.currentTarget) return
        event.preventDefault()
        onClose()
      }}
      onClick={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
    >
      <div className={styles.body}>
        <div className={styles.header}>
          <h2 id={titleId} className={styles.title}>
            {title}
          </h2>
          {actions}
        </div>
        {children}
      </div>
    </dialog>
  )
}
