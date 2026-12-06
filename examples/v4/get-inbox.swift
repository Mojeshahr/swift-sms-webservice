// GetInbox - پیام‌های ورودی خوانده‌نشده.
//
// پیام‌های بازگشتی خوانده‌شده محسوب می‌شوند؛ آن‌ها را بلافاصله ذخیره کنید.
// در cron اجرا کنید، نه با هر بار نمایش صفحه. فیلد فرستنده در v4 برابر from است.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... swift examples/v4/get-inbox.swift

// docs:start
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let apiKey = ProcessInfo.processInfo.environment["PAYAM_RESAN_API_KEY"] ?? ""

do {
    let payload: [String: Any] = [
        "apiKey": apiKey,
    ]

    var request = URLRequest(
        url: URL(string: "https://www.payam-resan.com/uapi/v4/GetInbox")!)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONSerialization.data(withJSONObject: payload)
    request.setValue("fsc-swift", forHTTPHeaderField: "source-app")
    request.timeoutInterval = 30

    let (data, httpResponse) = try await URLSession.shared.data(for: request)
    guard let http = httpResponse as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
        let status = (httpResponse as? HTTPURLResponse)?.statusCode ?? 0
        FileHandle.standardError.write(Data("خطای HTTP: \(status)\n".utf8))
        exit(1)
    }
    let response = try JSONSerialization.jsonObject(with: data) as? [String: Any]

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

    guard let result = response?["result"] as? [[String: Any]] else {
        FileHandle.standardError.write(Data("ساختار پاسخ وب‌سرویس معتبر نیست.\n".utf8))
        exit(1)
    }
    for sms in result {
        // زمان به وقت تهران و با قالب yyyy-MM-dd HH:mm:ss است.
        print("\(sms["id"] as? String ?? "")  \(sms["time"] ?? "")  \(sms["from"] ?? 0) -> \(sms["to"] ?? 0): \(sms["text"] ?? "")")
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
