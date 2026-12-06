// phonebook/group-with-contacts - ساخت گروه همراه مخاطبان.
//
// شماره نامعتبر کل درخواست را رد می‌کند و شماره تکراری یک بار ذخیره می‌شود.
// تعداد ردیف‌ها، تعداد درج‌شده و خطاهای ردیف‌ها را هم بررسی کنید.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... swift examples/v4/phonebook-group-with-contacts.swift

// docs:start
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let apiKey = ProcessInfo.processInfo.environment["PAYAM_RESAN_API_KEY"] ?? ""

do {
    let payload: [String: Any] = [
        "apiKey": apiKey,
        "name": "مشتریان نمونه",
        "contacts": [
            [
                "mobile": 9121112222,
                "firstName": "علی",
                "lastName": "احمدی",
            ],
        ],
    ]

    var request = URLRequest(
        url: URL(string: "https://www.payam-resan.com/uapi/v4/phonebook/group-with-contacts")!)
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
    print("شناسه گروه: \(result["groupId"] as? String ?? "")")
    print("ردیف‌ها: \(result["totalRows"] ?? 0)، درج‌شده: \(result["inserted"] ?? 0)")
    let errors = result["errors"] as? [[String: Any]] ?? []
    for row in errors {
        let problems = (row["problems"] as? [String] ?? []).joined(separator: "، ")
        print("ردیف \(row["index"] as? String ?? ""): \(row["title"] ?? "") — \(problems)")
    }
    if !errors.isEmpty {
        exit(1)
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
