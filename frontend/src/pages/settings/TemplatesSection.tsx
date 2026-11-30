import { Fragment, useEffect, useState } from 'react'

import {
  type EntryTemplate,
  type EntryTemplateKind,
  fetchEntryTemplates,
} from '../../api/entry_templates'
import Button from '../../components/Button/Button'
import DeleteEntryTemplateModal from '../../entry_templates/DeleteEntryTemplateModal'
import EntryTemplateModal from '../../entry_templates/EntryTemplateModal'
import { formatAmount } from '../../utils/format'
import styles from './TemplatesSection.module.css'

type LoadState = 'loading' | 'ready' | 'error'

type Row = {
  label: string
  value: string | null
  empty?: string
  numeric?: boolean
}

const KINDS: { value: EntryTemplateKind; label: string }[] = [
  { value: 'expense', label: 'Cheltuieli' },
  { value: 'income', label: 'Venituri' },
]

const EMPTY_MESSAGES: Record<EntryTemplateKind, string> = {
  expense: 'Nu ai încă niciun template de cheltuială.',
  income: 'Nu ai încă niciun template de venit.',
}

function templateRows(template: EntryTemplate): Row[] {
  const amount: Row = {
    label: 'Sumă',
    value: template.amount ? formatAmount(template.amount) : null,
    empty: 'se completează',
    numeric: true,
  }
  const person: Row = { label: 'Persoană', value: template.person_name }

  if (template.kind === 'income') {
    return [
      { label: 'Sursă', value: template.income_source_name },
      amount,
      person,
    ]
  }

  const category = template.subcategory_name
    ? `${template.category_name} · ${template.subcategory_name}`
    : template.category_name
  return [
    { label: 'Categorie', value: category },
    { label: 'Magazin', value: template.store || null },
    amount,
    person,
  ]
}

export default function TemplatesSection() {
  const [kind, setKind] = useState<EntryTemplateKind>('expense')
  const [templates, setTemplates] = useState<EntryTemplate[]>([])
  const [loadState, setLoadState] = useState<LoadState>('loading')
  const [editing, setEditing] = useState<EntryTemplate | 'new' | null>(null)
  const [deleting, setDeleting] = useState<EntryTemplate | null>(null)

  useEffect(() => {
    let ignore = false

    fetchEntryTemplates(kind)
      .then((list) => {
        if (ignore) return
        setTemplates(list)
        setLoadState('ready')
      })
      .catch(() => {
        if (!ignore) setLoadState('error')
      })

    // Dacă userul comută din nou înainte să vină răspunsul, îl ignorăm pe cel vechi.
    return () => {
      ignore = true
    }
  }, [kind])

  // Starea de încărcare se pune aici, în handler, nu în efect:
  // regula react-hooks nu permite setState direct în corpul unui efect.
  function handleKindChange(next: EntryTemplateKind) {
    setKind(next)
    setLoadState('loading')
  }

  function handleSaved(saved: EntryTemplate) {
    setTemplates((prev) =>
      [...prev.filter((t) => t.id !== saved.id), saved].sort((a, b) =>
        a.name.localeCompare(b.name, 'ro'),
      ),
    )
    setEditing(null)
  }

  function handleDeleted(id: string) {
    setTemplates((prev) => prev.filter((t) => t.id !== id))
    setDeleting(null)
  }

  return (
    <section className={styles.card}>
      <div className={styles.header}>
        <div className={styles.heading}>
          <h2 className={styles.title}>Template-uri</h2>
          <p className={styles.description}>
            Un template precompletează formularul de cheltuială sau de venit.
          </p>
        </div>

        <Button type="button" onClick={() => setEditing('new')}>
          <svg
            width="18"
            height="18"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            aria-hidden="true"
          >
            <path d="M12 5v14M5 12h14" />
          </svg>
          Template nou
        </Button>
      </div>

      <fieldset className={styles.kinds}>
        <legend className={styles.srOnly}>Tipul template-urilor</legend>
        <div className={styles.kindOptions}>
          {KINDS.map((option) => (
            <label key={option.value} className={styles.kind}>
              <input
                type="radio"

                className={styles.kindInput}
                name="template-kind"
                value={option.value}
                checked={kind === option.value}
                onChange={() => handleKindChange(option.value)}
              />
              {option.label}
            </label>
          ))}
        </div>
      </fieldset>

      {loadState === 'loading' && (
        <p className={styles.message}>Se încarcă...</p>
      )}

      {loadState === 'error' && (
        <p className={styles.alert} role="alert">
          Nu am putut încărca template-urile. Reîncarcă pagina.
        </p>
      )}

      {loadState === 'ready' && templates.length === 0 && (
        <p className={styles.empty}>{EMPTY_MESSAGES[kind]}</p>
      )}

      {loadState === 'ready' && templates.length > 0 && (
        <ul className={styles.grid}>
          {templates.map((template) => (
            <li key={template.id} className={styles.template}>
              <h3 className={styles.templateName}>{template.name}</h3>
              <dl className={styles.meta}>
                {templateRows(template).map((row) => (
                  <Fragment key={row.label}>
                    <dt>{row.label}</dt>
                    {row.value ? (
                      <dd className={row.numeric ? styles.amount : undefined}>
                        {row.value}
                      </dd>
                    ) : (
                      <dd className={styles.placeholder}>{row.empty ?? '—'}</dd>
                    )}
                  </Fragment>
                ))}
              </dl>
              <div className={styles.templateActions}>
                <Button
                  type="button"
                  variant="secondary"
                  className={styles.editButton}
                  aria-label={`Editează template-ul ${template.name}`}
                  onClick={() => setEditing(template)}
                >
                  Editează
                </Button>
                <button
                  type="button"
                  className={styles.deleteButton}
                  aria-label={`Șterge template-ul ${template.name}`}
                  onClick={() => setDeleting(template)}
                >
                  <svg
                    width="18"
                    height="18"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="1.8"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    aria-hidden="true"
                  >
                    <path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13" />
                  </svg>
                </button>
              </div>
            </li>
          ))}
        </ul>
      )}

      {editing !== null && (
        <EntryTemplateModal
          template={editing === 'new' ? undefined : editing}
          kind={kind}
          onClose={() => setEditing(null)}
          onSaved={handleSaved}
        />
      )}

      {deleting !== null && (
        <DeleteEntryTemplateModal
          template={deleting}
          onClose={() => setDeleting(null)}
          onDeleted={() => handleDeleted(deleting.id)}
        />
      )}
    </section>
  )
}
