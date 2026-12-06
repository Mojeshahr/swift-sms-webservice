# Contributing

Maintainer notes for this repository: the rules that keep the examples
consistent with the other language repositories and with the documentation site.

If you came here to integrate the service into your own project, read
[AGENTS.md](AGENTS.md) instead. This file is about changing the examples, not using them.

## Rule one: no dependencies, and no package

An example runs on a stock Swift toolchain and nothing else. `URLSession` and
`JSONSerialization` both live in Foundation, so there is no SwiftPM package
here, no `Package.swift`, and nothing to resolve.

Each file runs directly:

```bash
swift examples/v4/get-account-info.swift
```

That also rules out helpers from this repository. There is no shared client
type here and there should not be one: a function defined in `Sources/` means
nothing to somebody reading the file on the documentation site.

## Rule two: the FoundationNetworking import is not optional

On Apple platforms `URLSession` is part of Foundation. On Linux it was split
into a separate module, so every file opens with:

```swift
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
```

Without it the examples do not build on Linux, which is where they are tested
and where a fair number of readers run their server code. The `#if` makes it a
no-op on macOS and iOS, so the same file works everywhere. Do not "tidy" it
away.

## Rule three: keep request and decoding errors in do/catch

Every example wraps the request and JSON decoding in a single `do/catch`.
The `catch` reports a transport or decoding error and exits non-zero, while
HTTP and service failures are handled by separate guards.

That is not decoration. It splits the two kinds of failure a reader has to tell
apart: a timeout or a DNS failure lands in `catch`, while the service answering
`success: false` (V4) or `Success: false` (V3) is handled by the guard described
below. Reporting them the same way teaches the wrong thing.

Top-level `await` inside that block works in script mode, so the examples use
the async `URLSession` API rather than completion handlers or a semaphore.

## Rule four: the examples are the documentation

Each file carries `// docs:start` and `// docs:end`. The region between them is
lifted verbatim into the method's page on docs.payam-resan.com, so it is read by
people who have never seen this repository.

Two consequences:

- **Full-line comments are stripped** when the region is lifted. Anything the
  reader must see has to be code. The success check is a `guard`, not a note.
- The file name matches the reference page slug exactly: `send-bulk.swift`,
  `status-by-user-trace-id.swift`. A path with two variants gets two files, the
  plain name for `POST` and a `-get` suffix for `GET`.

The API reference is available at [docs.payam-resan.com](https://docs.payam-resan.com).

## Rule five: check success, and check it is there at all

All V4 and V3 operations document `200`, `429` and default errors. Non-2xx
replies may lack the normal envelope. V4 uses `success`, with `errorCode`,
`error`, `moreInfo` and `result`; V3 uses `Success`.

For V4, validate the envelope before reading the service result:

```swift
guard let success = response?["success"] as? Bool,
      ["errorCode", "error", "moreInfo", "result"].allSatisfy({ response?.keys.contains($0) == true }) else {
    FileHandle.standardError.write(Data("ساختار پاسخ وب‌سرویس معتبر نیست.\n".utf8))
    exit(1)
}
guard success else {
    let code = response?["errorCode"] as? Int ?? 0
    let message = response?["error"] as? String ?? ""
    FileHandle.standardError.write(Data("ناموفق. کد \(code): \(message)\n".utf8))
    exit(1)
}
```

Check HTTP status before decoding JSON, then validate the response envelope
and the method's result type. Report V4 `moreInfo` when supplied with a service
error. V3 uses its original `Success`, `ErrorCode`, `Error` and `Result` fields.

## Rule six: dictionaries, not Codable

Bodies are built as `[String: Any]` and responses are read with
`JSONSerialization`. Codable is the more idiomatic Swift, and it is the right
choice inside a real application, but here it would put twenty lines of type
declarations in front of the four lines that show the API. The README points
readers at the typed version instead.

Numbers go in as numbers. V4 `sender` (V3 `Sender`) is `int64`, so the value read
from the environment is converted with `Int(...)` and the example exits loudly
if it is not a number. V4 ids remain strings; V3 ids use `Int`.

## Rule seven: a version is a folder

A new service version means a new `examples/v<n>/`. No file inside an existing
version folder is moved or renamed; older versions still have users.

## Secrets

The key comes from `PAYAM_RESAN_API_KEY` in the environment. No key, no real
phone number and no customer name goes into a file here, not even a dead one.
Example numbers are `9121112222` upward and the example key is
`123456-XXXXXXXXXXXXXXX`.

## Layout

| Path | What it holds |
|---|---|
| `examples/v4/` | 26 self-contained files for the recommended API version |
| `examples/v3/` | 13 self-contained files for compatibility and reference |
| `.env.example` | the environment variables the examples read |

## Version contracts

V4 is the primary version in both READMEs, quick starts and integration examples.
Keep separate complete tables for all 26 V4 and 13 V3 operations. Both READMEs
must have the same section order; wrap Persian tables in `<div dir="rtl">`.

Keep the existing Foundation, dictionary and async do/catch patterns. Each file
uses its production endpoint directly; do not introduce dependencies or a shared
client. All requests set `source-app: fsc-swift` and a 30-second timeout, including GET.

V4 POST fields use camelCase; GET template parameters use `P1`–`P10` or `P`.
V4 message, tracking, group and campaign ids remain strings. Phone numbers and
sender lines remain numbers. Check HTTP status, the response envelope and the
success flag before reading results. V4 `GetInbox` uses `from` and marks messages
read; V3 uses `Form` and permanently removes returned messages.

Use the current [specification](https://github.com/Mojeshahr/sms-webservice-spec)
for exact endpoints, fields, response types and code tables.

## Before every commit

Run every example with Swift 6.1 or later against the sandbox, using temporary
copies. Compile-only checks do not cover networking, encoding or response parsing.
Never run production sends as tests.

- For V4, replace the URL prefix `https://www.payam-resan.com/uapi/v4/` with
  `https://www.payam-resan.com/uapi/v4/sandbox/` in the copy.
- For V3, replace `/api/V3/` with `/api/V3SandBox/`.
- Export the environment variables required by the selected example, then run
  `swift` with the path to the copied file.
- V4 `SendMultiple` is unsupported in the sandbox. Report HTTP 404/405 as a
  limitation, and validate its request and response handling with a local fixture.
- V3 `TokenList` returns fabricated templates. Sandbox success does not prove
  production credentials, permissions or delivery.
- Check `git diff --check` and inspect the staged diff before committing.

## Git

Semantic messages, `type(scope): subject`, with no explanatory body and no
attribution trailer. Commits here are authored as Payam Resan. Do not commit without explicit approval.
