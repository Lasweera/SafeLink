/** How one member appears to another. The full email address is not revealed. */
export const personSelect = { id: true, displayName: true, email: true } as const;

export function person(user: { id: string; displayName: string | null; email: string }) {
  const at = user.email.lastIndexOf('@');
  const hidden = at < 0 ? `***${user.email.slice(-3)}` : `${user.email[0]}***${user.email.slice(at)}`;
  return { id: user.id, name: user.displayName ?? '?', email: hidden };
}
