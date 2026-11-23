export function isDuplicateEntryError(err: any): boolean {
  const code = err?.code || err?.driverError?.code;
  return code === 'ER_DUP_ENTRY' || err?.errno === 1062 || err?.driverError?.errno === 1062;
}
