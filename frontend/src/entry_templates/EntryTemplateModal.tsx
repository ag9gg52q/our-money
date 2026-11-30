import { type SubmitEvent, useEffect, useState } from 'react'

import { fetchCategories } from '../api/categories'
import { getErrorMessage } from '../api/client'
import {
  type EntryTemplate,
  type EntryTemplateInput,
  type EntryTemplateKind,
  createEntryTemplate,
  updateEntryTemplate,
} from '../api/entry_templates'
import { fetchCurrentHousehold } from '../api/households'
import { fetchIncomeSources } from '../api/income_sources'
import { fetchSubcategories } from '../api/subcategories'
import Button from '../components/Button/Button'
import Modal from '../components/Modal/Modal'
import Select, { type SelectOption } from '../components/Select/Select'
import TextField from '../components/TextField/TextField'
import { toApiAmount, toDisplayAmount } from '../expenses/amount'
import styles from './EntryTemplateModal.module.css'

type EntryTemplateModalProps = {
  template?: EntryTemplate
  kind: EntryTemplateKind
  onClose: () => void
  onSaved: (saved: EntryTemplate) => void
}

const FIELDS = [
  'name',
  'person',
  'amount',
  'note',
  'category',
  'subcategory',
  'store',
  'income_source',
]

const NONE: SelectOption = { value: '', label: '- Necompletat -' }

export default function EntryTemplateModal({
  template,
  kind: newKind,
  onClose,
  onSaved,
}: EntryTemplateModalProps) {
  const kind = template?.kind ?? newKind
  const isExpense = kind === 'expense'

  const [name, setName] = useState(template?.name ?? '')
  const [person, setPerson] = useState(template?.person ?? '')
  const [amount, setAmount] = useState(toDisplayAmount(template?.amount ?? ''))
  const [note, setNote] = useState(template?.note ?? '')
  const [category, setCategory] = useState(template?.category ?? '')
  const [subcategory, setSubcategory] = useState(template?.subcategory ?? '')
  const [store, setStore] = useState(template?.store ?? '')
  const [incomeSource, setIncomeSource] = useState(
    template?.income_source ?? '',
  )
  const [personOptions, setPersonOptions] = useState<SelectOption[]>([NONE])
  const [categoryOptions, setCategoryOptions] = useState<SelectOption[]>([NONE])
  const [subcategoryOptions, setSubcategoryOptions] = useState<SelectOption[]>([
    NONE,
  ])
  const [incomeSourceOptions, setIncomeSourceOptions] = useState<
    SelectOption[]
  >([NONE])
  const [error, setError] = useState<unknown>(null)
  const [isSubmitting, setIsSubmitting] = useState(false)

  useEffect(() => {
    let ignore = false

    const nomenclator = isExpense ? fetchCategories() : fetchIncomeSources()
    const current = isExpense ? template?.category : template?.income_source

    Promise.all([fetchCurrentHousehold(), nomenclator])
      .then(([household, items]) => {
        if (ignore) return

        const people = household.members.map((m) => ({
          value: m.id,
          label: m.username,
        }))
        if (
          template?.person &&
          !people.some((p) => p.value === template.person)
        ) {
          people.push({
            value: template.person,
            label: template.person_name ?? '',
          })
        }
        setPersonOptions([NONE, ...people])

        const options = [
          NONE,
          ...items
            .filter((item) => item.is_active || item.id === current)
            .map((item) => ({ value: item.id, label: item.name })),
        ]
        if (isExpense) setCategoryOptions(options)
        else setIncomeSourceOptions(options)
      })
      .catch((caught) => {
        if (!ignore) setError(caught)
      })
    return () => {
      ignore = true
    }
  }, [isExpense, template])

  useEffect(() => {
    if (!category) return
    let ignore = false

    fetchSubcategories(category)
      .then((subcategories) => {
        if (ignore) return
        setSubcategoryOptions([
          NONE,
          ...subcategories
            .filter((s) => s.is_active || s.id === template?.subcategory)
            .map((s) => ({ value: s.id, label: s.name })),
        ])
      })
      .catch((caught) => {
        if (!ignore) setError(caught)
      })
    return () => {
      ignore = true
    }
  }, [category, template])

  function handleCategoryChange(value: string) {
    setCategory(value)
    setSubcategory('')
    setSubcategoryOptions([NONE])
  }

  function handleClose() {
    if (!isSubmitting) onClose()
  }

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault()
    setError(null)
    setIsSubmitting(true)

    const changes: Omit<EntryTemplateInput, 'kind'> = {
      name: name.trim(),
      person,
      amount: toApiAmount(amount),
      note: note.trim(),
      category: isExpense ? category : '',
      subcategory: isExpense ? subcategory : '',
      store: isExpense ? store.trim() : '',
      income_source: isExpense ? '' : incomeSource,
    }

    try {
      const saved = template
        ? await updateEntryTemplate(template.id, changes)
        : await createEntryTemplate({ kind, ...changes })
      onSaved(saved)
    } catch (caught) {
      setError(caught)
      setIsSubmitting(false)
    }
  }

  const hasFieldError = FIELDS.some((field) => getErrorMessage(error, field))
  const formError =
    error && !hasFieldError
      ? (getErrorMessage(error, 'non_field_errors') ??
        getErrorMessage(error, 'detail') ??
        'Nu ne-am putut conecta la server. Încearcă din nou.')
      : undefined

  const typeLabel = isExpense ? 'de cheltuială' : 'de venit'

  return (
    <Modal
      title={template ? 'Editează template-ul' : `Template nou ${typeLabel}`}
      onClose={handleClose}
    >
      <form className={styles.form} onSubmit={handleSubmit} noValidate>
        {formError && (
          <p className={styles.alert} role="alert">
            {formError}
          </p>
        )}

        <TextField
          label="Nume"
          maxLength={50}
          autoFocus
          value={name}
          onChange={(event) => setName(event.target.value)}
          error={getErrorMessage(error, 'name')}
        />

        {isExpense ? (
          <>
            <Select
              label="Categorie"
              value={category}
              options={categoryOptions}
              onChange={handleCategoryChange}
              error={getErrorMessage(error, 'category')}
            />
            <Select
              label="Subcategorie"
              value={subcategory}
              options={subcategoryOptions}
              onChange={setSubcategory}
              error={getErrorMessage(error, 'subcategory')}
            />
            <TextField
              label="Magazin"
              maxLength={100}
              value={store}
              onChange={(event) => setStore(event.target.value)}
              error={getErrorMessage(error, 'store')}
            />
          </>
        ) : (
          <Select
            label="Sursă de venit"
            value={incomeSource}
            options={incomeSourceOptions}
            onChange={setIncomeSource}
            error={getErrorMessage(error, 'income_source')}
          />
        )}

        <Select
          label="Persoană"
          value={person}
          options={personOptions}
          onChange={setPerson}
          error={getErrorMessage(error, 'person')}
        />
        <TextField
          label="Sumă (lei)"
          inputMode="decimal"
          placeholder="se completează la adăugare"
          value={amount}
          onChange={(event) => setAmount(toDisplayAmount(event.target.value))}
          error={getErrorMessage(error, 'amount')}
        />
        <TextField
          label="Notă"
          maxLength={255}
          value={note}
          onChange={(event) => setNote(event.target.value)}
          error={getErrorMessage(error, 'note')}
        />

        <div className={styles.actions}>
          <Button
            type="button"
            variant="secondary"
            onClick={handleClose}
            disabled={isSubmitting}
          >
            Anulează
          </Button>
          <Button type="submit" disabled={isSubmitting}>
            {isSubmitting ? 'Se salvează...' : 'Salvează'}
          </Button>
        </div>
      </form>
    </Modal>
  )
}
