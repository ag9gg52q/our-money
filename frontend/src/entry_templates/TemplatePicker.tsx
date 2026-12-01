import { useEffect, useState } from 'react'

import {
  type EntryTemplate,
  type EntryTemplateKind,
  fetchEntryTemplates,
} from '../api/entry_templates'
import Select from '../components/Select/Select'
import styles from './TemplatePicker.module.css'

type TemplatePickerProps = {
  kind: EntryTemplateKind
  onPick: (template: EntryTemplate) => void
}

export default function TemplatePicker({ kind, onPick }: TemplatePickerProps) {
  const [templates, setTemplates] = useState<EntryTemplate[]>([])
  const [selectedId, setSelectedId] = useState('')

  useEffect(() => {
    let ignore = false

    // Template-urile sunt doar un ajutor: dacă nu se încarcă,
    // dropdown-ul nu apare, iar formularul se completează de mână.
    fetchEntryTemplates(kind)
      .then((list) => {
        if (!ignore) setTemplates(list)
      })
      .catch(() => {})

    return () => {
      ignore = true
    }
  }, [kind])

  function handleChange(id: string) {
    const template = templates.find((t) => t.id === id)
    if (!template) return
    setSelectedId(id)
    onPick(template)
  }

  if (templates.length === 0) return null

  return (
    <div className={styles.picker}>
      <Select
        label="Pornește de la un template"
        hideLabel
        size="small"
        value={selectedId}
        options={templates.map((t) => ({ value: t.id, label: t.name }))}
        placeholder="Alege un template"
        onChange={handleChange}
      />
    </div>
  )
}
