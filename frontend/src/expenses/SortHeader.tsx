import { type ExpenseOrdering } from '../api/expenses'
import styles from './SortHeader.module.css'

type SortField = 'date' | 'amount'

type SortHeaderProps = {
  label: string
  field: SortField
  ordering: ExpenseOrdering
  onSort: (ordering: ExpenseOrdering) => void
  className?: string
}

// Capul unei coloane sortabile. Primul click sortează descrescător, următorul crescător.
export default function SortHeader({
  label,
  field,
  ordering,
  onSort,
  className,
}: SortHeaderProps) {
  const direction =
    ordering === field
      ? 'ascending'
      : ordering === `-${field}`
        ? 'descending'
        : 'none'
  const next: ExpenseOrdering =
    direction === 'descending' ? field : (`-${field}` as const)

  return (
    <th scope="col" aria-sort={direction} className={className}>
      <button
        type="button"
        className={styles.button}
        data-active={direction !== 'none'}
        onClick={() => onSort(next)}
      >
        {label}
        <svg
          width="14"
          height="14"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2.2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
        >
          {direction === 'ascending' && <path d="M12 19V5M6 11l6-6 6 6" />}
          {direction === 'descending' && <path d="M12 5v14M6 13l6 6 6-6" />}
          {direction === 'none' && <path d="m8 9 4-4 4 4M8 15l4 4 4-4" />}
        </svg>
      </button>
    </th>
  )
}
