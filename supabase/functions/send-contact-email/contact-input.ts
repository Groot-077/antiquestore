export interface ContactPayload {
  name: string;
  email: string;
  subject: string;
  message: string;
}

const emailPattern = /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i;

function isBoundedText(value: unknown, maxLength: number): value is string {
  return typeof value === "string" && value.trim().length > 0 && value.trim().length <= maxLength;
}

export function parseContactPayload(value: unknown): ContactPayload | null {
  if (!value || typeof value !== "object" || Array.isArray(value)) return null;

  const { name, email, subject, message } = value as Record<string, unknown>;
  if (
    !isBoundedText(name, 120) ||
    !isBoundedText(email, 254) ||
    !emailPattern.test(email.trim()) ||
    !isBoundedText(subject, 200) ||
    !isBoundedText(message, 5000)
  ) {
    return null;
  }

  return {
    name: name.trim(),
    email: email.trim(),
    subject: subject.trim(),
    message: message.trim(),
  };
}