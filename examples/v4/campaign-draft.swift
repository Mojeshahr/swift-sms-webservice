// campaign/draft - ساخت پیش‌نویس و برآورد هزینه.
//
// این متد چیزی ارسال نمی‌کند؛ برای ارسال باید پیش‌نویس را نهایی کنید.
// canAfford و readyToSubmit و issues را پیش از نهایی‌سازی بررسی کنید.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_SENDER=... swift examples/v4/campaign-draft.swift

// docs:start
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let apiKey = ProcessInfo.processInfo.environment["PAYAM_RESAN_API_KEY"] ?? ""

// سرویس sender را عدد می‌خواهد، نه رشته.
guard let sender = Int(ProcessInfo.processInfo.environment["PAYAM_RESAN_SENDER"] ?? "") else {
    FileHandle.standardError.write(Data("متغیر PAYAM_RESAN_SENDER باید یک عدد باشد\n".utf8))
    exit(1)
}

do {
    let payload: [String: Any] = [
        "apiKey": apiKey,
        "title": "کمپین نمونه",
        "note": "نمونه اتصال Swift",
        "sender": sender,
        "text": "سفارش شما ثبت شد.",
        // null یعنی فوری؛ زمان آینده را به وقت تهران و بدون Z یا offset بفرستید.
        "sendTime": NSNull(),
        "recipients": [9121112222],
        "phoneBookGroupIds": [] as [String],
    ]

    var request = URLRequest(
        url: URL(string: "https://www.payam-resan.com/uapi/v4/campaign/draft")!)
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

    guard let result = response?["result"] as? [String: Any] else {
        FileHandle.standardError.write(Data("ساختار پاسخ وب‌سرویس معتبر نیست.\n".utf8))
        exit(1)
    }
    print("کمپین: \(result["campaignId"] as? String ?? "")")
    print("گیرندگان: \(result["totalRecipients"] ?? 0)، حذف‌شده: \(result["excludedCount"] ?? 0)")
    print("اعتبار لازم: \(result["requiredCredit"] ?? 0)، اعتبار فعلی: \(result["currentCredit"] ?? 0) ریال")
    print("اعتبار کافی: \(result["canAfford"] as? Bool ?? false)")
    print("آماده ثبت: \(result["readyToSubmit"] as? Bool ?? false)")
    for issue in result["issues"] as? [String] ?? [] {
        print("نیاز به بررسی: \(issue)")
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
