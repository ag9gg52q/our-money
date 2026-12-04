import { Fragment, useEffect, useState } from 'react'
import { useSearchParams } from 'react-router'

import { fetchCategories } from '../api/categories'
import {
  type Expense,
  type ExpenseList,
  type ExpenseOrdering,
  fetchExpenses,
} from '../api/expenses'
import { fetchCurrentHousehold } from '../api/households'
import Avatar from '../components/Avatar/Avatar'
import Button from '../components/Button/Button'
import Select, { type SelectOption } from '../components/Select/Select'
import DeleteExpenseModal from '../expenses/DeleteExpenseModal'
import DebtBadge from '../expenses/DebtBadge'
import OpenDebtsModal from '../expenses/OpenDebtsModal'
import ExpenseModal from '../expenses/ExpenseModal'
import SortHeader from '../expenses/SortHeader'
import { formatAmount, formatDate } from '../utils/format'
import {
  currentMonth,
  formatMonth,
  isValidMonth,
  monthRange,
  shiftMonth,
} from '../utils/months'
import styles from './ExpensesPage.module.css'

type LoadState = 'loading' | 'ready' | 'error'

const ALL_CATEGORIES: SelectOption = { value: '', label: 'Toate categoriile' }
const ALL_PEOPLE: SelectOption = { value: '', label: 'Toate persoanele' }

const DEFAULT_ORDERING: ExpenseOrdering = '-date'
const ORDERINGS: readonly string[] = ['date', '-date', 'amount', '-amount']

function isOrdering(value: string | null): value is ExpenseOrdering {
  return value !== null && ORDERINGS.includes(value)
}

export default function ExpensesPage() {
  const [data, setData] = useState<ExpenseList | null>(null)
  const [loadState, setLoadState] = useState<LoadState>('loading')
  const [categoryOptions, setCategoryOptions] = useState([ALL_CATEGORIES])
  const [personOptions, setPersonOptions] = useState([ALL_PEOPLE])
  const [editing, setEditing] = useState<Expense | 'new' | null>(null)
  const [deleting, setDeleting] = useState<Expense | null>(null)
  const [reloadKey, setReloadKey] = useState(0)
  const [openNoteId, setOpenNoteId] = useState<string | null>(null)
  const [isDebtsOpen, setIsDebtsOpen] = useState(false)

  // Filtrele și sortarea stau în URL (?month=2026-11&category=...&person=...&sort=amount), nu în state.
  const [searchParams, setSearchParams] = useSearchParams()
  const monthParam = searchParams.get('month')
  const month =
    monthParam && isValidMonth(monthParam) ? monthParam : currentMonth()
  const category = searchParams.get('category') ?? ''
  const person = searchParams.get('person') ?? ''
  const sortParam = searchParams.get('sort')
  const ordering = isOrdering(sortParam) ? sortParam : DEFAULT_ORDERING

  const openDebtsCount = data?.open_debts_count ?? 0

  useEffect(() => {
    let ignore = false

    fetchExpenses({ ...monthRange(month), category, person, ordering })
      .then((list) => {
        if (ignore) return
        setData(list)
        setLoadState('ready')
      })
      .catch(() => {
        if (!ignore) setLoadState('error')
      })

    return () => {
      ignore = true
    }
  }, [month, category, person, ordering, reloadKey])

  useEffect(() => {
    let ignore = false

    Promise.all([fetchCategories(), fetchCurrentHousehold()])
      .then(([categories, household]) => {
        if (ignore) return
        setCategoryOptions([
          ALL_CATEGORIES,
          ...categories.map((c) => ({ value: c.id, label: c.name })),
        ])
        setPersonOptions([
          ALL_PEOPLE,
          ...household.members.map((m) => ({ value: m.id, label: m.username })),
        ])
      })
      .catch(() => {})

    return () => {
      ignore = true
    }
  }, [])

  function updateSort(next: ExpenseOrdering) {
    updateFilter('sort', next === DEFAULT_ORDERING ? '' : next)
  }

  function updateFilter(key: string, value: string) {
    setSearchParams((prev) => {
      const next = new URLSearchParams(prev)
      if (value) next.set(key, value)
      else next.delete(key)
      return next
    })
  }

  // Totalul se calculează pe server, iar cheltuiala salvată poate să nu mai
  // corespundă filtrelor, așa că cerem lista din nou în loc s-o modificăm local.
  function handleSaved() {
    setEditing(null)
    setReloadKey((key) => key + 1)
  }

  function handleDeleted() {
    setDeleting(null)
    setReloadKey((key) => key + 1)
  }

  function toggleNote(id: string) {
    setOpenNoteId((current) => (current === id ? null : id))
  }

  return (
    <div className={styles.page}>
      <div className={styles.header}>
        <div className={styles.heading}>
          <h1 className={styles.title}>Cheltuieli</h1>
          <p className={styles.description}>
            Toate cheltuielile gospodăriei, de la toți membrii.
          </p>
        </div>
        <div className={styles.headerActions}>
          <Button
            type="button"
            variant="secondary"
            className={styles.debtsButton}
            onClick={() => setIsDebtsOpen(true)}
          >
            Datorii deschise
            {openDebtsCount > 0 && (
              <>
                <span className={styles.debtsCount} aria-hidden="true">
                  {openDebtsCount}
                </span>
                <span className={styles.srOnly}>: {openDebtsCount}</span>
              </>
            )}
          </Button>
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
            Adaugă cheltuială
          </Button>
        </div>
      </div>

      <section className={styles.card} aria-label="Lista cheltuielilor">
        <div className={styles.filters}>
          <div className={styles.month}>
            <button
              type="button"
              className={styles.monthButton}
              aria-label="Luna anterioară"
              onClick={() => updateFilter('month', shiftMonth(month, -1))}
            >
              <svg
                width="18"
                height="18"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="m15 18-6-6 6-6" />
              </svg>
            </button>
            <span className={styles.monthLabel} aria-live="polite">
              {formatMonth(month)}
            </span>
            <button
              type="button"
              className={styles.monthButton}
              aria-label="Luna următoare"
              onClick={() => updateFilter('month', shiftMonth(month, 1))}
            >
              <svg
                width="18"
                height="18"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="m9 18 6-6-6-6" />
              </svg>
            </button>
          </div>

          <div className={styles.selects}>
            <Select
              label="Categorie"
              value={category}
              options={categoryOptions}
              onChange={(value) => updateFilter('category', value)}
            />
            <Select
              label="Persoană"
              value={person}
              options={personOptions}
              onChange={(value) => updateFilter('person', value)}
            />
          </div>
        </div>

        {loadState === 'loading' && (
          <p className={styles.message}>Se încarcă...</p>
        )}

        {loadState === 'error' && (
          <p className={styles.alert} role="alert">
            Nu am putut încărca cheltuielile. Reîncarcă pagina.
          </p>
        )}

        {loadState === 'ready' && data?.expenses.length === 0 && (
          <p className={styles.empty}>
            Nu există cheltuieli pentru filtrele alese.
          </p>
        )}

        {loadState === 'ready' && data && data.expenses.length > 0 && (
          <div className={styles.tableWrap}>
            <table className={styles.table}>
              <colgroup>
                <col className={styles.colNumber} />
                <col className={styles.colPerson} />
                <col className={styles.colDate} />
                <col />
                <col />
                <col className={styles.colAmount} />
                <col className={styles.colActions} />
              </colgroup>
              <thead>
                <tr>
                  <th scope="col" className={styles.number}>
                    <span aria-hidden="true">#</span>
                    <span className={styles.srOnly}>Număr</span>
                  </th>
                  <th scope="col">
                    <span className={styles.srOnly}>Persoană</span>
                  </th>
                  <SortHeader
                    label="Data"
                    field="date"
                    ordering={ordering}
                    onSort={updateSort}
                  />
                  <th scope="col">Categorie</th>
                  <th scope="col">Magazin</th>
                  <SortHeader
                    label="Sumă"
                    field="amount"
                    ordering={ordering}
                    onSort={updateSort}
                    className={styles.amount}
                  />
                  <th scope="col">
                    <span className={styles.srOnly}>Acțiuni</span>
                  </th>
                </tr>
              </thead>
              <tbody>
                {data.expenses.map((expense, index) => (
                  <Fragment key={expense.id}>
                    <tr
                      className={
                        openNoteId === expense.id ? styles.rowOpen : undefined
                      }
                    >
                      {/* Enumerare simplă, descrescătoare de sus în jos: la sortarea implicită,
                          ultima cheltuială adăugată e sus, cu numărul cel mai mare. */}
                      <td className={styles.number}>
                        {data.expenses.length - index}
                      </td>
                      <td>
                        <Avatar name={expense.person_name} />
                      </td>
                      <td className={styles.date}>
                        {formatDate(expense.date)}
                      </td>
                      <td>
                        <span className={styles.category}>
                          {expense.category_name}
                        </span>
                        <span className={styles.subcategory}>
                          {expense.subcategory_name}
                        </span>
                      </td>
                      <td className={styles.store}>
                        <div className={styles.storeCell}>
                          <span className={styles.storeName}>
                            {expense.store || (
                              <span className={styles.storeEmpty}>—</span>
                            )}
                          </span>
                          {expense.link && (
                            <a
                              href={expense.link}
                              target="_blank"
                              rel="noopener noreferrer"
                              className={styles.storeLink}
                              aria-label={`Deschide bonul cheltuielii din ${formatDate(expense.date)}`}
                              title="Deschide bonul într-un tab nou"
                            >
                              <svg
                                width="14"
                                height="14"
                                viewBox="0 0 24 24"
                                fill="none"
                                stroke="currentColor"
                                strokeWidth="2"
                                strokeLinecap="round"
                                strokeLinejoin="round"
                                aria-hidden="true"
                              >
                                <path d="M4 2v20l3-2 3 2 2-2 2 2 3-2 3 2V2l-3 2-3-2-2 2-2-2-3 2z" />
                                <path d="M8 9h8M8 13h6" />
                              </svg>
                              Bon
                            </a>
                          )}
                        </div>
                      </td>
                      <td className={styles.amount}>
                        <div className={styles.amountCell}>
                          <DebtBadge debts={expense.debts} />
                          {formatAmount(expense.amount)}
                        </div>
                      </td>
                      <td className={styles.actionsCell}>
                        {expense.note ? (
                          <button
                            type="button"
                            className={styles.iconButton}
                            aria-label={
                              openNoteId === expense.id
                                ? 'Ascunde nota'
                                : 'Arată nota'
                            }
                            aria-expanded={openNoteId === expense.id}
                            aria-controls={`note-${expense.id}`}
                            onClick={() => toggleNote(expense.id)}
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
                              <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2z" />
                              <path d="M8 9h8M8 13h5" />
                            </svg>
                          </button>
                        ) : (
                          <span
                            className={styles.iconPlaceholder}
                            aria-hidden="true"
                          />
                        )}
                        <button
                          type="button"
                          className={styles.iconButton}
                          aria-label={`Editează cheltuiala din ${formatDate(expense.date)}`}
                          onClick={() => setEditing(expense)}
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
                            <path d="M4 20h4L19 9l-4-4L4 16z" />
                          </svg>
                        </button>
                        <button
                          type="button"
                          className={`${styles.iconButton} ${styles.iconDanger}`}
                          aria-label={`Șterge cheltuiala din ${formatDate(expense.date)}`}
                          onClick={() => setDeleting(expense)}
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
                            <path d="M4 7h16M10 11v6M14 11v6M5 7l1 12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2l1-12M9 7V4h6v3" />
                          </svg>
                        </button>
                      </td>
                    </tr>
                    {openNoteId === expense.id && (
                      <tr id={`note-${expense.id}`} className={styles.noteRow}>
                        <td colSpan={7}>
                          <p className={styles.noteText}>{expense.note}</p>
                        </td>
                      </tr>
                    )}
                  </Fragment>
                ))}
              </tbody>
              <tfoot>
                <tr>
                  <th scope="row" colSpan={5}>
                    Total
                  </th>
                  <td className={styles.amount}>{formatAmount(data.total)}</td>
                  <td />
                </tr>
              </tfoot>
            </table>
          </div>
        )}
      </section>

      {editing !== null && (
        <ExpenseModal
          expense={editing === 'new' ? undefined : editing}
          onClose={() => setEditing(null)}
          onSaved={handleSaved}
        />
      )}

      {deleting && (
        <DeleteExpenseModal
          expense={deleting}
          onClose={() => setDeleting(null)}
          onDeleted={handleDeleted}
        />
      )}
      {isDebtsOpen && (
        <OpenDebtsModal
          onClose={() => setIsDebtsOpen(false)}
          onChanged={() => setReloadKey((key) => key + 1)}
        />
      )}
    </div>
  )
}
