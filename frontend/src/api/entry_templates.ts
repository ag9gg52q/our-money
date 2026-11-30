import { apiFetch } from './client'

export type EntryTemplateKind = 'expense' | 'income'

export type EntryTemplate = {
  id: string
  kind: EntryTemplateKind
  name: string
  note: string
  store: string
  person: string | null
  amount: string | null
  category: string | null
  subcategory: string | null
  income_source: string | null
  person_name: string | null
  category_name: string | null
  subcategory_name: string | null
  income_source_name: string | null
}

export type EntryTemplateInput = Pick<
  EntryTemplate,
  | 'kind'
  | 'name'
  | 'person'
  | 'amount'
  | 'note'
  | 'category'
  | 'subcategory'
  | 'store'
  | 'income_source'
>

export function fetchEntryTemplates(
  kind?: EntryTemplateKind,
): Promise<EntryTemplate[]> {
  const path = kind
    ? `/api/v1/entry-templates/?kind=${kind}`
    : '/api/v1/entry-templates/'
  return apiFetch<EntryTemplate[]>(path)
}

export function createEntryTemplate(
  input: EntryTemplateInput,
): Promise<EntryTemplate> {
  return apiFetch<EntryTemplate>('/api/v1/entry-templates/', {
    method: 'POST',
    body: JSON.stringify(input),
  })
}

export function updateEntryTemplate(
  id: string,
  changes: Partial<Omit<EntryTemplateInput, 'kind'>>,
): Promise<EntryTemplate> {
  return apiFetch<EntryTemplate>(`/api/v1/entry-templates/${id}/`, {
    method: 'PATCH',
    body: JSON.stringify(changes),
  })
}

export function deleteEntryTemplate(id: string): Promise<void> {
  return apiFetch<void>(`/api/v1/entry-templates/${id}/`, {
    method: 'DELETE',
  })
}
