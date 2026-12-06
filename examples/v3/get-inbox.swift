// GetInbox - پیامک‌هایی که کاربران به خطوط حساب شما فرستاده‌اند.
//
// این یک استعلام است، نه webhook: سامانه چیزی به سرور شما نمی‌فرستد و باید
// خودتان دوره‌ای صدایش بزنید. فاصله را کمتر از چند دقیقه نگذارید، وگرنه به
// خطای ۲۰ می‌خورید.
//
// هر فراخوانی کل صندوق ورودی را می‌خواند و پیام‌های بازگردانده‌شده را برای همیشه
// حذف می‌کند. ابتدا آن‌ها را در سرور ذخیره کنید؛ فراخوانی بعدی دوباره برنمی‌گرداند.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... swift examples/v3/get-inbox.swift

// docs:start
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let apiKey = ProcessInfo.processInfo.environment["PAYAM_RESAN_API_KEY"] ?? ""

do {
    var request = URLRequest(
        url: URL(string: "https://www.payam-resan.com/api/V3/GetInbox")!)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("fsc-swift", forHTTPHeaderField: "source-app")
    request.httpBody = try JSONSerialization.data(withJSONObject: ["ApiKey": apiKey])
    request.timeoutInterval = 30

    let (data, httpResponse) = try await URLSession.shared.data(for: request)
    guard let http = httpResponse as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
        let status = (httpResponse as? HTTPURLResponse)?.statusCode ?? 0
        FileHandle.standardError.write(Data("خطای HTTP: \(status)\n".utf8))
        exit(1)
    }
    let response = try JSONSerialization.jsonObject(with: data) as? [String: Any]

    guard let success = response?["Success"] as? Bool, success else {
        let code = response?["ErrorCode"] as? Int ?? 0
        let message = response?["Error"] as? String ?? ""
        FileHandle.standardError.write(Data("ناموفق. کد \(code): \(message)\n".utf8))
        exit(1)
    }

    for sms in response?["Result"] as? [[String: Any]] ?? [] {
        // نام فیلد فرستنده در خود سرویس Form است، نه From. دنبال From نگردید.
        print("\(sms["Time"] ?? "")  \(sms["Form"] ?? "") -> \(sms["To"] ?? ""): \(sms["Text"] ?? "")")
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
