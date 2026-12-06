// campaign/get - پیشرفت و هزینه خالص کمپین.
//
// reducedCredit مبلغ کسرشده منهای مبلغ برگشتی و به ریال است.
// فهرست گیرندگان فقط پس از recipientsSeeded برابر true آماده دریافت است.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... swift examples/v4/campaign-get.swift

// docs:start
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let apiKey = ProcessInfo.processInfo.environment["PAYAM_RESAN_API_KEY"] ?? ""

do {
    let payload: [String: Any] = [
        "apiKey": apiKey,
        "campaignId": ProcessInfo.processInfo.environment["PAYAM_RESAN_CAMPAIGN_ID"] ?? "",
    ]

    var request = URLRequest(
        url: URL(string: "https://www.payam-resan.com/uapi/v4/campaign/get")!)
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
    print("کمپین: \(result["campaignId"] as? String ?? "")، \(result["title"] ?? "")")
    print("وضعیت: \(result["status"] ?? 0) — \(result["statusTitle"] ?? "")")
    print("پیشرفت: \(result["processed"] ?? 0) از \(result["total"] ?? 0) (\(result["percent"] ?? 0)٪)")
    print("هزینه خالص: \(result["reducedCredit"] ?? 0) ریال")
    print("گیرندگان آماده‌اند: \(result["recipientsSeeded"] as? Bool ?? false)")
    for count in result["statusCounts"] as? [[String: Any]] ?? [] {
        // این status از جدول گیرندگان کمپین است، نه جدول StatusById.
        print("\(count["status"] ?? 0): \(count["title"] ?? "") — \(count["count"] ?? 0)")
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
