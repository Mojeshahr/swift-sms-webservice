// SendMultiple - متن و خط فرستنده جدا برای هر گیرنده.
//
// برای پیام‌های شخصی‌سازی‌شده که یک متن مشترک ندارند.
// این متد در sandbox ارائه نمی‌شود؛ فقط روی سرور عملیاتی در دسترس است.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... PAYAM_RESAN_SENDER=... swift examples/v4/send-multiple.swift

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
        "recipients": [
            [
                "sender": sender,
                "destination": 9121112222,
                "text": "آقای محمدی، سفارش شما ارسال شد.",
                "userTraceId": "1001",
            ],
            [
                "sender": sender,
                "destination": 9121113333,
                "text": "خانم رضایی، سفارش شما ارسال شد.",
                "userTraceId": "1002",
            ],
        ],
    ]

    var request = URLRequest(
        url: URL(string: "https://www.payam-resan.com/uapi/v4/SendMultiple")!)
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

    // شناسه پیام و پی‌گیری رشته است؛ آن‌ها را به عدد تبدیل نکنید.
    for message in result {
        print("\(message["userTraceId"] as? String ?? "") => شناسه \(message["id"] as? String ?? "")")
        print("پارت: \(message["parts"] ?? 0)، هزینه: \(message["credit"] ?? 0) ریال")
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
