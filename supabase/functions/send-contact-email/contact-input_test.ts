import { assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { parseContactPayload } from "./contact-input.ts";

const validPayload = {
  name: "Jaipal Prakash",
  email: "jaipalprakash30102005@gmail.com",
  subject: "Antique inquiry",
  message: "Please share more details.",
};

Deno.test("accepts and trims valid contact details", () => {
  assertEquals(
    parseContactPayload({ ...validPayload, name: "  Jaipal Prakash  " }),
    validPayload,
  );
});

Deno.test("rejects malformed emails and missing contact text", () => {
  assertEquals(parseContactPayload({ ...validPayload, email: "not-an-email" }), null);
  assertEquals(parseContactPayload({ ...validPayload, message: "   " }), null);
  assertEquals(parseContactPayload(null), null);
});

Deno.test("rejects contact text longer than its allowed limits", () => {
  assertEquals(parseContactPayload({ ...validPayload, name: "x".repeat(121) }), null);
  assertEquals(parseContactPayload({ ...validPayload, subject: "x".repeat(201) }), null);
  assertEquals(parseContactPayload({ ...validPayload, message: "x".repeat(5001) }), null);
  assertEquals(parseContactPayload({ ...validPayload, email: `${"x".repeat(249)}@x.com` }), null);
});