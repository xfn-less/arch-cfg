function decodeBase32(value) {
  const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  const text = value.replace(/=+$/, "").toUpperCase();
  const bytes = [];
  let buffer = 0;
  let bits = 0;
  for (const character of text) {
    const digit = alphabet.indexOf(character);
    if (digit < 0) {
      throw new Error("Invalid Base32");
    }
    buffer = (buffer << 5) | digit;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.push(buffer >> bits);
      buffer &= (1 << bits) - 1;
    }
  }
  if (!bytes.length || buffer !== 0 || bits >= 5) {
    throw new Error("Invalid Base32");
  }
  return Uint8Array.from(bytes);
}

async function generateTotp(entry, now = Date.now()) {
  const text = entry.trim();
  let params = new URLSearchParams();
  if (/^otpauth:/i.test(text)) {
    const url = new URL(text);
    if (url.host !== "totp" || url.username || url.password) {
      throw new Error("Unsupported TOTP");
    }
    params = url.searchParams;
  } else {
    params.set("secret", text.replace(/\s+/g, ""));
  }
  const hashes = { SHA1: "SHA-1", SHA256: "SHA-256", SHA512: "SHA-512" };
  const algorithm = (params.get("algorithm") ?? "SHA1").toUpperCase();
  const digits = Number(params.get("digits") ?? "6");
  const period = Number(params.get("period") ?? "30");
  if (!Object.hasOwn(hashes, algorithm) || ![6, 7, 8].includes(digits) ||
      !Number.isSafeInteger(period) || period < 1) {
    throw new Error("Unsupported TOTP");
  }

  const secret = decodeBase32(params.get("secret") ?? "");
  const counter = Math.floor(now / 1000 / period);
  const message = new DataView(new ArrayBuffer(8));
  message.setBigUint64(0, BigInt(counter));
  const key = await crypto.subtle.importKey(
    "raw", secret, { name: "HMAC", hash: hashes[algorithm] }, false, ["sign"]
  );
  const digest = new DataView(await crypto.subtle.sign("HMAC", key, message));
  const offset = digest.getUint8(digest.byteLength - 1) & 15;
  const value = digest.getUint32(offset) & 0x7fffffff;
  return {
    code: String(value % (10 ** digits)).padStart(digits, "0"),
    expiresAt: (counter + 1) * period * 1000
  };
}
