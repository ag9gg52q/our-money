const amountFormat = new Intl.NumberFormat('ro-RO', {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
})

const dateFormat = new Intl.DateTimeFormat('ro-RO', {
  day: 'numeric',
  month: 'short',
  year: 'numeric',
  timeZone: 'UTC',
})

export function formatAmount(amount: string): string {
  return `${amountFormat.format(amount as Intl.StringNumericLiteral)} lei`
}

// „1 cheltuială”, „5 cheltuieli”, „20 de cheltuieli”: în română, de la 20 în sus (și la 100, 101...
// dacă ultimele două cifre sunt 00 sau 20–99) numărul se leagă de substantiv prin „de”.
export function formatExpenseCount(count: number): string {
  if (count === 1) return '1 cheltuială'
  const lastTwo = count % 100
  const needsDe = count >= 20 && (lastTwo === 0 || lastTwo >= 20)
  return `${count} ${needsDe ? 'de ' : ''}cheltuieli`
}

export function formatDate(date: string): string {
  return dateFormat.format(new Date(date))
}
