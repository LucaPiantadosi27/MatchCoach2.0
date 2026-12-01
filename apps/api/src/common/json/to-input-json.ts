import { Prisma } from '.prisma/client';

function isPlainDataObject(value: object): value is Record<string, unknown> {
  const prototype: unknown = Object.getPrototypeOf(value);
  return prototype === Object.prototype || prototype === null;
}

function toJsonValue(value: unknown): Prisma.InputJsonValue | null {
  if (typeof value === 'string' || typeof value === 'boolean') {
    return value;
  }

  if (typeof value === 'number') {
    if (!Number.isFinite(value)) {
      throw new Error('JSON value contains a non-finite number');
    }
    return value;
  }

  if (value === null) {
    return null;
  }

  if (Array.isArray(value)) {
    const items: Prisma.InputJsonArray = value.map((item) =>
      item === undefined ? null : toJsonValue(item),
    );
    return items;
  }

  if (typeof value === 'object' && isPlainDataObject(value)) {
    const out: Record<string, Prisma.InputJsonValue | null> = {};
    for (const [key, item] of Object.entries(value)) {
      if (item === undefined) {
        continue;
      }
      out[key] = toJsonValue(item);
    }
    return out;
  }

  throw new Error('Value is not JSON-serializable');
}

/** Converts a plain value into a Prisma JSON input without using `any`. */
export function toInputJson(value: unknown): Prisma.InputJsonValue {
  const converted = toJsonValue(value);
  if (converted === null) {
    throw new Error('JSON null cannot be stored in this field');
  }
  return converted;
}
