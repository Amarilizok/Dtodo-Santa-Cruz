export function money(value: number | string | null | undefined) {
  return new Intl.NumberFormat("es-BO", {
    style: "currency", currency: "BOB", maximumFractionDigits: 2
  }).format(Number(value || 0));
}
