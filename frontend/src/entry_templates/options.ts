import type { SelectOption } from '../components/Select/Select'

// Valoarea din template, doar dacă se mai poate alege în formular.
// O categorie dezactivată sau un membru plecat din gospodărie nu se precompletează.
export function availableValue(
  value: string | null,
  options: SelectOption[],
): string {
  return value && options.some((option) => option.value === value) ? value : ''
}
