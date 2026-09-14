# Working with this repository

You are looking at runnable Swift examples for the **Payam Resan** SMS web
service (`api.sms-webservice.com`, API V3), an Iranian SMS provider. Someone is
probably asking you to add SMS to a Swift project.

Read Rule 1 before you write any code if the target is iOS. It changes where the
code goes.

## Rule 1: on iOS, the key must not ship inside the app

Any string shipped in an app bundle can be extracted, and whoever extracts it
sends SMS on the user's credit. Not in code, not in `Info.plist`, and not in a
Keychain entry the app itself filled — the app has to be able to read it, so
anyone with the app can.

**The call belongs on the user's own backend.** The app asks their server "send
a code to this user", the server decides and calls this service with its own
key. For a one-time password this matters more, not less: the app must not get
to choose which code goes to which number.

The examples read the key from an environment variable, which is right for
macOS, Linux and Vapor. An iOS app has no environment variables: the shape of
the request is identical, but the caller should be the server.

## Start here

```bash
export PAYAM_RESAN_API_KEY='123456-XXXXXXXXXXXXXXX'
swift examples/v3/account-info.swift
```

Script mode — run the file directly, no build step, no `Package.swift`, nothing
to resolve. `account-info.swift` sends nothing and spends no credit.

Foundation only: `URLSession` and `JSONSerialization`. Tested on Swift 6.1.

## Rule 2: the `FoundationNetworking` import is not optional

Every file opens with it, and it is not tidy-up material:

```swift
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
```

On Apple platforms `URLSession` is part of Foundation. On Linux it was split
into a separate module, and without this the file does not build there — which
is where these are tested, and where a Vapor deployment runs.

## Rule 3: `Success`, and check it is *there*

The service answers `200` to everything, including a wrong key and an empty
account, so the status code proves nothing. The `as? Bool` in the guard is the
point rather than ceremony:

```swift
guard let success = response?["Success"] as? Bool, success else {
    let code = response?["ErrorCode"] as? Int ?? 0
    let message = response?["Error"] as? String ?? ""
    FileHandle.standardError.write(Data("ناموفق. کد \(code): \(message)\n".utf8))
    exit(1)
}
```

A URL that does not exist answers with a body carrying only `Message`. The cast
then fails, the guard fires, and the caller gets a message instead of a crash.
That case is real: it is what the sandbox returns for `TokenList`.

`ErrorCode` is only meaningful when the call failed.

## Rule 4: keep transport failures separate from service failures

Top-level code cannot let an error propagate, so the body sits inside
`do`/`catch` — and the two failure kinds are reported differently on purpose:

```swift
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
```

A timeout or a DNS failure lands in `catch`; the service answering
`Success: false` is handled by the guard. A timeout is an *unclear* outcome —
see Rule 7 before retrying.

Write errors as `Data("...".utf8)`, not `data(using:)`: no optional to unwrap
and Persian text is not mangled.

## Rule 5: dictionaries here, `Codable` in your project

The examples use `[String: Any]` and `JSONSerialization` because a `Codable`
type per method would put twenty lines of declarations in front of the four
lines that show the API. In real code `Codable` is the better choice — keep
`Int` for ids, which is 64-bit on every supported platform, so no suffix
gymnastics are needed.

`Sender` must go as a number, not a string, and the examples validate it up
front:

```swift
guard let sender = Int(ProcessInfo.processInfo.environment["PAYAM_RESAN_SENDER"] ?? "") else { ... }
```

## Rule 6: pick the right method

| The user wants | Use | File |
|---|---|---|
| one text to many people | `SendBulk` | `send-bulk.swift` |
| a different text per person | `SendMultiple` | `send-multiple.swift` |
| a one-time password or code | `SendTokenSingle` | `send-token-single.swift` |
| a template to many people | `SendTokenMulti` | `send-token-multi.swift` |
| delivery status | `StatusByUserTraceId` | `status-by-user-trace-id.swift` |
| balance and sender lines | `AccountInfo` | `account-info.swift` |

**A one-time password goes through a template**, not free text — that is the
usual route for OTP, and the template fixes the sender line, which is why
`SendTokenSingle` takes no `Sender`. `token-list.swift` lists the account's
templates; `Status` `2` means approved and sendable, `1` awaiting review, `3`
rejected.

**Use the POST variant for OTP**, never `send-token-single-get.swift`: in the
GET form both the key and the code land in the URL and the web server log.

## Rule 7: phone numbers, the 99 cap, and `UserTraceId`

The service wants `9121112222` or `989121112222`. Users type `09121112222` or
`+989121112222`. Normalise before sending, or you get error `13`. Ninety-nine
recipients per request is the ceiling for `SendBulk`, `SendMultiple` and
`SendTokenMulti`.

Always send a `UserTraceId` — the user's own database id. After a timeout or
error `100`, resending blind may send twice; `StatusByUserTraceId` is the only
safe way to learn whether the message was registered. `StatusCode` of `8` there
means the id is not in the account, so it is safe to send again.

`SendTokenSingle` is the exception: it has no such input, so its `UserTraceId`
comes back null. If a trace id is needed for an OTP, use `SendTokenMulti` with a
single recipient.

`URLComponents` with `URLQueryItem` encodes exactly once — pre-encode as well
and the message arrives full of `%D8`.

## Rule 8: set a timeout on every request

The POST examples set `request.timeoutInterval = 30`. The two GET examples use
`URLSession.shared.data(from:)` and have no `URLRequest` to hang it on, so they
set none — build a `URLRequest` yourself if you copy those into real code.

## Rule 9: know which errors are worth retrying

These never succeed on retry — fix the cause; retrying only burns the rate limit
until the account hits error `20`:

`1`, `2`, `3`, `6`, `8`, `9`, `10`, `11`, `12`, `13`, `14`, `19`

`19` is an empty balance; `10` means the caller's IP is not on the account's
allowlist. Treat any unknown code the way you treat `100`: unclear outcome,
check with `StatusByUserTraceId` before resending.

## Rule 10: delivery status is a poll, not a callback

Status codes `0`, `1`, `2`, `3` and `10` mean still in flight — query again
later, and not more often than every few minutes or you will hit error `20`.
Everything else is final. Branch on `StatusCode`, never on the `Status` text,
which is Persian prose meant for humans and can change.

## Rule 11: `GetInbox` consumes what it returns

The service hands over each incoming message **once**. Never call it from a
view or a request handler: every call consumes unread messages permanently. It
belongs in a scheduled job on the server.

The sender field is called `Form`, not `From`. That is the service's spelling.

## Testing without spending credit

Replace `V3` with `V3SandBox` in the URL. No message is sent and no credit is
spent. `TokenList` is the one method it does not implement — it answers `404`
there and has to be checked against the live server instead.

The sandbox is a simulator, not a mirror of the account: credit is always
`1234567`, sender lines are invented, and **it accepts any key**. Success there
proves nothing about the user's real key.

## Where the authoritative answers are

- Method reference and error tables: <https://docs.payam-resan.com>
- Machine-readable OpenAPI: <https://github.com/Mojeshahr/sms-webservice-spec>

An installable SwiftPM package is planned and will be published in its own
repository.

If the spec and these examples ever disagree, the spec wins — report it as a bug
rather than guessing.
