<div align="center">

<a href="https://payam-resan.com">
  <img src=".github/assets/logo.svg" width="64" height="64" alt="Payam Resan">
</a>

<h1>Swift examples for the Payam Resan SMS web service</h1>

Talk to the <a href="https://payam-resan.com"><b>Payam Resan SMS panel</b></a> from Swift<br>
One runnable file per API method, with no dependencies

[![API](https://img.shields.io/badge/API-V4%20%26%20V3-0a7cbd)](https://payam-resan.com)
[![Swift](https://img.shields.io/badge/Swift-6.1-f05138)](https://swift.org)
[![Dependencies](https://img.shields.io/badge/dependencies-none-2ea44f)](#quick-start-v4)
[![License](https://img.shields.io/badge/license-MIT-6e7781)](LICENSE)

<a href="README.md">فارسی</a> · <b>English</b>

</div>

<sub>Looking for another language? The same examples exist for the others at
[github.com/Mojeshahr](https://github.com/Mojeshahr).</sub>

---

## Quick start (V4)

**V4 is recommended for new integrations.** V3 examples remain available for compatibility and reference.

```bash
git clone https://github.com/Mojeshahr/swift-sms-webservice.git
cd swift-sms-webservice
cp .env.example .env
```

Open `.env` and set the API key and sender line from your account panel:

```ini
PAYAM_RESAN_API_KEY=123456-XXXXXXXXXXXXXXX
PAYAM_RESAN_SENDER=30004040
```

The examples do not load `.env` automatically. Export its values in the same terminal:

```bash
set -a
. ./.env
set +a
swift examples/v4/get-account-info.swift
```

Start with [get-account-info.swift](examples/v4/get-account-info.swift). It sends nothing and spends no credit. A successful production response verifies your key and connection.

**Requires Swift 6.1 or later.** Each example uses only Foundation, `URLSession` and `JSONSerialization`, and runs directly with `swift`. There is no package to install or resolve.

Each V4 example uses `https://www.payam-resan.com/uapi/v4` and sets the `source-app` request header to `fsc-swift`. This header identifies the calling application; it does not replace the API key.

Set `PAYAM_RESAN_TEMPLATE_KEY` to an approved template key from `GetToken`, `PAYAM_RESAN_GROUP_ID` to an existing phonebook group id for contact changes, and `PAYAM_RESAN_CAMPAIGN_ID` to a campaign id for finalization or reports. These optional settings are listed in [.env.example](.env.example).

Adapt the sample recipients and values before production use. Sending and campaign finalization spend credit; phonebook operations change account data.

---

## Which V4 method do I want

| If you want to… | Use |
|---|---|
| send one text to several recipients with tracking ids | `Send` or `SendBulk` |
| send a different text to each recipient | `SendMultiple` |
| send a 4–8 digit SMS code without a dedicated template | `SendOtp` |
| read a 4–8 digit code by phone | `SendVoiceOtp` |
| send an approved template to one recipient | `SendTokenSingle` (POST) |
| send template values in one semicolon-separated string | `SendTokenSingleConcatParam` (POST) |
| send a template to several recipients with tracking ids | `SendTokenMulti` |
| estimate costs before sending a campaign | `campaign/draft`, then `campaign/draft/finalize` |

---

## The V4 methods (recommended)

The 26 standalone examples in [examples/v4/](examples/v4/) cover every operation in the [V4 specification](https://github.com/Mojeshahr/sms-webservice-spec/tree/main/specs/v4), including both GET variants.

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

In V4, `Send` and `SendBulk` both use POST and the same `SendBulkRequest` and
response schemas. Both accept multiple recipients with individual tracking ids;
the spec documents no behavioral difference beyond their endpoint paths.
Do not apply V3's GET-versus-POST distinction to V4.

Phonebook contacts are matched by `mobile`. `phonebook/contacts` updates an
existing number's details or adds a new number; replacing the number itself
requires adding the new contact and removing the old one. Check that the addition
succeeded before removing the old contact. `phonebook/groups` returns group
metadata and counts, not contact details; the spec has no contact-list endpoint.

**V4 field names and types matter.** POST JSON uses `apiKey`, `templateKey`,
`destination`, `p1`–`p10` or `p`; the two GET variants use `ApiKey`, `TemplateKey`,
`Destination`, `P1`–`P10` or `P`. Prefer POST to keep secrets out of URLs.
Decode JSON with `JSONSerialization` to dictionaries and validate it before reading `success`, `errorCode`,
`error`, `moreInfo` and `result`. HTTP `200` alone does not mean success;
HTTP `429` and other HTTP errors may lack that envelope. API error `20`
(`OtpApiLimitReached`) means the account's separate daily/nightly OTP quota is
exhausted; it is different from HTTP `429` request throttling.

Keep message, tracking, group and campaign ids as strings throughout, including
the `ids` and `userTraceIds` arrays in status requests. Use `userTraceId` where
supported and check `StatusByUserTraceId` after an uncertain outcome before
resending. The two single-template methods have no tracking-id input;
`SendTokenMulti` accepts one for each recipient. Template `status` values are
`1` pending, `2` approved, `3` rejected and `4` permanently rejected. The inbox
sender field is `from` (V3 uses `Form`); persist returned messages in a background
job because `GetInbox` marks them read.

For delivery reports, branch on `statusCode`, rather than the Persian `status` text.
Codes `0`, `1`, `2`, `3` and `10` are pending: poll again after a few minutes.
Codes `4`–`7`, `9` and `11`–`16` are final; `17`–`21` mean the message was not
sent and the cause needs attention. Code `8` means the id was not found. Keep
unknown codes unresolved until checked against the version's status table.
These are delivery-status codes, separate from API error codes and campaign
recipient statuses.
V4 timestamps are Tehran local time (`UTC+03:30`) without `Z` or an offset.
Use `YYYY-MM-DDTHH:mm:ss` with optional fractional seconds for `date-time-local`
fields; inbox `time` uses `yyyy-MM-dd HH:mm:ss`. Campaign `sendTime: null` means
send immediately. A failed draft finalization retains the draft; a failed
`campaign/submit` deletes it. Campaign search and recipients use `page: 1`
through `totalPages`, returning `items` and `totalCount`; the server sets page
size. Wait for `recipientsSeeded: true` before requesting recipients. Campaign
recipient statuses have their own code table, separate from delivery statuses.
Amounts are in rials; `reducedCredit` is deducted credit minus refunded credit.
Campaign `createdAt` is the creation time, not the requested `sendTime`.
Do not infer immediate sending from a missing response `scheduledAt`; check the
campaign status. Completed processing does not mean every recipient received
the message; inspect recipient statuses. Campaign search lists API-created
campaigns, not necessarily all campaigns created in the account panel.

### V4 checks without production sends

Copy the selected example and replace the URL prefix `https://www.payam-resan.com/uapi/v4/` with `https://www.payam-resan.com/uapi/v4/sandbox/`. Export the environment variables required by the example, then run the copy with `swift`.

The sandbox sends no real messages and spends no credit. `SendMultiple` is not supported there; HTTP `404` or `405` is not a passing test. Other unsuccessful HTTP responses or missing/invalid response envelopes are failures. Sandbox checks do not verify the production key, permissions or delivery.

---

## iOS and the account key

Do not put the key inside the app. Any string shipped in an app bundle can be
extracted, and whoever extracts it sends SMS on your credit. Not in code, not
in `Info.plist`, and not in a Keychain entry the app itself filled.

It belongs on your own backend. The app asks your server to "send a code to
this user", your server decides and calls this service with its own key.

The examples here read the key from an environment variable, which is right for
macOS, Linux and Vapor. An iOS app has no environment variables: the shape of
the request is the same, but the caller should be your server, not the app.

---

## Using the V4 examples in your own project

### 1. Copy the example

Each file runs independently and depends on nothing else in this repository. Copy it into your server project and export its environment variables. Keep the 30-second timeout, HTTP check and service success check; transport errors are reported separately in `catch`.

### 2. Take only the request shape

If your project already has an HTTP client, copy the endpoint, request body, `source-app` header and response checks. For typed responses, use `Codable`. Keep V4 message and tracking ids as `String`:

```swift
struct SendResult: Decodable {
    let id: String
    let userTraceId: String?
    let parts: Int
    let credit: Decimal
}

struct SendResponse: Decodable {
    let success: Bool
    let errorCode: Int?
    let error: String?
    let moreInfo: String?
    let result: [SendResult]?
}

let response = try JSONDecoder().decode(SendResponse.self, from: data)
```

The examples use dictionaries to keep each method visible without extra type declarations. `sender` in V4 and `Sender` in V3 are numbers; the examples validate the environment value with `Int(...)`.

### On Linux

Keep these imports in every file. Apple platforms include `URLSession` in Foundation; Linux requires the separate networking module:

```swift
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
```

An installable SwiftPM package is planned and will be published in its own repository.

---

## The V3 methods (compatibility and reference)

The 13 examples in [examples/v3/](examples/v3/) use `https://www.payam-resan.com/api/V3`. For an existing V3 integration, run the read-only [account-info.swift](examples/v3/account-info.swift) first:

```bash
swift examples/v3/account-info.swift
```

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

V3 uses `ApiKey`, `Success`, `ErrorCode`, `Error` and `Result`, with numeric message and tracking ids. `Send` uses GET; prefer `SendBulk` for production sending. For OTP use the POST template methods. `SendTokenSingleConcatParam` accepts a semicolon-separated `p` string in placeholder order, such as `BARCODE-AAA;شیراز` for `{1}` and `{2}` of the `postcode` template.

V3 `Send`, `SendBulk`, `SendMultiple` and `SendTokenMulti` accept at most 99 recipients per request. Normalize recipient numbers to `9121112222` or `989121112222`. Set a unique `UserTraceId` where supported and check `StatusByUserTraceId` after an uncertain send before retrying. Status code `8` means the id was not found; codes `0`, `1`, `2`, `3` and `10` are pending. Poll at intervals of a few minutes. The single-template methods have no tracking-id input; use `SendTokenMulti` for a tracked template send.

Check HTTP status as well as `Success`: all V3 operations document `200`, `429` and default errors, and HTTP failures may lack the normal envelope. V3 error `20` means too many requests. Do not retry configuration, permission, invalid input or balance errors without fixing the cause.

For sandbox checks replace `/api/V3/` with `/api/V3SandBox/` in a copy. `TokenList` returns mock templates there; use production for the account's real templates. The sandbox accepts any key and does not verify account credentials.

Every V3 request also sets `source-app: fsc-swift`. GET parameters are encoded exactly once by `URLComponents` and `URLQueryItem`. V3 `GetInbox` uses the field `Form` and permanently removes every returned message; persist messages from a scheduled server job.

---

## Keeping the key safe

The API key is a secret. Read it from the environment, keep `.env` out of Git, and never ship it in browser JavaScript or a mobile app. Prefer POST: GET puts the key and template values in URLs and server logs. If a key leaks, revoke it in the panel and issue a new one.

---

## Layout

| Path | What it holds |
|---|---|
| [examples/v4/](examples/v4/) | 26 self-contained examples for the recommended API version |
| [examples/v3/](examples/v3/) | 13 self-contained examples for compatibility and reference |
| [.env.example](.env.example) | Environment variable template |

Versioned directories keep V4 and V3 examples separate.

---

## Documentation and support

The full guide to the web service is at
[docs.payam-resan.com](https://docs.payam-resan.com), and the machine-readable
OpenAPI description is in
[sms-webservice-spec](https://github.com/Mojeshahr/sms-webservice-spec).

Question or bug? [Open an issue](https://github.com/Mojeshahr/swift-sms-webservice/issues)
or contact [support](https://payam-resan.com).

## License

Released under the MIT license. Full text in [`LICENSE`](LICENSE).

<br>
<div align="center">
  <sub>
    <img src=".github/assets/logo.svg" width="16" height="16" alt="" align="top">
    &nbsp;<b>Payam Resan SMS Panel - Moje Shahr</b>&nbsp;
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mojeshahr-dark.svg">
      <img src=".github/assets/mojeshahr-light.svg" width="16" height="16" alt="" align="top">
    </picture>
  </sub>
  <br>
  <sub>
    <a href="https://payam-resan.com">payam-resan.com</a>
    &nbsp;·&nbsp;
    <a href="https://mojeshahr.ir">mojeshahr.ir</a>
  </sub>
</div>
