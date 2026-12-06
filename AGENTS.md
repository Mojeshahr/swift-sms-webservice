# Working with this repository

You are looking at runnable Swift examples for the **Payam Resan** SMS web
service (`www.payam-resan.com`, API V4 and V3), an Iranian SMS provider. Someone is
probably asking you to add SMS to a Swift project.

V4 is recommended for new integrations; V3 remains for compatibility and reference.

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
swift examples/v4/get-account-info.swift
```

Script mode — run the file directly, no build step, no `Package.swift`, nothing
to resolve. `get-account-info.swift` sends nothing and spends no credit.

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

## Rule 3: the success flag must be present

Every V4 and V3 operation documents HTTP `200`, `429` and default errors.
Check HTTP status before decoding JSON: an HTTP failure may have no normal
response envelope. A successful HTTP status alone does not prove service success.

V4 uses `success`, `errorCode`, `error`, `moreInfo` and `result`. Validate the
envelope, then check the flag and read the result in the method's documented shape:

```swift
guard let success = response?["success"] as? Bool,
      ["errorCode", "error", "moreInfo", "result"].allSatisfy({ response?.keys.contains($0) == true }) else {
    FileHandle.standardError.write(Data("ساختار پاسخ وب‌سرویس معتبر نیست.\n".utf8))
    exit(1)
}
guard success else {
    let code = response?["errorCode"] as? Int ?? 0
    let message = response?["error"] as? String ?? ""
    if let moreInfo = response?["moreInfo"] as? String, !moreInfo.isEmpty {
        FileHandle.standardError.write(Data("جزئیات: \(moreInfo)\n".utf8))
    }
    FileHandle.standardError.write(Data("ناموفق. کد \(code): \(message)\n".utf8))
    exit(1)
}
```

A successful V4 `result` may be an array or an object, depending on the operation.
Keep the result-type guard from the selected example. Message, tracking, group
and campaign ids remain strings.

V3 uses `Success`, `ErrorCode`, `Error` and `Result`. Retain its existing
`guard let success = response?["Success"] as? Bool, success else { ... }`
check. Error codes describe failed calls; do not interpret them as delivery status.

## Rule 4: keep transport failures separate from service failures

Every example wraps the request and JSON decoding in `do`/`catch` so errors
are reported and the process exits non-zero:

```swift
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
```

A timeout or DNS failure lands in `catch`; V4 `success: false` or V3
`Success: false` is handled by the service guard. An unsuccessful HTTP status
is handled before decoding. A timeout leaves the send outcome unclear; check
tracking status before resending, as described in Rule 7.

Write errors as `Data("...".utf8)`, not `data(using:)`, so Persian text becomes
UTF-8 data without an optional to unwrap.

## Rule 5: dictionaries here, `Codable` in your project

The examples use `[String: Any]` and `JSONSerialization` because a `Codable`
type per method would put twenty lines of declarations in front of the four
lines that show the API. In real code `Codable` is the better choice. V4 ids
are strings; V3 ids use `Int`, which is 64-bit on every supported platform.

V4 `sender` and V3 `Sender` must go as numbers, and the examples validate them up
front:

```swift
guard let sender = Int(ProcessInfo.processInfo.environment["PAYAM_RESAN_SENDER"] ?? "") else { ... }
```

## V4 requests and responses

Use `https://www.payam-resan.com/uapi/v4/` and keep each example self-contained in
[examples/v4/](examples/v4/), with Foundation, conditional FoundationNetworking, dictionaries,
JSONSerialization and the same async do/catch pattern. No dependencies or shared client.
Every V4 and V3 request sets the `source-app` header to `fsc-swift`.

- `Send` and `SendBulk` both use POST and the same request and response schemas.
- POST fields use `apiKey`, `templateKey`, `destination`, `p1`–`p10` or `p`.
  The two GET variants use `ApiKey`, `TemplateKey`, `Destination`, `P1`–`P10` or `P`.
- The response envelope uses `success`, `errorCode`, `error`, `moreInfo` and `result`.
  Validate the envelope and HTTP status; HTTP `429` and default errors may lack it.
- Message, tracking, group and campaign ids are strings, including status arrays.
  Sender lines and phone numbers remain numeric. Do not copy V3 integer ids into V4.
- `SendOtp` and `SendVoiceOtp` take 4–8 digit codes without a dedicated template.
  API error `20` is the daily/nightly OTP quota, separate from HTTP `429` throttling.
- `GetToken` lists templates; statuses are 1 pending, 2 approved, 3 rejected,
  4 permanently rejected. It does not generate a login token.
- V4 inbox uses `from`; `GetInbox` marks returned messages read. Persist them in a server job.
- Timestamps use Tehran local time, UTC+03:30, without a timezone suffix:
  `YYYY-MM-DDTHH:mm:ss` with optional fractional seconds; inbox time uses `yyyy-MM-dd HH:mm:ss`.
- Campaign draft does not send. Finalize retains a draft on failure; submit deletes it.
  Wait for `recipientsSeeded: true` before listing recipients. Pages run from 1 to
  `totalPages`; recipient status codes are separate from message delivery codes.
  Amounts are in rials; `reducedCredit` is deducted credit minus refunds.
- The V4 sandbox prefix is `https://www.payam-resan.com/uapi/v4/sandbox/`.
  `SendMultiple` is unsupported there: HTTP 404/405 is a failed live sandbox check.
  Never test sending against production. Sandbox success does not verify a real key.

## Rule 6: pick the right method

### V4 methods — recommended

Use `Send` or `SendBulk` for one text to several recipients, `SendMultiple`
for separate texts, and `SendOtp` or `SendVoiceOtp` for a 4–8 digit code without
a dedicated template. Use the template methods for approved account templates.
Prefer POST for templates so the key and parameter values stay out of URLs.

All 26 operations have a standalone example:

| Example | HTTP and path | What it does |
|---|---|---|
| [get-account-info.swift](examples/v4/get-account-info.swift) | `POST /GetAccountInfo` | Balance and allowed sender lines |
| [send.swift](examples/v4/send.swift) | `POST /Send` | One text to recipients with tracking ids |
| [send-bulk.swift](examples/v4/send-bulk.swift) | `POST /SendBulk` | One text to many recipients |
| [send-multiple.swift](examples/v4/send-multiple.swift) | `POST /SendMultiple` | A different text per recipient |
| [send-otp.swift](examples/v4/send-otp.swift) | `POST /SendOtp` | A 4–8 digit SMS code without a dedicated template |
| [send-voice-otp.swift](examples/v4/send-voice-otp.swift) | `POST /SendVoiceOtp` | A 4–8 digit code by voice; also accepts landlines |
| [send-token-multi.swift](examples/v4/send-token-multi.swift) | `POST /SendTokenMulti` | One approved template to several recipients |
| [send-token-single.swift](examples/v4/send-token-single.swift) | `POST /SendTokenSingle` | A template with individual parameters |
| [send-token-single-get.swift](examples/v4/send-token-single-get.swift) | `GET /SendTokenSingle` | The same, with query parameters |
| [send-token-single-concat-param.swift](examples/v4/send-token-single-concat-param.swift) | `POST /SendTokenSingleConcatParam` | A template with semicolon-separated parameters |
| [send-token-single-concat-param-get.swift](examples/v4/send-token-single-concat-param-get.swift) | `GET /SendTokenSingleConcatParam` | The same, with query parameters |
| [get-token.swift](examples/v4/get-token.swift) | `POST /GetToken` | Templates and approval statuses; does not generate a login token |
| [status-by-id.swift](examples/v4/status-by-id.swift) | `POST /StatusById` | Delivery status by message ids |
| [status-by-user-trace-id.swift](examples/v4/status-by-user-trace-id.swift) | `POST /StatusByUserTraceId` | Delivery status by your tracking ids |
| [get-inbox.swift](examples/v4/get-inbox.swift) | `POST /GetInbox` | Unread messages; returned messages are marked read |
| [phonebook-groups.swift](examples/v4/phonebook-groups.swift) | `POST /phonebook/groups` | List phonebook groups |
| [phonebook-group.swift](examples/v4/phonebook-group.swift) | `POST /phonebook/group` | Create a group |
| [phonebook-group-with-contacts.swift](examples/v4/phonebook-group-with-contacts.swift) | `POST /phonebook/group-with-contacts` | Create a group with contacts |
| [phonebook-contacts.swift](examples/v4/phonebook-contacts.swift) | `POST /phonebook/contacts` | Add or update group contacts |
| [phonebook-contacts-remove.swift](examples/v4/phonebook-contacts-remove.swift) | `POST /phonebook/contacts/remove` | Remove group contacts |
| [campaign-draft.swift](examples/v4/campaign-draft.swift) | `POST /campaign/draft` | Create a draft and cost estimate without sending |
| [campaign-draft-finalize.swift](examples/v4/campaign-draft-finalize.swift) | `POST /campaign/draft/finalize` | Finalize a draft for sending |
| [campaign-submit.swift](examples/v4/campaign-submit.swift) | `POST /campaign/submit` | Create and finalize a campaign in one request |
| [campaign-get.swift](examples/v4/campaign-get.swift) | `POST /campaign/get` | Campaign progress and costs |
| [campaign-search.swift](examples/v4/campaign-search.swift) | `POST /campaign/search` | Search campaigns, one page at a time |
| [campaign-recipients.swift](examples/v4/campaign-recipients.swift) | `POST /campaign/recipients` | Campaign recipients and their statuses, one page at a time |

### V3 methods — compatibility and reference

For an existing V3 integration, use `SendBulk` for production text sends and a
POST template method for OTP. The sender line comes from the approved template.
[TokenList](examples/v3/token-list.swift) lists real templates in production and
mock templates in the sandbox; only status `2` is approved and sendable.

All 13 operations remain available:

| Example | HTTP and path | What it does |
|---|---|---|
| [account-info.swift](examples/v3/account-info.swift) | `POST /AccountInfo` | Balance and active sender lines |
| [send.swift](examples/v3/send.swift) | `GET /Send` | One text to one or more numbers, over GET |
| [send-bulk.swift](examples/v3/send-bulk.swift) | `POST /SendBulk` | One text to many recipients, with tracking ids |
| [send-multiple.swift](examples/v3/send-multiple.swift) | `POST /SendMultiple` | A different text per recipient |
| [send-token-single.swift](examples/v3/send-token-single.swift) | `POST /SendTokenSingle` | Send a template to one number |
| [send-token-single-get.swift](examples/v3/send-token-single-get.swift) | `GET /SendTokenSingle` | The same, over GET |
| [send-token-single-concat-param.swift](examples/v3/send-token-single-concat-param.swift) | `POST /SendTokenSingleConcatParam` | Send a template with its parameters in one string |
| [send-token-single-concat-param-get.swift](examples/v3/send-token-single-concat-param-get.swift) | `GET /SendTokenSingleConcatParam` | The same, over GET |
| [send-token-multi.swift](examples/v3/send-token-multi.swift) | `POST /SendTokenMulti` | One template, many recipients |
| [token-list.swift](examples/v3/token-list.swift) | `POST /TokenList` | Your templates and their approval status |
| [status-by-id.swift](examples/v3/status-by-id.swift) | `POST /StatusById` | Delivery status by the service's id |
| [status-by-user-trace-id.swift](examples/v3/status-by-user-trace-id.swift) | `POST /StatusByUserTraceId` | Delivery status by your own id |
| [get-inbox.swift](examples/v3/get-inbox.swift) | `POST /GetInbox` | Messages people sent to your lines |

## Rule 7: phone numbers, limits and tracking ids

Normalize user input such as `09121112222` or `+989121112222` to `9121112222`
or `989121112222` before sending. Phone numbers and sender lines are JSON
numbers in both versions. `SendVoiceOtp` also accepts landlines.

V4 tracking ids use `userTraceId` and are strings. V3 uses numeric `UserTraceId`.
Use a unique tracking id for each message where supported. After a timeout or
another unclear outcome, query `StatusByUserTraceId` before resending. Code `8`
means the id was not found in the account; a pending status means query again
later rather than send again.

In both versions, `SendTokenSingle` and `SendTokenSingleConcatParam` have no
tracking-id input. For a tracked template send, use `SendTokenMulti`, even for
one recipient. Do not infer the returned tracking value for the concat method:
its V3 response field is nullable and determined by the service.

V3 `Send`, `SendBulk`, `SendMultiple` and `SendTokenMulti` accept at most 99
recipients per request. Keep this V3 limit scoped to V3; use the V4 schema and
account limits for V4 requests.

`URLComponents` with `URLQueryItem` encodes query values once. Do not pre-encode
Persian text or semicolon-separated template values.

## Rule 8: set a timeout on every request

Every example, including GET, builds a `URLRequest` and sets `request.timeoutInterval = 30`.

## Rule 9: use the selected version's error table

In V4, API error `20` (`OtpApiLimitReached`) means the daily/nightly OTP quota
is exhausted. HTTP `429` means request throttling. Fix account settings, input,
permissions or balance errors before retrying. An uncertain send outcome needs
a tracking-status check before any resend.

### V3 errors and retries

These codes need their cause fixed before retrying:

`1`, `2`, `3`, `6`, `8`, `9`, `10`, `11`, `12`, `13`, `14`, `19`

V3 error `19` means empty balance; `10` means the caller's IP is not allowed;
`20` means too many requests. Treat an unknown error code like `100`: the
outcome is unclear, so check `StatusByUserTraceId` before resending.

## Rule 10: delivery status is a poll, not a callback

Branch on V4 `statusCode` or V3 `StatusCode`; the corresponding `status` or
`Status` text is Persian prose for people and can change. Poll at intervals
of a few minutes and follow these categories in both versions:

| Category | Delivery status codes | Action |
|---|---|---|
| Pending | `0`, `1`, `2`, `3`, `10` | Query again later; do not resend |
| Final | `4`–`7`, `9`, `11`–`16` | Stop polling |
| Not sent | `17`–`21` | Resolve the cause before another send |
| Not found | `8` | The id is not in this account |

Do not treat an unknown status code as final. V3 status `1` may remain unchanged
for sender lines that do not provide delivery receipts. Campaign recipient
statuses have a separate code table; do not apply this table to them.

## Rule 11: persist inbox messages in a server job

V4 `GetInbox` returns unread messages and marks returned messages read. The
sender field is `from`. Store the returned messages in a scheduled server job,
not in a view or a request handler.

V3 `GetInbox` returns the entire current inbox and permanently removes the
returned messages. A later call cannot retrieve them again. Its sender field
is spelled `Form`, not `From`.

## Testing without spending credit

### V4 sandbox

In a temporary copy of a V4 example, replace the URL prefix
`https://www.payam-resan.com/uapi/v4/` with
`https://www.payam-resan.com/uapi/v4/sandbox/`. Export the environment variables
needed by that example and run the copy with Swift. Keep production URLs in
committed examples.

The sandbox sends no real messages and spends no credit. `SendMultiple` is
unsupported there; HTTP `404` or `405` is a failed sandbox check, so validate
that operation with a local fixture. Other unsuccessful HTTP statuses or
invalid/missing response envelopes also fail the check. Sandbox success does
not verify production credentials, permissions or delivery.

### V3 sandbox

Replace `/api/V3/` with `/api/V3SandBox/` in a temporary copy. No message is
sent and no credit is spent. `TokenList` returns mock templates; use production
for the account's real templates. The sandbox uses fabricated credit and sender
lines and accepts any key, so it does not verify a real account key.

## Where the authoritative answers are

- Method reference and error tables: <https://docs.payam-resan.com>
- Machine-readable OpenAPI: <https://github.com/Mojeshahr/sms-webservice-spec>

An installable SwiftPM package is planned and will be published in its own
repository.

If the spec and these examples ever disagree, the spec wins — report it as a bug
rather than guessing.
